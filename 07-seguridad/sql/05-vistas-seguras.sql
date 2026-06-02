-- =========================================================================
-- VISTA SEGURA 
-- Refleja exactamente las columnas permitidas para rol_app_telefonia
-- ya que es el rol de mayor uso en la aplicación
-- =========================================================================

-- Eliminar la vista anterior si existe
DROP VIEW IF EXISTS vista_atencion_cliente CASCADE;
DROP VIEW IF EXISTS vista_cliente_segura CASCADE;
DROP VIEW IF EXISTS vista_bolsillo_segura CASCADE;
DROP VIEW IF EXISTS vista_contrato_segura CASCADE;
DROP VIEW IF EXISTS vista_chip_segura CASCADE;

-- -------------------------------------------------------------------------
-- Vista 1: chip — excluye imsi, puk y pin (columnas sensibles)
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW vista_chip_segura AS
SELECT
    id_chip,
    iccid,
    estado,
    tipo_sim
    -- imsi  → excluido: solo DBA y auditor
    -- pin   → excluido: solo auditor y DBA
    -- puk   → excluido: solo DBA
FROM chip;

GRANT SELECT ON vista_chip_segura TO rol_app_telefonia;
GRANT SELECT ON vista_chip_segura TO rol_servicio_cliente;
-- El auditor usa la tabla directamente con sus permisos por columna


-- -------------------------------------------------------------------------
-- Vista 2: bolsillo — excluye credito_regular, credito_promo, sms, minutos
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW vista_bolsillo_segura AS
SELECT
    id_bolsillo,
    id_linea,
    fecha_actualizacion,
    megas,
    saldo_suficiente,
    estado_doble_carga,
    usar_credito
    -- credito_regular → excluido: no actualizable por ningún rol
    -- credito_promo   → excluido: no actualizable por ningún rol
    -- sms             → excluido: no actualizable por ningún rol
    -- minutos         → excluido: no actualizable por ningún rol
FROM bolsillo;

GRANT SELECT ON vista_bolsillo_segura TO rol_app_telefonia;
GRANT SELECT ON vista_bolsillo_segura TO rol_servicio_cliente;


-- -------------------------------------------------------------------------
-- Vista 3: contrato — excluye documento_contrato
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW vista_contrato_segura AS
SELECT
    id_contrato,
    id_cliente,
    numero_contrato,
    fecha_suscripcion,
    lugar_suscripcion,
    vigencia_contrato,
    fecha_expiracion,
    estado_contrato
    -- documento_contrato → excluido: solo auditor y DBA
FROM contrato;

GRANT SELECT ON vista_contrato_segura TO rol_app_telefonia;
GRANT SELECT ON vista_contrato_segura TO rol_servicio_cliente;


-- -------------------------------------------------------------------------
-- Vista 4: vista de atención al cliente (consolida todo)
-- Usada por rol_servicio_cliente para atender en ventanilla
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW vista_atencion_cliente AS
SELECT
    -- Datos del cliente
    c.id_cliente,
    c.nombres,
    c.apellido_paterno,
    c.apellido_materno,
    c.correo,
    c.ciudad,
    c.tipo_cliente,
    -- Datos de la línea
    l.id_linea,
    l.numero_telefono,
    l.estado_linea,
    l.fecha_activacion,
    -- Bolsillo: sin saldos exactos ni recursos no actualizables
    b.id_bolsillo,
    b.megas,
    b.saldo_suficiente,
    b.estado_doble_carga,
    -- Chip: sin imsi, pin ni puk
    ch.id_chip,
    ch.iccid,
    ch.estado        AS estado_chip,
    ch.tipo_sim,
    -- Plan
    p.nom_plan,
    p.tarifa_mensual,
    -- Contrato: sin documento_contrato
    co.numero_contrato,
    co.fecha_suscripcion,
    co.vigencia_contrato,
    co.estado_contrato,
    -- Modalidad
    m.nombre_modalidad
FROM cliente c
JOIN linea_movil l  ON l.id_cliente    = c.id_cliente
JOIN bolsillo b     ON b.id_linea      = l.id_linea
JOIN chip ch        ON ch.id_chip      = l.id_chip
JOIN plan p         ON p.id_plan       = l.id_plan
JOIN modalidad_servicio m ON m.id_modalidad_servicio = l.id_modalidad
LEFT JOIN contrato co ON co.id_cliente = c.id_cliente
    AND co.estado_contrato = 'vigente';

GRANT SELECT ON vista_atencion_cliente TO rol_servicio_cliente;
GRANT SELECT ON vista_atencion_cliente TO rol_app_telefonia;
