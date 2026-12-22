#!/bin/bash

set -euo pipefail

psql \
  --username "$POSTGRES_USER" \
  --dbname "$POSTGRES_DB" \
  --set=ON_ERROR_STOP=1 \
  --set=monitor_user="$DATA_SOURCE_USER" \
  --set=monitor_password="$DATA_SOURCE_PASS" <<'SQL'

SELECT format('CREATE ROLE %I LOGIN', :'monitor_user')
WHERE NOT EXISTS (
    SELECT 1 FROM pg_roles WHERE rolname = :'monitor_user'
)
\gexec

ALTER ROLE :"monitor_user"
    WITH LOGIN
    PASSWORD :'monitor_password'
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOREPLICATION;

GRANT pg_monitor TO :"monitor_user";

SQL

echo "PostgreSQL monitoring user initialized successfully."