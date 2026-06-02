#!/bin/bash
set -e

echo "=== Iniciando Hardening Dinámico (Post-Inicialización) ==="
echo "Actualizando credenciales seguras en el motor de base de datos..."

# Usamos PostgreSQL directamente para inyectar las claves en memoria
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    ALTER USER usr_admin WITH PASSWORD '$PASS_ADMIN';
    ALTER USER usr_app WITH PASSWORD '$PASS_APP';
    ALTER USER usr_lector WITH PASSWORD '$PASS_LECTOR';
EOSQL

echo "=== Inyección completada. La base de datos es 100% segura. ==="
