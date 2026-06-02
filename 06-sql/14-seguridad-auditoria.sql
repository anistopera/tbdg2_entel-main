-- =====================================================================
-- 14 - SEGURIDAD: SCHEMA Y TABLAS DE AUDITORÍA
-- Se ejecuta al final para que 13b (roles) y 13c (usuarios) ya existan.
-- Contiene:
--   1. Schema auditoria
--   2. Tabla log_dml  (columnas alineadas con fn_auditar_dml)
--   3. Tabla log_ddl
--   4. Índices de auditoría
--   5. GRANTs sobre schema public  (movidos desde 13-seguridad-roles.sql)
--   6. GRANTs sobre schema auditoria
-- =====================================================================


-- =====================================================================
-- PASO 1: CREACIÓN DEL SCHEMA AUDITORIA
-- =====================================================================
CREATE SCHEMA IF NOT EXISTS auditoria;


-- =====================================================================
-- PASO 2: TABLA log_dml
-- Columnas alineadas con el INSERT de fn_auditar_dml en 10-procedimientos.sql:
--   esquema, tabla, operacion, pk_afectada, datos_antes, datos_despues, columnas_modif
-- =====================================================================
CREATE TABLE auditoria.log_dml (
    id_log         BIGSERIAL    PRIMARY KEY,
    fecha_hora     TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    usuario_db     VARCHAR(100),
    rol_aplicacion VARCHAR(50),
    direccion_ip   INET,
    esquema        VARCHAR(100),
    tabla          VARCHAR(100),
    operacion      CHAR(1),
    pk_afectada    TEXT,
    datos_antes    JSONB,
    datos_despues  JSONB,
    columnas_modif TEXT[]
);


-- =====================================================================
-- PASO 3: TABLA log_ddl
-- =====================================================================
CREATE TABLE auditoria.log_ddl (
    id_log       BIGSERIAL    PRIMARY KEY,
    fecha_hora   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    usuario_db   VARCHAR(100) DEFAULT current_user,
    direccion_ip INET         DEFAULT inet_client_addr(),
    comando      TEXT,
    objeto       TEXT,
    tipo_objeto  TEXT
);


-- =====================================================================
-- PASO 4: ÍNDICES DE AUDITORÍA
-- (aquí porque el schema auditoria se define en este mismo archivo)
-- =====================================================================
CREATE INDEX idx_log_dml_fecha     ON auditoria.log_dml(fecha_hora);
CREATE INDEX idx_log_dml_tabla     ON auditoria.log_dml(tabla);
CREATE INDEX idx_log_dml_usuario   ON auditoria.log_dml(usuario_db);
CREATE INDEX idx_log_dml_operacion ON auditoria.log_dml(operacion);

CREATE INDEX idx_log_ddl_fecha   ON auditoria.log_ddl(fecha_hora);
CREATE INDEX idx_log_ddl_usuario ON auditoria.log_ddl(usuario_db);


-- =====================================================================
-- PASO 5: GRANTS SOBRE SCHEMA PUBLIC
-- Se mueven desde 13-seguridad-roles.sql porque aquí los roles
-- ya fueron creados por 13b-create-roles.sql
-- =====================================================================
GRANT ALL PRIVILEGES ON SCHEMA public TO rol_admin_db;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO rol_admin_db;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO rol_admin_db;

GRANT USAGE ON SCHEMA public TO rol_app_telefonia;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO rol_app_telefonia;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO rol_app_telefonia;

GRANT USAGE ON SCHEMA public TO rol_auditoria_lectura;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO rol_auditoria_lectura;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO rol_auditoria_lectura;

-- Asignación de roles a usuarios
-- (aquí porque 13c-create-users.sql ya corrió antes que este archivo)
GRANT rol_admin_db          TO usr_admin;
GRANT rol_app_telefonia     TO usr_app;
GRANT rol_auditoria_lectura TO usr_lector;


-- =====================================================================
-- PASO 6: PERMISOS SOBRE SCHEMA AUDITORIA
-- =====================================================================
REVOKE ALL ON SCHEMA auditoria FROM PUBLIC;

-- Auditor: solo lectura
GRANT USAGE  ON SCHEMA auditoria TO rol_auditoria_lectura;
GRANT SELECT ON auditoria.log_dml TO rol_auditoria_lectura;
GRANT SELECT ON auditoria.log_ddl TO rol_auditoria_lectura;

-- Admin: lectura, sin poder borrar logs
GRANT USAGE  ON SCHEMA auditoria TO rol_admin_db;
GRANT SELECT ON auditoria.log_dml TO rol_admin_db;
GRANT SELECT ON auditoria.log_ddl TO rol_admin_db;

-- App: sin acceso directo, los triggers SECURITY DEFINER escriben por ella
REVOKE ALL ON auditoria.log_dml FROM rol_app_telefonia;
REVOKE ALL ON auditoria.log_ddl FROM rol_app_telefonia;
-- =====================================================================
-- PASO FINAL: CREAR LOS TRIGGERS DE AUDITORÍA
-- (Se ejecutan aquí porque dependen de la existencia previa de las tablas log)
-- =====================================================================

-- Tabla cliente (esquema clientes)
CREATE TRIGGER trg_audit_cliente
AFTER INSERT OR UPDATE OR DELETE ON clientes.cliente
FOR EACH ROW EXECUTE FUNCTION auditoria.fn_auditar_dml('id_cliente');

-- Tabla contrato (esquema clientes)
CREATE TRIGGER trg_audit_contrato
AFTER INSERT OR UPDATE OR DELETE ON clientes.contrato
FOR EACH ROW EXECUTE FUNCTION auditoria.fn_auditar_dml('id_contrato');

-- Tabla linea_movil (esquema linea)
CREATE TRIGGER trg_audit_linea
AFTER INSERT OR UPDATE OR DELETE ON linea.linea_movil
FOR EACH ROW EXECUTE FUNCTION auditoria.fn_auditar_dml('id_linea');

-- Tabla factura (esquema financiero)
CREATE TRIGGER trg_audit_factura
AFTER INSERT OR UPDATE OR DELETE ON financiero.factura
FOR EACH ROW EXECUTE FUNCTION auditoria.fn_auditar_dml('id_factura');

-- Tabla bolsillo (esquema financiero)
CREATE TRIGGER trg_audit_bolsillo
AFTER INSERT OR UPDATE OR DELETE ON financiero.bolsillo
FOR EACH ROW EXECUTE FUNCTION auditoria.fn_auditar_dml('id_bolsillo');

-- Tabla recarga (esquema financiero)
CREATE TRIGGER trg_audit_recarga
AFTER INSERT OR UPDATE OR DELETE ON financiero.recarga
FOR EACH ROW EXECUTE FUNCTION auditoria.fn_auditar_dml('id_recarga');

-- =====================================================================
-- EVENT TRIGGER PARA DDL
-- =====================================================================
CREATE EVENT TRIGGER trg_audit_ddl
ON ddl_command_end
EXECUTE FUNCTION auditoria.fn_auditar_ddl();