-- =========================================================================
-- ARCHIVO: 04-revokes.sql
-- OBJETIVO: Hardening - Revocar permisos públicos por defecto
-- =========================================================================
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
