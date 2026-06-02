-- =====================================================================
-- 10 - PROCEDIMIENTOS / FUNCIONES
-- Proyecto: ENTEL
-- Contiene TODAS las funciones. Ejecutar ANTES de 11-triggers.sql.
-- =====================================================================

-- =====================================================================
-- FUNCIÓN: GENERADOR DE PK PARA CATÁLOGOS
-- Genera una PK de texto a partir del prefijo (TG_ARGV[0]) y del nombre
-- del registro. Garantiza unicidad mediante un bucle de reintentos.
-- Si la PK ya viene con valor, la respeta (no la sobreescribe).
-- =====================================================================

CREATE SCHEMA IF NOT EXISTS auditoria;

CREATE OR REPLACE FUNCTION fn_generar_pk_catalogo_general()
RETURNS TRIGGER AS $$
DECLARE
    v_prefijo        TEXT;
    v_json           JSON;
    v_columna_pk     TEXT;
    v_columna_nombre TEXT;
    v_texto_base     TEXT;
    v_texto_limpio   TEXT;
    v_pk_propuesta   TEXT;
    v_existe         BOOLEAN;
    v_intentos       INT := 0;
BEGIN
    -- 1. Prefijo enviado desde el trigger (ej: 'TP', 'MR')
    v_prefijo := TG_ARGV[0];

    -- 2. Convertir el registro NEW a JSON (json preserva el orden de columnas)
    v_json := row_to_json(NEW);

    -- 3. La PK es SIEMPRE la primera columna de la tabla
    SELECT key INTO v_columna_pk
    FROM json_object_keys(v_json) AS key
    LIMIT 1;

    -- 4. Si la PK ya trae un valor, respetarla y salir
    IF (v_json ->> v_columna_pk) IS NOT NULL
       AND (v_json ->> v_columna_pk) <> '' THEN
        RETURN NEW;
    END IF;

    -- 5. Buscar una columna de "nombre" (que empiece con 'nom')
    SELECT key INTO v_columna_nombre
    FROM json_object_keys(v_json) AS key
    WHERE key LIKE 'nom%'
    LIMIT 1;

    IF v_columna_nombre IS NOT NULL THEN
        v_texto_base := v_json ->> v_columna_nombre;
    ELSE
        v_texto_base := v_prefijo;
    END IF;

    -- 6. Limpiar el texto: solo alfanumérico, mayúsculas, 4 primeras letras
    v_texto_limpio := UPPER(
        REGEXP_REPLACE(COALESCE(v_texto_base, ''), '[^a-zA-Z0-9]', '', 'g')
    );
    v_texto_limpio := SUBSTRING(v_texto_limpio FROM 1 FOR 4);
    IF v_texto_limpio = '' THEN
        v_texto_limpio := 'XXXX';
    END IF;

    -- 7. Propuesta inicial de PK (ej: 'TP-VIBR')
    v_pk_propuesta := v_prefijo || '-' || v_texto_limpio;

    -- 8. Bucle: verificar que la PK no exista; si existe, desempatar
    LOOP
        EXECUTE format(
            'SELECT EXISTS (SELECT 1 FROM %I WHERE %I = $1)',
            TG_TABLE_NAME, v_columna_pk
        )
        INTO v_existe
        USING v_pk_propuesta;

        EXIT WHEN NOT v_existe;

        v_intentos := v_intentos + 1;
        IF v_intentos > 50 THEN
            RAISE EXCEPTION 'No se pudo generar una PK única para la tabla %', TG_TABLE_NAME;
        END IF;

        -- Reconstruir con 3 dígitos aleatorios para desempatar
        v_pk_propuesta := v_prefijo || '-'
                          || SUBSTRING(v_texto_limpio FROM 1 FOR 2)
                          || LPAD(FLOOR(RANDOM() * 1000)::INT::TEXT, 3, '0');
    END LOOP;

    -- 9. Asignar la PK generada al primer campo del registro
    NEW := json_populate_record(
        NEW,
        json_build_object(v_columna_pk, v_pk_propuesta)
    );

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: PROCESAR RECARGA (consolidada)
-- Reemplaza a fn_control_carguita_feliz + fn_recarga_sumar_bolsillo.
-- Antes ambas sumaban el monto al bolsillo => duplicaban el crédito.
-- Ahora una sola función:
--   * Aplica el porcentaje_abonado (bono va a credito_promo).
--   * Si es 'Carguita Feliz', valida que sea la primera vez en el mes.
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_recarga_procesar_bolsillo()
RETURNS TRIGGER AS $$
DECLARE
    v_nombre_tipo  VARCHAR(50);
    v_porcentaje   DECIMAL(5,2);
    v_es_doble     BOOLEAN;
    v_monto_real   DECIMAL(10,2);
    v_bono         DECIMAL(10,2);
    v_recargas_mes INT;
