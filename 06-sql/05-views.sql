-- =====================================================================
-- SISTEMA DE TELEFONIA MOVIL - VISTAS UTILES
-- Base de Datos: PostgreSQL
-- Fecha: 2026-05-13
-- =====================================================================

-- 1. FUNCION AYUDANTE PARA LAS VISTAS (Debe crearse primero)
CREATE OR REPLACE FUNCTION fn_nombre_completo_cliente(p_id_cliente UUID)
RETURNS VARCHAR AS $$
DECLARE
    v_nombre_completo VARCHAR(150);
    v_tipo_cliente CHAR(1);
BEGIN
    SELECT tipo_cliente INTO v_tipo_cliente
    FROM cliente
    WHERE id_cliente = p_id_cliente;
    
    IF v_tipo_cliente = 'J' THEN
        SELECT cj.nom_empresa INTO v_nombre_completo
        FROM cliente_juridico cj
        WHERE cj.id_cliente = p_id_cliente;
    ELSE
        SELECT CONCAT(c.nombres, ' ', COALESCE(c.apellido_paterno, ''), ' ', COALESCE(c.apellido_materno, ''))
        INTO v_nombre_completo
        FROM cliente c
        WHERE c.id_cliente = p_id_cliente;
    END IF;
    
    RETURN TRIM(v_nombre_completo);
END;
$$ LANGUAGE plpgsql;

-- =====================================================================

-- Vista: Facturas con calculo dinamico de mora
CREATE OR REPLACE VIEW vw_facturas_mora AS
SELECT 
    f.id_factura,
    f.id_linea,
    f.nombre_razon_social,
    f.ci_nit,
    f.monto,
    f.fecha_emision,
    f.fecha_limite,
    CASE 
        WHEN CURRENT_DATE > f.fecha_limite THEN
            EXTRACT(YEAR FROM AGE(CURRENT_DATE, f.fecha_limite)) * 12 
            + EXTRACT(MONTH FROM AGE(CURRENT_DATE, f.fecha_limite))
        ELSE 0
    END AS meses_retraso_actual,
    CASE 
        WHEN CURRENT_DATE > f.fecha_limite THEN
            (CURRENT_DATE - f.fecha_limite)
        ELSE 0
    END AS dias_retraso_actual,
    CASE 
        WHEN CURRENT_DATE > f.fecha_limite THEN
            f.monto * 0.02 * (
                EXTRACT(YEAR FROM AGE(CURRENT_DATE, f.fecha_limite)) * 12 
                + EXTRACT(MONTH FROM AGE(CURRENT_DATE, f.fecha_limite))
            )
        ELSE 0
    END AS intereses_calculados,
    CASE 
        WHEN f.factura_diferida = TRUE THEN 'Pagada'
        WHEN CURRENT_DATE > f.fecha_limite THEN 'Vencida'
        ELSE 'Vigente'
    END AS estado_real
FROM factura f;

-- Vista: Contratos con dias restantes
CREATE OR REPLACE VIEW vw_contratos_estado AS
SELECT 
    c.id_contrato,
    c.numero_contrato,
    fn_nombre_completo_cliente(c.id_cliente) AS cliente,
    c.fecha_suscripcion,
    c.vigencia_contrato AS vigencia_meses,
    c.fecha_expiracion,
    (c.fecha_expiracion - CURRENT_DATE) AS dias_restantes,
    CASE 
        WHEN c.fecha_expiracion < CURRENT_DATE THEN 'Vencido'
        WHEN (c.fecha_expiracion - CURRENT_DATE) <= 30 THEN 'Por vencer'
        ELSE 'Vigente'
    END AS estado_calculado,
    c.estado_contrato
FROM contrato c;

-- Vista: Bolsillos con detalle de linea y cliente
CREATE OR REPLACE VIEW vw_bolsillos_detalle AS
SELECT 
    b.id_bolsillo,
    lm.numero_telefono,
    fn_nombre_completo_cliente(lm.id_cliente) AS cliente,
    b.credito_regular,
    b.credito_promo,
    (b.credito_regular + b.credito_promo) AS credito_total,
    b.megas,
    b.sms,
    b.minutos,
    b.saldo_suficiente,
    b.estado_doble_carga,
    b.fecha_actualizacion
FROM bolsillo b
INNER JOIN linea_movil lm ON b.id_linea = lm.id_linea;


