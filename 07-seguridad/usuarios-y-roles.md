# Gestión de Usuarios y Roles - Proyecto Entel

Para garantizar la seguridad de la base de datos de telecomunicaciones, se ha implementado un control de acceso basado en roles (RBAC).

## Roles Definidos
| Rol | Propósito |
| :--- | :--- |
| **rol_admin_db** | Administración operativa de la base de datos sin privilegios de superusuario. |
| **rol_app_telefonia** | Rol destinado a la conexión del backend para operaciones CRUD. |
| **rol_auditoria_lectura** | Acceso exclusivo de consulta para procesos de QA y reportes. |

## Usuarios de Acceso
Se han creado tres usuarios con credenciales seguras inyectadas mediante variables de entorno:
- `usr_admin`: Vinculado a `rol_admin_db`.
- `usr_app`: Vinculado a `rol_app_telefonia`.
- `usr_lector`: Vinculado a `rol_auditoria_lectura`.

*Nota: Las contraseñas se gestionan mediante un archivo `.env` externo para evitar su exposición en el repositorio público.*