BEGIN
    -- Configuración del tipo de recarga
    SELECT nombre_tipo_recarga, porcentaje_abonado, es_doble_carga
    INTO v_nombre_tipo, v_porcentaje, v_es_doble
    FROM tipo_recarga
    WHERE id_tipo_recarga = NEW.id_tipo_recarga;

    v_porcentaje := COALESCE(v_porcentaje, 100.00);
    v_es_doble   := COALESCE(v_es_doble, FALSE);

    -- Regla especial: 'Carguita Feliz' solo una vez al mes por bolsillo
    IF v_nombre_tipo = 'Carguita Feliz' THEN
        SELECT COUNT(*) INTO v_recargas_mes
        FROM recarga r
        JOIN tipo_recarga tr ON r.id_tipo_recarga = tr.id_tipo_recarga
        WHERE r.id_bolsillo = NEW.id_bolsillo
          AND tr.nombre_tipo_recarga = 'Carguita Feliz'
          AND r.id_recarga <> NEW.id_recarga
          AND EXTRACT(MONTH FROM r.fecha_recarga) = EXTRACT(MONTH FROM NEW.fecha_recarga)
          AND EXTRACT(YEAR  FROM r.fecha_recarga) = EXTRACT(YEAR  FROM NEW.fecha_recarga);

        IF v_recargas_mes > 0 THEN
            RAISE EXCEPTION
                'Transacción cancelada: la promoción Carguita Feliz ya fue activada este mes para este bolsillo (%).',
                NEW.id_bolsillo;
        END IF;
    END IF;

    -- Monto real abonado según el porcentaje (la parte extra es promocional)
    v_monto_real := NEW.monto * (v_porcentaje / 100.0);
    v_bono       := v_monto_real - NEW.monto;

    -- Acreditar al bolsillo
    UPDATE bolsillo
    SET credito_regular     = credito_regular + NEW.monto,
        credito_promo       = credito_promo + GREATEST(v_bono, 0),
        estado_doble_carga  = CASE WHEN v_es_doble THEN 'no_disponible'
                                   ELSE estado_doble_carga END,
        fecha_actualizacion = CURRENT_TIMESTAMP
    WHERE id_bolsillo = NEW.id_bolsillo;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: CONTRATO - calcular fecha_expiracion al insertar
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_contrato_calcular_expiracion()
RETURNS TRIGGER AS $$
BEGIN
    NEW.fecha_expiracion :=
        (NEW.fecha_suscripcion + (NEW.vigencia_contrato || ' months')::INTERVAL)::DATE;

    IF NEW.estado_contrato IS NULL THEN
        NEW.estado_contrato := 'vigente';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: CONTRATO - recalcular fecha_expiracion al actualizar
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_contrato_actualizar_expiracion()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.fecha_suscripcion <> OLD.fecha_suscripcion
       OR NEW.vigencia_contrato <> OLD.vigencia_contrato THEN
        NEW.fecha_expiracion :=
            (NEW.fecha_suscripcion + (NEW.vigencia_contrato || ' months')::INTERVAL)::DATE;
    END IF;

    IF NEW.fecha_expiracion < CURRENT_DATE
       AND NEW.estado_contrato = 'vigente' THEN
        NEW.estado_contrato := 'vencido';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: CONTRATO_SERVICIOS - calcular expiración al insertar
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_cservicio_calcular_expiracion()
RETURNS TRIGGER AS $$
DECLARE
    v_fecha_exp_contrato  DATE;
    v_fecha_exp_calculada DATE;
