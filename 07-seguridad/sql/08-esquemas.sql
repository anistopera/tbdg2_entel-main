-- =====================================================================
-- PASO 1: HARDENING DEL ESQUEMA PUBLIC
-- Antes de crear nada, se revoca el acceso abierto que PostgreSQL
-- otorga por defecto a todos los usuarios en el esquema public.
-- =====================================================================
REVOKE ALL ON SCHEMA public FROM PUBLIC;

-- =====================================================================
-- PASO 2: CREACIÓN DE ESQUEMAS
-- =====================================================================
CREATE SCHEMA IF NOT EXISTS clientes;
CREATE SCHEMA IF NOT EXISTS linea;       
CREATE SCHEMA IF NOT EXISTS servicios;   
CREATE SCHEMA IF NOT EXISTS financiero;
CREATE SCHEMA IF NOT EXISTS catalogo;
CREATE SCHEMA IF NOT EXISTS auditoria;

-- =====================================================================
-- PASO 3: PROPIEDAD DE ESQUEMAS → usr_admin
-- usr_admin es el único que puede crear/eliminar objetos dentro
-- de cada esquema. Los demás solo operan con los permisos que se
-- les otorgan explícitamente en el paso 5.
-- =====================================================================
ALTER SCHEMA clientes   OWNER TO usr_admin;
ALTER SCHEMA linea      OWNER TO usr_admin;
ALTER SCHEMA servicios  OWNER TO usr_admin;
ALTER SCHEMA financiero OWNER TO usr_admin;
ALTER SCHEMA catalogo   OWNER TO usr_admin;
ALTER SCHEMA auditoria  OWNER TO usr_admin;

-- =====================================================================
-- SEMANA 2 — MOVER TABLAS A SUS ESQUEMAS (AHORA ES EL PASO 4)
-- Ejecutar DESPUÉS de crear los esquemas y ANTES de dar privilegios.
-- =====================================================================
-- ─── ESQUEMA: clientes ───────────────────────────────────────────────
ALTER TABLE public.rol_app            SET SCHEMA clientes;
ALTER TABLE public.usuario_sistema    SET SCHEMA clientes;
ALTER TABLE public.cliente            SET SCHEMA clientes;
ALTER TABLE public.persona_natural    SET SCHEMA clientes;
ALTER TABLE public.cliente_juridico   SET SCHEMA clientes;
ALTER TABLE public.contrato           SET SCHEMA clientes;
ALTER TABLE public.contrato_servicios SET SCHEMA clientes;

-- ─── ESQUEMA: linea ──────────────────────────────────────────────────
ALTER TABLE public.chip                SET SCHEMA linea;
ALTER TABLE public.historial_chip      SET SCHEMA linea;
ALTER TABLE public.dispositivo         SET SCHEMA linea;
ALTER TABLE public.linea_movil         SET SCHEMA linea;
ALTER TABLE public.numeros_amigos      SET SCHEMA linea;
ALTER TABLE public.linea_numero_amigos SET SCHEMA linea;

-- ─── ESQUEMA: servicios ──────────────────────────────────────────────
ALTER TABLE public.modalidad_servicio SET SCHEMA servicios;
ALTER TABLE public.servicios          SET SCHEMA servicios;

-- ─── ESQUEMA: financiero ─────────────────────────────────────────────
ALTER TABLE public.tarifario                 SET SCHEMA financiero;
ALTER TABLE public.horario                   SET SCHEMA financiero;
ALTER TABLE public.tipo_recarga              SET SCHEMA financiero;
ALTER TABLE public.medio_recarga             SET SCHEMA financiero;
ALTER TABLE public.bolsillo                  SET SCHEMA financiero;
ALTER TABLE public.consumo                   SET SCHEMA financiero;
ALTER TABLE public.transferencia_credito     SET SCHEMA financiero;
ALTER TABLE public.recarga                   SET SCHEMA financiero;
ALTER TABLE public.recarga_internacional     SET SCHEMA financiero;
ALTER TABLE public.prestamo                  SET SCHEMA financiero;
ALTER TABLE public.condicion                 SET SCHEMA financiero;
ALTER TABLE public.condicion_prestamo        SET SCHEMA financiero;
ALTER TABLE public.condicion_recarga_paquete SET SCHEMA financiero;
ALTER TABLE public.factura                   SET SCHEMA financiero;
ALTER TABLE public.compra                    SET SCHEMA financiero;
ALTER TABLE public.paquete_compra            SET SCHEMA financiero;

