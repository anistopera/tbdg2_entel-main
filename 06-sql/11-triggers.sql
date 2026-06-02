-- =====================================================================
-- 1. TRIGGERS DE GENERACIÓN DE PK PARA CATÁLOGOS
--    Se asigna un prefijo distinto a cada tabla.
-- =====================================================================

DROP TRIGGER IF EXISTS tr_pk_modalidad_servicio ON modalidad_servicio;
CREATE TRIGGER tr_pk_modalidad_servicio
BEFORE INSERT ON modalidad_servicio
FOR EACH ROW EXECUTE FUNCTION fn_generar_pk_catalogo_general('MOD');

DROP TRIGGER IF EXISTS tr_pk_servicios ON servicios;
CREATE TRIGGER tr_pk_servicios
BEFORE INSERT ON servicios
FOR EACH ROW EXECUTE FUNCTION fn_generar_pk_catalogo_general('SERV');

DROP TRIGGER IF EXISTS tr_pk_tipo_plan ON tipo_plan;
CREATE TRIGGER tr_pk_tipo_plan
BEFORE INSERT ON tipo_plan
FOR EACH ROW EXECUTE FUNCTION fn_generar_pk_catalogo_general('TP');

DROP TRIGGER IF EXISTS tr_pk_tipo_paquete ON tipo_paquete;
CREATE TRIGGER tr_pk_tipo_paquete
BEFORE INSERT ON tipo_paquete
FOR EACH ROW EXECUTE FUNCTION fn_generar_pk_catalogo_general('TPQ');

DROP TRIGGER IF EXISTS tr_pk_tipo_recarga ON tipo_recarga;
CREATE TRIGGER tr_pk_tipo_recarga
BEFORE INSERT ON tipo_recarga
FOR EACH ROW EXECUTE FUNCTION fn_generar_pk_catalogo_general('TR');

DROP TRIGGER IF EXISTS tr_pk_medio_recarga ON medio_recarga;
CREATE TRIGGER tr_pk_medio_recarga
BEFORE INSERT ON medio_recarga
FOR EACH ROW EXECUTE FUNCTION fn_generar_pk_catalogo_general('MR');

DROP TRIGGER IF EXISTS tr_pk_horario ON horario;
CREATE TRIGGER tr_pk_horario
BEFORE INSERT ON horario
FOR EACH ROW EXECUTE FUNCTION fn_generar_pk_catalogo_general('HOR');

DROP TRIGGER IF EXISTS tr_pk_tarifario ON tarifario;
CREATE TRIGGER tr_pk_tarifario
BEFORE INSERT ON tarifario
FOR EACH ROW EXECUTE FUNCTION fn_generar_pk_catalogo_general('TAR');

DROP TRIGGER IF EXISTS tr_pk_factura ON factura;
CREATE TRIGGER tr_pk_factura
BEFORE INSERT ON factura
FOR EACH ROW EXECUTE FUNCTION fn_generar_pk_catalogo_general('FACT');

-- =====================================================================
-- 2. TRIGGER PARA RECARGA (procesamiento consolidado del bolsillo)
-- =====================================================================

DROP TRIGGER IF EXISTS trg_recarga_procesar ON recarga;
CREATE TRIGGER trg_recarga_procesar
AFTER INSERT ON recarga
FOR EACH ROW
EXECUTE FUNCTION fn_recarga_procesar_bolsillo();

-- =====================================================================
-- 3. TRIGGERS PARA CONTRATO
-- =====================================================================

DROP TRIGGER IF EXISTS trg_contrato_before_insert ON contrato;
CREATE TRIGGER trg_contrato_before_insert
BEFORE INSERT ON contrato
FOR EACH ROW
EXECUTE FUNCTION fn_contrato_calcular_expiracion();

DROP TRIGGER IF EXISTS trg_contrato_before_update ON contrato;
CREATE TRIGGER trg_contrato_before_update
BEFORE UPDATE ON contrato
FOR EACH ROW
EXECUTE FUNCTION fn_contrato_actualizar_expiracion();

-- =====================================================================
-- 4. TRIGGERS PARA CONTRATO_SERVICIOS
-- =====================================================================

DROP TRIGGER IF EXISTS trg_cservicio_before_insert ON contrato_servicios;
CREATE TRIGGER trg_cservicio_before_insert
BEFORE INSERT ON contrato_servicios
FOR EACH ROW
EXECUTE FUNCTION fn_cservicio_calcular_expiracion();

DROP TRIGGER IF EXISTS trg_cservicio_before_update ON contrato_servicios;
CREATE TRIGGER trg_cservicio_before_update
BEFORE UPDATE ON contrato_servicios
FOR EACH ROW
EXECUTE FUNCTION fn_cservicio_manejar_baja();

-- =====================================================================
-- 5. TRIGGERS PARA FACTURA (cálculo de retraso e intereses)
-- =====================================================================

DROP TRIGGER IF EXISTS trg_factura_before_insert ON factura;
CREATE TRIGGER trg_factura_before_insert
BEFORE INSERT ON factura
FOR EACH ROW
EXECUTE FUNCTION fn_factura_calcular_retraso();

DROP TRIGGER IF EXISTS trg_factura_before_update ON factura;
CREATE TRIGGER trg_factura_before_update
BEFORE UPDATE ON factura
FOR EACH ROW
EXECUTE FUNCTION fn_factura_calcular_retraso();

-- =====================================================================
-- 6. TRIGGER PARA LINEA_MOVIL (crear bolsillo automáticamente)
-- =====================================================================