BEGIN
    SELECT fecha_expiracion INTO v_fecha_exp_contrato
    FROM contrato
    WHERE id_contrato = NEW.id_contrato;

    v_fecha_exp_calculada :=
        (NEW.fecha_alta + (NEW.vigencia_servicio || ' months')::INTERVAL)::DATE;

    IF v_fecha_exp_calculada > v_fecha_exp_contrato THEN
        RAISE EXCEPTION
            'La vigencia del servicio (% meses) excede la del contrato. Calculada: %, Máxima: %',
            NEW.vigencia_servicio, v_fecha_exp_calculada, v_fecha_exp_contrato;
    END IF;

    NEW.fecha_expiracion := v_fecha_exp_calculada;

    IF NEW.estado_servicio IS NULL THEN
        NEW.estado_servicio := 'activo';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: CONTRATO_SERVICIOS - manejar baja y recalcular al actualizar
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_cservicio_manejar_baja()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.estado_servicio = 'cancelado' AND NEW.fecha_baja IS NULL THEN
        NEW.fecha_baja := CURRENT_TIMESTAMP;
    END IF;

    IF NEW.fecha_alta <> OLD.fecha_alta
       OR NEW.vigencia_servicio <> OLD.vigencia_servicio THEN
        NEW.fecha_expiracion :=
            (NEW.fecha_alta + (NEW.vigencia_servicio || ' months')::INTERVAL)::DATE;
    END IF;

    IF NEW.fecha_expiracion < CURRENT_DATE
       AND NEW.estado_servicio = 'activo' THEN
        NEW.estado_servicio := 'vencido';
        IF NEW.fecha_baja IS NULL THEN
            NEW.fecha_baja := NEW.fecha_expiracion::TIMESTAMP;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: FACTURA - calcular meses de retraso e intereses
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_factura_calcular_retraso()
RETURNS TRIGGER AS $$
DECLARE
    v_meses_retraso INT;
    v_tasa_interes  DECIMAL(5,2) := 0.02;   -- 2% mensual
BEGIN
    IF CURRENT_DATE > NEW.fecha_limite THEN
        v_meses_retraso :=
            EXTRACT(YEAR  FROM AGE(CURRENT_DATE, NEW.fecha_limite)) * 12
          + EXTRACT(MONTH FROM AGE(CURRENT_DATE, NEW.fecha_limite));

        NEW.meses_retraso := v_meses_retraso;
        NEW.intereses     := NEW.monto * v_tasa_interes * v_meses_retraso;
    ELSE
        NEW.meses_retraso := 0;
        NEW.intereses     := 0.00;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: LINEA_MOVIL - crear bolsillo automáticamente
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_linea_crear_bolsillo()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO bolsillo (
        id_linea, credito_regular, credito_promo,
        megas, sms, minutos, estado_doble_carga, usar_credito
    ) VALUES (
        NEW.id_linea, 0.00, 0.00,
        0.0, 0, 0, 'no_disponible', TRUE
    );

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: CONSUMO - descontar recursos del bolsillo
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_consumo_descontar_bolsillo()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.tipo_consumo = 'llamada' THEN
        UPDATE bolsillo
        SET minutos = GREATEST(minutos - NEW.cantidad_minutos, 0),
            fecha_actualizacion = CURRENT_TIMESTAMP
        WHERE id_bolsillo = NEW.id_bolsillo;

    ELSIF NEW.tipo_consumo = 'sms' THEN
        UPDATE bolsillo
        SET sms = GREATEST(sms - NEW.cantidad_sms, 0),
            fecha_actualizacion = CURRENT_TIMESTAMP
        WHERE id_bolsillo = NEW.id_bolsillo;

    ELSIF NEW.tipo_consumo = 'datos' THEN
        UPDATE bolsillo
        SET megas = GREATEST(megas - NEW.cantidad_megas, 0),
            fecha_actualizacion = CURRENT_TIMESTAMP
        WHERE id_bolsillo = NEW.id_bolsillo;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: TRANSFERENCIA_CREDITO - mover saldo entre bolsillos