-- ─── ESQUEMA: catalogo ───────────────────────────────────────────────
ALTER TABLE public.tipo_plan              SET SCHEMA catalogo;
ALTER TABLE public.plan                   SET SCHEMA catalogo;
ALTER TABLE public.tipo_paquete           SET SCHEMA catalogo;
ALTER TABLE public.paquete                SET SCHEMA catalogo;
ALTER TABLE public.paquete_contenido_app  SET SCHEMA catalogo;
ALTER TABLE public.plan_contenido_app     SET SCHEMA catalogo;
ALTER TABLE public.tipo_paquete_condicion SET SCHEMA catalogo;

-- ─────────────────────────────────────────────────────────────────────
-- ESQUEMA: auditoria  (estas ya deben crearse directamente en auditoria
-- desde el DDL, pero si cayeron en public se mueven aquí)
-- ─────────────────────────────────────────────────────────────────────
ALTER TABLE IF EXISTS public.log_dml SET SCHEMA auditoria;
ALTER TABLE IF EXISTS public.log_ddl SET SCHEMA auditoria;


-- =====================================================================
-- PASO 5: PRIVILEGIOS POR ROL Y ESQUEMA
-- Ahora que las tablas están en sus esquemas, reciben los permisos.
-- =====================================================================

-- ─────────────────────────────────────────────────────────────────────
-- 5.1  rol_admin_db  →  acceso total a esquemas de negocio
-- ─────────────────────────────────────────────────────────────────────
GRANT USAGE ON SCHEMA clientes, linea, servicios, financiero, catalogo, auditoria TO rol_admin_db;

GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA clientes   TO rol_admin_db;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA linea       TO rol_admin_db;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA servicios   TO rol_admin_db;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA financiero  TO rol_admin_db;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA catalogo    TO rol_admin_db;

-- auditoria: lectura + inserción, pero NUNCA modificación ni borrado
GRANT SELECT, INSERT ON ALL TABLES IN SCHEMA auditoria TO rol_admin_db;

-- Para tablas futuras
ALTER DEFAULT PRIVILEGES IN SCHEMA clientes   GRANT ALL PRIVILEGES           ON TABLES TO rol_admin_db;
ALTER DEFAULT PRIVILEGES IN SCHEMA linea       GRANT ALL PRIVILEGES           ON TABLES TO rol_admin_db;
ALTER DEFAULT PRIVILEGES IN SCHEMA servicios   GRANT ALL PRIVILEGES           ON TABLES TO rol_admin_db;
ALTER DEFAULT PRIVILEGES IN SCHEMA financiero  GRANT ALL PRIVILEGES           ON TABLES TO rol_admin_db;
ALTER DEFAULT PRIVILEGES IN SCHEMA catalogo    GRANT ALL PRIVILEGES           ON TABLES TO rol_admin_db;
ALTER DEFAULT PRIVILEGES IN SCHEMA auditoria   GRANT SELECT, INSERT           ON TABLES TO rol_admin_db;

-- ─────────────────────────────────────────────────────────────────────
-- 5.2  rol_app_telefonia  →  CRUD en operaciones, SELECT en catálogos
-- ─────────────────────────────────────────────────────────────────────
GRANT USAGE ON SCHEMA clientes, linea, servicios, financiero, catalogo TO rol_app_telefonia;

-- clientes: CRUD completo
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA clientes TO rol_app_telefonia;

-- linea: CRUD completo
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA linea TO rol_app_telefonia;

-- servicios: solo lectura
GRANT SELECT ON ALL TABLES IN SCHEMA servicios TO rol_app_telefonia;

-- financiero: sin DELETE para preservar historial transaccional
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA financiero TO rol_app_telefonia;

-- catalogo: solo lectura
GRANT SELECT ON ALL TABLES IN SCHEMA catalogo TO rol_app_telefonia;

-- auditoria: sin acceso directo
REVOKE ALL ON SCHEMA auditoria FROM rol_app_telefonia;

-- Para tablas futuras
ALTER DEFAULT PRIVILEGES IN SCHEMA clientes   GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO rol_app_telefonia;
ALTER DEFAULT PRIVILEGES IN SCHEMA linea       GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO rol_app_telefonia;
ALTER DEFAULT PRIVILEGES IN SCHEMA servicios   GRANT SELECT                          ON TABLES TO rol_app_telefonia;
ALTER DEFAULT PRIVILEGES IN SCHEMA financiero  GRANT SELECT, INSERT, UPDATE          ON TABLES TO rol_app_telefonia;
ALTER DEFAULT PRIVILEGES IN SCHEMA catalogo    GRANT SELECT                          ON TABLES TO rol_app_telefonia;

