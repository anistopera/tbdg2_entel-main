-- =====================================================================
-- SEMANA 2 — ROW LEVEL SECURITY en esquema auditoria
-- =====================================================================
-- Objetivo:
--   usr_app (rol_app_telefonia) solo puede ver las filas donde
--   usuario_db = current_user, es decir, sus propios movimientos.
--   No puede ver los registros generados por usr_admin ni usr_lector.
--
-- usr_admin y usr_lector ven TODO (sin restricción de fila).
-- =====================================================================


-- =====================================================================
-- PASO 1: ACTIVAR RLS EN LAS TABLAS DE AUDITORÍA
-- =====================================================================

ALTER TABLE auditoria.log_dml ENABLE ROW LEVEL SECURITY;
ALTER TABLE auditoria.log_dml FORCE  ROW LEVEL SECURITY;

ALTER TABLE auditoria.log_ddl ENABLE ROW LEVEL SECURITY;
ALTER TABLE auditoria.log_ddl FORCE  ROW LEVEL SECURITY;


-- =====================================================================
-- PASO 2: POLÍTICAS PARA rol_admin_db  →  ve todo
-- FORCE obliga al owner a también pasar por RLS, así que necesita
-- su propia política permisiva o no vería ninguna fila.
-- =====================================================================

CREATE POLICY pol_admin_log_dml
    ON auditoria.log_dml
    FOR SELECT
    TO rol_admin_db
    USING (true);

CREATE POLICY pol_admin_log_ddl
    ON auditoria.log_ddl
    FOR SELECT
    TO rol_admin_db
    USING (true);


-- =====================================================================
-- PASO 3: POLÍTICAS PARA rol_auditoria_lectura  →  ve todo
-- El auditor necesita visibilidad total para cumplir su función.
-- =====================================================================

CREATE POLICY pol_lector_log_dml
    ON auditoria.log_dml
    FOR SELECT
    TO rol_auditoria_lectura
    USING (true);

CREATE POLICY pol_lector_log_ddl
    ON auditoria.log_ddl
    FOR SELECT
    TO rol_auditoria_lectura
    USING (true);


-- =====================================================================
-- PASO 4: POLÍTICAS PARA rol_app_telefonia  →  SOLO sus propias filas
-- La columna usuario_db guarda el rol de PostgreSQL con el que se
-- ejecutó la operación. current_user devuelve exactamente eso en
-- cada sesión, por lo que el filtro es automático y no manipulable
-- desde la aplicación.
-- =====================================================================

CREATE POLICY pol_app_log_dml
    ON auditoria.log_dml
    FOR SELECT
    TO rol_app_telefonia
    USING (usuario_db = current_user);   -- solo ve filas donde usuario_db = 'usr_app'

CREATE POLICY pol_app_log_ddl
    ON auditoria.log_ddl
    FOR SELECT
    TO rol_app_telefonia
    USING (usuario_db = current_user);   -- solo ve filas donde usuario_db = 'usr_app'


-- =====================================================================
-- VERIFICACIÓN
-- =====================================================================

-- 1. Confirmar que RLS está activo y forzado en ambas tablas
SELECT schemaname, tablename, rowsecurity, forcerowsecurity
FROM pg_tables
WHERE schemaname = 'auditoria';

-- 2. Ver las políticas creadas
SELECT tablename, policyname, roles, cmd, qual
FROM pg_policies
WHERE schemaname = 'auditoria'
ORDER BY tablename, policyname;

-- 3. PRUEBA RÁPIDA
--    Insertar filas de ejemplo para simular movimientos de cada usuario

-- Como usr_admin (o superuser) insertar registros de prueba:
INSERT INTO auditoria.log_dml (usuario_db, rol_aplicacion, tabla, operacion)
VALUES
    ('usr_admin',  'ADMIN',   'clientes.cliente',     'U'),
    ('usr_app',    'CLIENTE', 'financiero.bolsillo',  'I'),
    ('usr_lector', NULL,      'auditoria.log_dml',    'S');

-- Conectado como usr_app → debe ver SOLO la fila de usr_app (1 fila)
-- \c - usr_app
-- SELECT usuario_db, tabla, operacion FROM auditoria.log_dml;

-- Conectado como usr_lector → debe ver las 3 filas
-- \c - usr_lector
-- SELECT usuario_db, tabla, operacion FROM auditoria.log_dml;

-- Conectado como usr_admin → debe ver las 3 filas
-- \c - usr_admin
-- SELECT usuario_db, tabla, operacion FROM auditoria.log_dml;