
-- 2. CREACIÓN DE ROLES DE GRUPO (Plantillas RBAC sin permisos de Login)
-- Rol para administración operativa (mantenimiento y estructura)
CREATE ROLE rol_admin_db NOSUPERUSER CREATEDB CREATEROLE;

-- Rol para la aplicación (Backend/API para gestionar clientes y líneas)
CREATE ROLE rol_app_telefonia NOSUPERUSER;

-- Rol para auditoría, QA y generación de reportes
CREATE ROLE rol_auditoria_lectura NOSUPERUSER;