-- Funciona tanto al INSERTAR ya 'completada' como al ACTUALIZAR a
-- 'completada'. Evita reprocesar si ya estaba completada.
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_transferencia_mover_saldo()
RETURNS TRIGGER AS $$
DECLARE
    v_saldo_origen     DECIMAL(10,2);
    v_bolsillo_destino UUID;
    v_procesar         BOOLEAN := FALSE;
BEGIN
    IF TG_OP = 'INSERT' THEN
        v_procesar := (NEW.estado = 'completada'
                       AND NEW.tipo_operacion = 'envio');
    ELSIF TG_OP = 'UPDATE' THEN
        v_procesar := (NEW.estado = 'completada'
                       AND NEW.tipo_operacion = 'envio'
                       AND OLD.estado IS DISTINCT FROM 'completada');
    END IF;

    IF v_procesar THEN
        SELECT credito_regular INTO v_saldo_origen
        FROM bolsillo
        WHERE id_bolsillo = NEW.id_bolsillo_origen;

        IF v_saldo_origen IS NULL THEN
            RAISE EXCEPTION 'El bolsillo de origen no existe.';
        END IF;

        IF v_saldo_origen < NEW.monto THEN
            RAISE EXCEPTION 'Saldo insuficiente para la transferencia. Saldo: %, Monto: %',
                v_saldo_origen, NEW.monto;
        END IF;

        SELECT id_bolsillo INTO v_bolsillo_destino
        FROM bolsillo
        WHERE id_linea = NEW.linea_destino;

        IF v_bolsillo_destino IS NULL THEN
            RAISE EXCEPTION 'La línea destino no tiene un bolsillo asociado.';
        END IF;

        UPDATE bolsillo
        SET credito_regular = credito_regular - NEW.monto,
            fecha_actualizacion = CURRENT_TIMESTAMP
        WHERE id_bolsillo = NEW.id_bolsillo_origen;

        UPDATE bolsillo
        SET credito_regular = credito_regular + NEW.monto,
            fecha_actualizacion = CURRENT_TIMESTAMP
        WHERE id_bolsillo = v_bolsillo_destino;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: PRESTAMO - otorgar préstamo y acreditarlo al bolsillo
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_prestamo_otorgar()
RETURNS TRIGGER AS $$
DECLARE
    v_bolsillo_id UUID;
BEGIN
    NEW.cantidad_pagar :=
        NEW.cantidad_prestada * (1 + (COALESCE(NEW.interes, 0) / 100));

    SELECT id_bolsillo INTO v_bolsillo_id
    FROM bolsillo
    WHERE id_linea = NEW.id_linea;

    IF v_bolsillo_id IS NULL THEN
        RAISE EXCEPTION 'La línea no tiene un bolsillo asociado.';
    END IF;

    UPDATE bolsillo
    SET credito_regular = credito_regular + NEW.cantidad_prestada,
        fecha_actualizacion = CURRENT_TIMESTAMP
    WHERE id_bolsillo = v_bolsillo_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: PAQUETE_COMPRA - sumar recursos del paquete al bolsillo
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_paqcompra_sumar_recursos()
RETURNS TRIGGER AS $$
DECLARE
    v_megas       DECIMAL(10,2);
    v_sms         INT;
    v_minutos     INT;
    v_duracion    INT;
    v_bolsillo_id UUID;
