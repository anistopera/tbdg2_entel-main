-- =========================================================================
-- ARCHIVO: seguridad-columnas.sql
-- Seguridad por Columna
-- TABLAS: chip, bolsillo, contrato
-- =========================================================================


-- =========================================================================
-- TABLA chip
-- puk e imsi  → solo rol_admin_db
-- pin e imsi  → rol_auditoria_lectura también puede verlos
-- rol_app_telefonia → solo columnas operativas (iccid, estado, tipo_sim)
-- =========================================================================

-- Quitar SELECT general en chip a roles no admin
REVOKE SELECT ON chip FROM rol_app_telefonia;
REVOKE SELECT ON chip FROM rol_auditoria_lectura;

-- rol_app_telefonia: solo columnas operativas, nunca imsi / pin / puk
GRANT SELECT (id_chip, iccid, estado, tipo_sim)
    ON chip TO rol_app_telefonia;

-- rol_auditoria_lectura: puede ver pin e imsi para auditoría técnica
-- pero NO el puk (código de desbloqueo crítico)
GRANT SELECT (id_chip, iccid, estado, tipo_sim, pin, imsi)
    ON chip TO rol_auditoria_lectura;

-- rol_admin_db ya tiene ALL PRIVILEGES — ve todo sin cambios


-- =========================================================================
-- TABLA bolsillo
-- credito_regular, credito_promo, sms, minutos
-- → ningún rol puede hacer UPDATE sobre estas columnas
-- → solo triggers internos del sistema las modifican
-- =========================================================================

-- Quitar SELECT y UPDATE general en bolsillo
REVOKE SELECT ON bolsillo FROM rol_app_telefonia;
REVOKE SELECT ON bolsillo FROM rol_auditoria_lectura;
REVOKE UPDATE ON bolsillo FROM rol_app_telefonia;
REVOKE UPDATE ON bolsillo FROM rol_auditoria_lectura;
REVOKE UPDATE ON bolsillo FROM rol_admin_db;

-- rol_app_telefonia: ve y actualiza solo campos operativos
-- nunca toca credito_regular, credito_promo, sms ni minutos
GRANT SELECT (
    id_bolsillo,
    id_linea,
    fecha_actualizacion,
    megas,
    saldo_suficiente,
    estado_doble_carga,
    usar_credito
) ON bolsillo TO rol_app_telefonia;

GRANT UPDATE (
    fecha_actualizacion,
    megas,
    saldo_suficiente,
    estado_doble_carga,
    usar_credito
) ON bolsillo TO rol_app_telefonia;

-- rol_auditoria_lectura: puede ver TODO para auditar, sin modificar nada
GRANT SELECT ON bolsillo TO rol_auditoria_lectura;

-- rol_admin_db: SELECT completo y UPDATE solo en campos no financieros
-- credito_regular, credito_promo, sms y minutos quedan protegidos
GRANT SELECT ON bolsillo TO rol_admin_db;

GRANT UPDATE (
    fecha_actualizacion,
    megas,
    saldo_suficiente,
    estado_doble_carga,
    usar_credito
) ON bolsillo TO rol_admin_db;


-- =========================================================================
-- TABLA contrato
-- documento_contrato → solo rol_auditoria_lectura y rol_admin_db
-- rol_app_telefonia  → nunca puede ver el documento del contrato
-- =========================================================================

-- Quitar SELECT general en contrato
REVOKE SELECT ON contrato FROM rol_app_telefonia;
REVOKE SELECT ON contrato FROM rol_auditoria_lectura;

-- rol_app_telefonia: columnas operativas, sin documento_contrato
GRANT SELECT (
    id_contrato,
    id_cliente,
    numero_contrato,
    fecha_suscripcion,
    lugar_suscripcion,
    vigencia_contrato,
    fecha_expiracion,
    estado_contrato
) ON contrato TO rol_app_telefonia;

-- rol_auditoria_lectura: SELECT completo incluyendo documento_contrato
GRANT SELECT ON contrato TO rol_auditoria_lectura;

-- rol_admin_db ya tiene ALL PRIVILEGES — ve y modifica todo
