# Matriz de Privilegios y Control de Acceso

Se aplica el principio de mínimo privilegio para restringir las acciones de cada usuario sobre el esquema `public`.

## Matriz de Permisos
| Objeto (Tablas) | rol_admin_db | rol_app_telefonia | rol_auditoria_lectura |
| :--- | :---: | :---: | :---: |
| **SELECT** | Concedido | Concedido | Concedido |
| **INSERT** | Concedido | Concedido | Denegado |
| **UPDATE** | Concedido | Concedido | Denegado |
| **DELETE** | Concedido | Concedido | Denegado |
| **DDL (CREATE/DROP)** | Concedido | Denegado | Denegado |

## Implementación Técnica
Se ha revocado el acceso por defecto al esquema `public` (`REVOKE ALL ON SCHEMA public FROM PUBLIC`) para asegurar que solo los roles autorizados puedan interactuar con las tablas de clientes, líneas y facturación.