BEGIN
    SELECT megas, sms, minutos, duracion_horas
    INTO v_megas, v_sms, v_minutos, v_duracion
    FROM paquete
    WHERE id_paquete = NEW.id_paquete;

    IF NEW.duracion_horas IS NULL THEN
        NEW.duracion_horas := v_duracion;
    END IF;

    IF NEW.fecha_vencimiento IS NULL THEN
        NEW.fecha_vencimiento :=
            NEW.fecha_inicio + (COALESCE(NEW.duracion_horas, 0) || ' hours')::INTERVAL;
    END IF;

    SELECT id_bolsillo INTO v_bolsillo_id
    FROM bolsillo
    WHERE id_linea = NEW.id_linea;

    IF v_bolsillo_id IS NULL THEN
        RAISE EXCEPTION 'La línea no tiene un bolsillo asociado.';
    END IF;

    UPDATE bolsillo
    SET megas   = megas   + COALESCE(v_megas, 0),
        sms     = sms     + COALESCE(v_sms, 0),
        minutos = minutos + COALESCE(v_minutos, 0),
        fecha_actualizacion = CURRENT_TIMESTAMP
    WHERE id_bolsillo = v_bolsillo_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: BOLSILLO - validar saldo_suficiente al actualizar
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_bolsillo_validar_saldo()
RETURNS TRIGGER AS $$
BEGIN
    IF (NEW.credito_regular + NEW.credito_promo) > 0
       OR NEW.megas > 0 OR NEW.sms > 0 OR NEW.minutos > 0 THEN
        NEW.saldo_suficiente := TRUE;
    ELSE
        NEW.saldo_suficiente := FALSE;
    END IF;

    NEW.fecha_actualizacion := CURRENT_TIMESTAMP;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: CHIP - registrar historial cuando cambia el estado
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_chip_crear_historial()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.estado <> NEW.estado THEN
        INSERT INTO historial_chip (
            id_chip, motivo_cambio,
            timestamp_creacion_historial, timestamp_actualizacion,
            timestamp_habilitado, timestamp_deshabilitado
        ) VALUES (
            NEW.id_chip,
            'Cambio de estado: ' || OLD.estado || ' -> ' || NEW.estado,
            CURRENT_TIMESTAMP, CURRENT_TIMESTAMP,
            CASE WHEN NEW.estado = 'activo' THEN CURRENT_TIMESTAMP ELSE NULL END,
            CASE WHEN NEW.estado IN ('bloqueado','de_baja') THEN CURRENT_TIMESTAMP ELSE NULL END
        );
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: NUMEROS_AMIGOS - mantener el contador nro_amigos
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_actualizar_contador_amigos()
RETURNS TRIGGER AS $$
DECLARE
    v_id_amigo UUID;
    v_total    INT;
BEGIN
    IF TG_OP = 'DELETE' THEN
        v_id_amigo := OLD.id_amigo;
    ELSE
        v_id_amigo := NEW.id_amigo;
    END IF;

    SELECT COUNT(*) INTO v_total
    FROM linea_numero_amigos
    WHERE id_amigo = v_id_amigo
      AND fecha_eliminacion IS NULL;

    UPDATE numeros_amigos
    SET nro_amigos = v_total
    WHERE id_amigo = v_id_amigo;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    ELSE
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- FUNCIÓN: validar el límite de números amigos según el plan
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_validar_limite_amigos()
RETURNS TRIGGER AS $$
DECLARE
    v_limite_plan     INT;
    v_amigos_actuales INT;
BEGIN
    SELECT p.limite_nro_favoritos INTO v_limite_plan
    FROM linea_movil lm
    INNER JOIN plan p ON lm.id_plan = p.id_plan
    WHERE lm.id_linea = NEW.id_amigo;

    SELECT COUNT(*) INTO v_amigos_actuales
    FROM linea_numero_amigos
    WHERE id_amigo = NEW.id_amigo
      AND fecha_eliminacion IS NULL;

    IF v_amigos_actuales >= COALESCE(v_limite_plan, 0) THEN
        RAISE EXCEPTION
            'Se alcanzó el límite de % números amigos para este plan.',
            COALESCE(v_limite_plan, 0);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;





-- ---------------------------------------------------------------------
-- 2.1 Antigüedad del cliente (en meses) a partir de una línea.
-- Se toma la fecha_registro del cliente dueño de la línea.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_antiguedad_meses_cliente(p_id_linea UUID)
RETURNS INT AS $$
DECLARE
    v_fecha_registro TIMESTAMP;
    v_meses          INT;