DROP TRIGGER IF EXISTS trg_linea_after_insert ON linea_movil;
CREATE TRIGGER trg_linea_after_insert
AFTER INSERT ON linea_movil
FOR EACH ROW
EXECUTE FUNCTION fn_linea_crear_bolsillo();

-- =====================================================================
-- 7. TRIGGER PARA CONSUMO (descontar del bolsillo)
-- =====================================================================

DROP TRIGGER IF EXISTS trg_consumo_after_insert ON consumo;
CREATE TRIGGER trg_consumo_after_insert
AFTER INSERT ON consumo
FOR EACH ROW
EXECUTE FUNCTION fn_consumo_descontar_bolsillo();

-- =====================================================================
-- 8. TRIGGER PARA TRANSFERENCIA_CREDITO (mover saldo)
-- =====================================================================

DROP TRIGGER IF EXISTS trg_transferencia_procesar ON transferencia_credito;
CREATE TRIGGER trg_transferencia_procesar
AFTER INSERT OR UPDATE ON transferencia_credito
FOR EACH ROW
EXECUTE FUNCTION fn_transferencia_mover_saldo();

-- =====================================================================
-- 9. TRIGGER PARA PRESTAMO (acreditar el préstamo)
-- =====================================================================

DROP TRIGGER IF EXISTS trg_prestamo_before_insert ON prestamo;
CREATE TRIGGER trg_prestamo_before_insert
BEFORE INSERT ON prestamo
FOR EACH ROW
EXECUTE FUNCTION fn_prestamo_otorgar();

-- =====================================================================
-- 10. TRIGGER PARA PAQUETE_COMPRA (sumar recursos del paquete)
-- =====================================================================

DROP TRIGGER IF EXISTS trg_paqcompra_before_insert ON paquete_compra;
CREATE TRIGGER trg_paqcompra_before_insert
BEFORE INSERT ON paquete_compra
FOR EACH ROW
EXECUTE FUNCTION fn_paqcompra_sumar_recursos();

-- =====================================================================
-- 11. TRIGGER PARA BOLSILLO (validar saldo_suficiente)
-- =====================================================================

DROP TRIGGER IF EXISTS trg_bolsillo_before_update ON bolsillo;
CREATE TRIGGER trg_bolsillo_before_update
BEFORE UPDATE ON bolsillo
FOR EACH ROW
EXECUTE FUNCTION fn_bolsillo_validar_saldo();

-- =====================================================================
-- 12. TRIGGER PARA CHIP (registrar historial al cambiar estado)
-- =====================================================================

DROP TRIGGER IF EXISTS trg_chip_after_update ON chip;
CREATE TRIGGER trg_chip_after_update
AFTER UPDATE ON chip
FOR EACH ROW
EXECUTE FUNCTION fn_chip_crear_historial();

-- =====================================================================
-- 13. TRIGGERS PARA NUMEROS_AMIGOS / LINEA_NUMERO_AMIGOS
-- =====================================================================

DROP TRIGGER IF EXISTS trg_amigos_before_insert ON linea_numero_amigos;
CREATE TRIGGER trg_amigos_before_insert
BEFORE INSERT ON linea_numero_amigos
FOR EACH ROW
EXECUTE FUNCTION fn_validar_limite_amigos();

DROP TRIGGER IF EXISTS trg_amigos_after_insert ON linea_numero_amigos;
CREATE TRIGGER trg_amigos_after_insert
AFTER INSERT ON linea_numero_amigos
FOR EACH ROW
EXECUTE FUNCTION fn_actualizar_contador_amigos();

DROP TRIGGER IF EXISTS trg_amigos_after_update ON linea_numero_amigos;
CREATE TRIGGER trg_amigos_after_update
AFTER UPDATE ON linea_numero_amigos
FOR EACH ROW
EXECUTE FUNCTION fn_actualizar_contador_amigos();

DROP TRIGGER IF EXISTS trg_amigos_after_delete ON linea_numero_amigos;
CREATE TRIGGER trg_amigos_after_delete
AFTER DELETE ON linea_numero_amigos
FOR EACH ROW
EXECUTE FUNCTION fn_actualizar_contador_amigos();

-- =====================================================================
-- 14. VALIDACIÓN DE CARGUITA FELIZ
-- =====================================================================
DROP TRIGGER IF EXISTS trg_recarga_validar_condicion ON recarga;
CREATE TRIGGER trg_recarga_validar_condicion
BEFORE INSERT ON recarga
FOR EACH ROW
EXECUTE FUNCTION fn_validar_condicion_recarga();

-- =====================================================================
-- 15. VALIDACIÓN DE PRÉSTAMO
-- =====================================================================
DROP TRIGGER IF EXISTS trg_a_prestamo_validar ON prestamo;
CREATE TRIGGER trg_a_prestamo_validar
BEFORE INSERT ON prestamo
FOR EACH ROW
EXECUTE FUNCTION fn_validar_condicion_prestamo();

-- =====================================================================
-- 16. DESCUENTO AUTOMÁTICO DE monto_cobrado EN CONSUMO
-- =====================================================================
DROP TRIGGER IF EXISTS trg_consumo_descontar_dinero ON consumo;
CREATE TRIGGER trg_consumo_descontar_dinero
AFTER INSERT ON consumo
FOR EACH ROW
EXECUTE FUNCTION fn_consumo_descontar_dinero();

-- =====================================================================
-- FIN DEL SCRIPT DE TRIGGERS
-- =====================================================================