/*
-- =====================================================================
-- 15 - VISTAS SEGURAS (Semana 2 - TG4)
-- Versiones blindadas de las vistas operativas con filtro por usuario.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. VISTA: Mis facturas (cliente ve solo las suyas)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_mis_facturas
WITH (security_barrier = true) AS
SELECT
    f.id_factura,
    f.id_linea,
    f.monto,
    f.fecha_emision,
    f.fecha_limite,
    CASE
        WHEN CURRENT_DATE > f.fecha_limite THEN
            (CURRENT_DATE - f.fecha_limite)
        ELSE 0
    END AS dias_retraso,
    CASE
        WHEN f.factura_diferida = TRUE THEN 'Pagada'
        WHEN CURRENT_DATE > f.fecha_limite THEN 'Vencida'
        ELSE 'Vigente'
    END AS estado_real
    -- NOTA: omitimos ci_nit y nombre_razon_social: el cliente ya sabe quién es
FROM factura f
WHERE f.id_linea IN (
    SELECT lm.id_linea
    FROM linea_movil lm
    JOIN cliente c ON c.id_cliente = lm.id_cliente
    WHERE c.correo = current_user
);

-- ---------------------------------------------------------------------
-- 2. VISTA: Mis contratos
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_mis_contratos
WITH (security_barrier = true) AS
SELECT
    c.id_contrato,
    c.numero_contrato,
    c.fecha_suscripcion,
    c.vigencia_contrato AS vigencia_meses,
    c.fecha_expiracion,
    (c.fecha_expiracion - CURRENT_DATE) AS dias_restantes,
    c.estado_contrato
FROM contrato c
JOIN cliente cl ON cl.id_cliente = c.id_cliente
WHERE cl.correo = current_user;

-- ---------------------------------------------------------------------
-- 3. VISTA: Mi saldo (bolsillo del cliente actual)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_mi_saldo
WITH (security_barrier = true) AS
SELECT
    lm.numero_telefono,
    b.credito_regular,
    b.credito_promo,
    (b.credito_regular + b.credito_promo) AS credito_total,
    b.megas,
    b.sms,
    b.minutos,
    b.saldo_suficiente,
    b.fecha_actualizacion
FROM bolsillo b
JOIN linea_movil lm ON lm.id_linea = b.id_linea
JOIN cliente c ON c.id_cliente = lm.id_cliente
WHERE c.correo = current_user;

-- ---------------------------------------------------------------------
-- 4. VISTA ANALÍTICA PARA AUDITORÍA (sin datos personales)
-- El rol auditor puede ver tendencias pero NO identificar clientes.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_facturas_anonimizadas
WITH (security_barrier = true) AS
SELECT
    LEFT(f.id_factura, 4) || '****' AS factura_parcial,
    -- Anonimizar CI/NIT: solo mostrar primeros 3 caracteres
    LEFT(f.ci_nit, 3) || '****' AS ci_nit_anonimo,
    f.monto,
    f.fecha_emision,
    f.fecha_limite,
    CASE
        WHEN f.factura_diferida THEN 'Pagada'
        WHEN CURRENT_DATE > f.fecha_limite THEN 'Vencida'
        ELSE 'Vigente'
    END AS estado
FROM factura f;

-- =====================================================================
-- PERMISOS SOBRE LAS VISTAS
-- =====================================================================

-- Cliente final (rol de aplicación que actúa "en nombre de" un cliente):
-- Acceso solo a las vistas "mis_*"
GRANT SELECT ON vw_mis_facturas  TO rol_app_telefonia;
GRANT SELECT ON vw_mis_contratos TO rol_app_telefonia;
GRANT SELECT ON vw_mi_saldo      TO rol_app_telefonia;

-- Auditor: solo vistas anonimizadas + estado de contratos sin nombre
GRANT SELECT ON vw_facturas_anonimizadas TO rol_auditoria_lectura;

-- Admin: ve todo (incluyendo las vistas originales sin filtro)
GRANT SELECT ON vw_facturas_mora      TO rol_admin_db;
GRANT SELECT ON vw_contratos_estado   TO rol_admin_db;
GRANT SELECT ON vw_bolsillos_detalle  TO rol_admin_db;

-- Revocar acceso de las vistas originales a roles no-admin
REVOKE ALL ON vw_facturas_mora     FROM rol_app_telefonia, rol_auditoria_lectura;
REVOKE ALL ON vw_contratos_estado  FROM rol_app_telefonia, rol_auditoria_lectura;
REVOKE ALL ON vw_bolsillos_detalle FROM rol_app_telefonia, rol_auditoria_lectura;
*/