BEGIN
    SELECT c.fecha_registro
    INTO v_fecha_registro
    FROM linea_movil lm
    JOIN cliente c ON c.id_cliente = lm.id_cliente
    WHERE lm.id_linea = p_id_linea;

    IF v_fecha_registro IS NULL THEN
        RETURN 0;
    END IF;

    v_meses := EXTRACT(YEAR  FROM AGE(CURRENT_DATE, v_fecha_registro::DATE)) * 12
             + EXTRACT(MONTH FROM AGE(CURRENT_DATE, v_fecha_registro::DATE));
    RETURN v_meses;
END;
$$ LANGUAGE plpgsql;

-- ---------------------------------------------------------------------
-- 2.2 Tráfico (suma de monto_cobrado) del mes anterior para una línea.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_trafico_mes_anterior(p_id_linea UUID)
RETURNS DECIMAL(10,2) AS $$
DECLARE
    v_total DECIMAL(10,2);
BEGIN
    SELECT COALESCE(SUM(monto_cobrado), 0)
    INTO v_total
    FROM consumo
    WHERE id_linea = p_id_linea
      AND DATE_TRUNC('month', fecha_hora_inicio) =
          DATE_TRUNC('month', CURRENT_DATE - INTERVAL '1 month');
    RETURN v_total;
END;
$$ LANGUAGE plpgsql;


-- =====================================================================
-- 3. VALIDACIÓN DE CARGUITA FELIZ
-- Se ejecuta ANTES del trigger AFTER que acredita el bolsillo.
-- Si no cumple, lanza excepción y la recarga se rechaza.
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_validar_condicion_recarga()
RETURNS TRIGGER AS $$
DECLARE
    v_nombre_tipo    VARCHAR(50);
    v_id_linea       UUID;
    v_antiguedad     INT;
    v_cond           RECORD;
BEGIN
    -- Tipo de recarga
    SELECT nombre_tipo_recarga
    INTO v_nombre_tipo
    FROM tipo_recarga
    WHERE id_tipo_recarga = NEW.id_tipo_recarga;

    -- Buscar condición activa para este tipo de recarga
    SELECT *
    INTO v_cond
    FROM condicion_recarga_paquete
    WHERE id_tipo_recarga = NEW.id_tipo_recarga
      AND activa = TRUE
    LIMIT 1;

    -- Si no hay condición, la recarga pasa sin restricciones
    IF NOT FOUND THEN
        RETURN NEW;
    END IF;

    -- Línea asociada al bolsillo de la recarga
    SELECT id_linea
    INTO v_id_linea
    FROM bolsillo
    WHERE id_bolsillo = NEW.id_bolsillo;

    IF v_id_linea IS NULL THEN
        RAISE EXCEPTION 'Bolsillo % no está asociado a ninguna línea.', NEW.id_bolsillo;
    END IF;

    -- Validar monto permitido
    IF v_cond.montos_permitidos IS NOT NULL
       AND NOT (NEW.monto = ANY (v_cond.montos_permitidos)) THEN
        RAISE EXCEPTION
            'Recarga "%": el monto Bs % no está permitido. Montos válidos: %.',
            v_nombre_tipo, NEW.monto, v_cond.montos_permitidos;
    END IF;

    -- Validar antigüedad mínima
    IF COALESCE(v_cond.antiguedad_minima_meses, 0) > 0 THEN
        v_antiguedad := fn_antiguedad_meses_cliente(v_id_linea);
        IF v_antiguedad < v_cond.antiguedad_minima_meses THEN
            RAISE EXCEPTION
                'Recarga "%": el cliente requiere % meses de antigüedad (actual: %).',
                v_nombre_tipo, v_cond.antiguedad_minima_meses, v_antiguedad;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


-- =====================================================================
-- 4. VALIDACIÓN DE PRÉSTAMO
-- BEFORE INSERT: valida que el préstamo cumpla las condiciones.
-- Se ejecuta ANTES de fn_prestamo_otorgar (orden alfabético del nombre
-- del trigger, por eso forzamos un nombre que se ordene primero).
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_validar_condicion_prestamo()
RETURNS TRIGGER AS $$
DECLARE
    v_cond            RECORD;
    v_antiguedad      INT;
    v_trafico         DECIMAL(10,2);
    v_solicitados_mes INT;