-- ─────────────────────────────────────────────────────────────────────
-- 5.3  rol_auditoria_lectura  →  SELECT en todo
-- ─────────────────────────────────────────────────────────────────────
GRANT USAGE ON SCHEMA clientes, linea, servicios, financiero, catalogo, auditoria TO rol_auditoria_lectura;

GRANT SELECT ON ALL TABLES IN SCHEMA clientes   TO rol_auditoria_lectura;
GRANT SELECT ON ALL TABLES IN SCHEMA linea       TO rol_auditoria_lectura;
GRANT SELECT ON ALL TABLES IN SCHEMA servicios   TO rol_auditoria_lectura;
GRANT SELECT ON ALL TABLES IN SCHEMA financiero  TO rol_auditoria_lectura;
GRANT SELECT ON ALL TABLES IN SCHEMA catalogo    TO rol_auditoria_lectura;
GRANT SELECT ON ALL TABLES IN SCHEMA auditoria   TO rol_auditoria_lectura;

-- Para tablas futuras
ALTER DEFAULT PRIVILEGES IN SCHEMA clientes   GRANT SELECT ON TABLES TO rol_auditoria_lectura;
ALTER DEFAULT PRIVILEGES IN SCHEMA linea       GRANT SELECT ON TABLES TO rol_auditoria_lectura;
ALTER DEFAULT PRIVILEGES IN SCHEMA servicios   GRANT SELECT ON TABLES TO rol_auditoria_lectura;
ALTER DEFAULT PRIVILEGES IN SCHEMA financiero  GRANT SELECT ON TABLES TO rol_auditoria_lectura;
ALTER DEFAULT PRIVILEGES IN SCHEMA catalogo    GRANT SELECT ON TABLES TO rol_auditoria_lectura;
ALTER DEFAULT PRIVILEGES IN SCHEMA auditoria   GRANT SELECT ON TABLES TO rol_auditoria_lectura;


-- =====================================================================
-- PASO 6: PRIVILEGIOS SOBRE SEQUENCES (necesarios para INSERT)
-- =====================================================================
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA clientes   TO rol_app_telefonia;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA linea       TO rol_app_telefonia;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA financiero  TO rol_app_telefonia;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA catalogo    TO rol_app_telefonia;

GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA auditoria   TO rol_admin_db;

ALTER DEFAULT PRIVILEGES IN SCHEMA clientes   GRANT USAGE, SELECT ON SEQUENCES TO rol_app_telefonia;
ALTER DEFAULT PRIVILEGES IN SCHEMA linea       GRANT USAGE, SELECT ON SEQUENCES TO rol_app_telefonia;
ALTER DEFAULT PRIVILEGES IN SCHEMA financiero  GRANT USAGE, SELECT ON SEQUENCES TO rol_app_telefonia;
ALTER DEFAULT PRIVILEGES IN SCHEMA catalogo    GRANT USAGE, SELECT ON SEQUENCES TO rol_app_telefonia;
ALTER DEFAULT PRIVILEGES IN SCHEMA auditoria   GRANT USAGE, SELECT ON SEQUENCES TO rol_admin_db;

-- =====================================================================
-- PASO 8: CONFIGURAR search_path EN CADA ROL
-- =====================================================================
ALTER ROLE rol_admin_db SET search_path = clientes, linea, servicios, financiero, catalogo, auditoria, public;
ALTER ROLE rol_app_telefonia SET search_path = clientes, linea, servicios, financiero, catalogo, public;
ALTER ROLE rol_auditoria_lectura SET search_path = clientes, linea, servicios, financiero, catalogo, auditoria, public;

-- Para los superusuarios
ALTER ROLE usr_admin SET search_path = clientes, linea, servicios, financiero, catalogo, auditoria, public;

-- =====================================================================
-- VERIFICACIÓN FINAL
-- =====================================================================
-- Esquemas creados y sus dueños
SELECT schema_name, schema_owner
FROM information_schema.schemata
WHERE schema_name IN ('clientes','linea','servicios','financiero','catalogo','auditoria')
ORDER BY schema_name;

-- Privilegios por rol sobre cada esquema
SELECT grantor, grantee, table_schema, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE table_schema IN ('clientes','linea','servicios','financiero','catalogo','auditoria')
  AND grantee IN ('rol_admin_db','rol_app_telefonia','rol_auditoria_lectura')
ORDER BY grantee, table_schema, table_name;

-- Listar todas las tablas con su esquema final
SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema IN ('clientes','linea','servicios','financiero','catalogo','auditoria')
  AND table_type = 'BASE TABLE'
ORDER BY table_schema, table_name;