BEGIN
    -- Buscar condición por monto exacto; si no, por tipo_prestamo
    SELECT *
    INTO v_cond
    FROM condicion_prestamo
    WHERE activa = TRUE
      AND (
            (monto_prestamo IS NOT NULL AND monto_prestamo = NEW.cantidad_prestada)
         OR (monto_prestamo IS NULL AND tipo_prestamo = NEW.tipo_prestamo)
      )
    ORDER BY (monto_prestamo IS NOT NULL) DESC  -- preferir match por monto
    LIMIT 1;

    -- Si no hay condición configurada para ese monto/tipo, no se permite
    IF NOT FOUND THEN
        RAISE EXCEPTION
            'No existe una condición de préstamo configurada para monto Bs % (tipo: %).',
            NEW.cantidad_prestada, COALESCE(NEW.tipo_prestamo, 'sin tipo');
    END IF;

    -- Antigüedad
    v_antiguedad := fn_antiguedad_meses_cliente(NEW.id_linea);
    IF v_antiguedad < v_cond.antiguedad_minima_meses THEN
        RAISE EXCEPTION
            'Préstamo Bs %: requiere % meses de antigüedad (actual: %).',
            NEW.cantidad_prestada, v_cond.antiguedad_minima_meses, v_antiguedad;
    END IF;

    -- Tráfico del mes anterior
    IF COALESCE(v_cond.trafico_minimo_mes_anterior, 0) > 0 THEN
        v_trafico := fn_trafico_mes_anterior(NEW.id_linea);
        IF v_trafico < v_cond.trafico_minimo_mes_anterior THEN
            RAISE EXCEPTION
                'Préstamo Bs %: tráfico del mes anterior insuficiente. Requerido Bs %, actual Bs %.',
                NEW.cantidad_prestada, v_cond.trafico_minimo_mes_anterior, v_trafico;
        END IF;
    END IF;

    -- Límite de solicitudes en el mes corriente
    IF COALESCE(v_cond.limite_solicitudes_mes, 0) > 0 THEN
        SELECT COUNT(*)
        INTO v_solicitados_mes
        FROM prestamo
        WHERE id_linea = NEW.id_linea
          AND cantidad_prestada = NEW.cantidad_prestada
          AND DATE_TRUNC('month', fecha_prestamo) = DATE_TRUNC('month', CURRENT_DATE);

        IF v_solicitados_mes >= v_cond.limite_solicitudes_mes THEN
            RAISE EXCEPTION
                'Préstamo Bs %: alcanzó el límite de % solicitudes en el mes.',
                NEW.cantidad_prestada, v_cond.limite_solicitudes_mes;
        END IF;
    END IF;

    -- Propagar el límite al registro (para consultas posteriores)
    IF NEW.limite_prestamo IS NULL THEN
        NEW.limite_prestamo := v_cond.limite_solicitudes_mes;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================================
-- 5. DESCUENTO AUTOMÁTICO DE monto_cobrado EN CONSUMO
-- El trigger actual (fn_consumo_descontar_bolsillo) descuenta
-- megas/sms/minutos, pero NO descuenta el dinero. Esta función
-- complementaria descuenta credito_promo primero y luego credito_regular.
-- Política: permitir saldo negativo (deuda).
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_consumo_descontar_dinero()
RETURNS TRIGGER AS $$
DECLARE
    v_monto      DECIMAL(10,2);
    v_promo      DECIMAL(10,2);
    v_descuento_promo    DECIMAL(10,2);
    v_descuento_regular  DECIMAL(10,2);
BEGIN
    v_monto := COALESCE(NEW.monto_cobrado, 0);

    -- Si no hay monto a cobrar, no se hace nada
    IF v_monto <= 0 THEN
        RETURN NEW;
    END IF;

    -- Leer crédito promocional actual
    SELECT credito_promo
    INTO v_promo
    FROM bolsillo
    WHERE id_bolsillo = NEW.id_bolsillo
    FOR UPDATE;

    -- Política: primero se gasta credito_promo, luego credito_regular.
    -- Si no alcanza, credito_regular queda negativo (deuda).
    IF v_promo >= v_monto THEN
        v_descuento_promo   := v_monto;
        v_descuento_regular := 0;
    ELSE
        v_descuento_promo   := GREATEST(v_promo, 0);
        v_descuento_regular := v_monto - v_descuento_promo;
    END IF;

    UPDATE bolsillo
    SET credito_promo       = credito_promo   - v_descuento_promo,
        credito_regular     = credito_regular - v_descuento_regular,
        fecha_actualizacion = CURRENT_TIMESTAMP
    WHERE id_bolsillo = NEW.id_bolsillo;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


-- =====================================================================
-- FIN DEL SCRIPT DE PROCEDIMIENTOS de las tablas
-- =====================================================================


-- =====================================================================
-- PASO 4: FUNCIÓN DEL TRIGGER DML
-- Una sola función sirve para TODAS las tablas
-- SECURITY DEFINER = se ejecuta con permisos del dueño (postgres)
-- así usr_app puede insertar en log_dml aunque no tenga permiso directo
-- =====================================================================
CREATE OR REPLACE FUNCTION auditoria.fn_auditar_dml()
RETURNS TRIGGER AS $$
DECLARE
    v_datos_antes    JSONB;
    v_datos_despues  JSONB;
    v_columnas_mod   TEXT[];
    v_pk             TEXT;
    v_col_pk         TEXT;
BEGIN
    -- El primer argumento del trigger es el nombre de la columna PK
    -- Ejemplo: EXECUTE FUNCTION auditoria.fn_auditar_dml('id_cliente')
    v_col_pk := TG_ARGV[0];

    -- Construir el JSON según la operación
    IF TG_OP = 'INSERT' THEN
        v_datos_antes   := NULL;
        v_datos_despues := to_jsonb(NEW);
        v_pk            := v_datos_despues ->> v_col_pk;

    ELSIF TG_OP = 'UPDATE' THEN
        v_datos_antes   := to_jsonb(OLD);
        v_datos_despues := to_jsonb(NEW);
        v_pk            := v_datos_despues ->> v_col_pk;

        -- Detectar exactamente qué columnas cambiaron
        SELECT array_agg(clave)
        INTO v_columnas_mod
        FROM jsonb_each(v_datos_despues) AS j(clave, valor)
        WHERE v_datos_despues -> clave
          IS DISTINCT FROM
              v_datos_antes  -> clave;

    ELSIF TG_OP = 'DELETE' THEN
        v_datos_antes   := to_jsonb(OLD);
        v_datos_despues := NULL;
        v_pk            := v_datos_antes ->> v_col_pk;
    END IF;

    -- Insertar el registro en la tabla de auditoría
    INSERT INTO auditoria.log_dml (
        esquema,
        tabla,
        operacion,
        pk_afectada,
        datos_antes,
        datos_despues,
        columnas_modif
    ) VALUES (
        TG_TABLE_SCHEMA,
        TG_TABLE_NAME,
        LEFT(TG_OP, 1),   -- 'I', 'U' o 'D'
        v_pk,
        v_datos_antes,
        v_datos_despues,
        v_columnas_mod
    );

    -- Siempre retornar el registro correcto para no bloquear la operación
    RETURN COALESCE(NEW, OLD);

END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================================
-- PASO 5: FUNCIÓN DEL EVENT TRIGGER DDL
-- Event triggers son especiales: no van en tablas, van en la BD entera
-- Se disparan ante cualquier CREATE / ALTER / DROP
-- =====================================================================
CREATE OR REPLACE FUNCTION auditoria.fn_auditar_ddl()
RETURNS EVENT_TRIGGER AS $$
DECLARE
    v_registro RECORD;
BEGIN
    FOR v_registro IN
        SELECT * FROM pg_event_trigger_ddl_commands()
    LOOP
        INSERT INTO auditoria.log_ddl (
            comando,
            objeto,
            tipo_objeto
        ) VALUES (
            v_registro.command_tag,      -- 'CREATE TABLE', 'DROP INDEX'...
            v_registro.object_identity,  -- 'public.cliente'
            v_registro.object_type       -- 'table', 'index', 'function'...
        );
    END LOOP;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
