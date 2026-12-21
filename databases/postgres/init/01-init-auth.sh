#!/bin/bash

set -euo pipefail

psql \
  --username "$POSTGRES_USER" \
  --dbname "$POSTGRES_DB" \
  --set=ON_ERROR_STOP=1 \
  --set=db_name="$DIAD_AUTH_DB_NAME" \
  --set=db_user="$DIAD_AUTH_DB_USER" \
  --set=db_password="$DIAD_AUTH_DB_PASSWORD" <<'SQL'

CREATE ROLE :"db_user"
    WITH LOGIN
    PASSWORD :'db_password'
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOREPLICATION;

CREATE DATABASE :"db_name"
    OWNER :"db_user";

REVOKE ALL ON DATABASE :"db_name" FROM PUBLIC;

GRANT CONNECT ON DATABASE :"db_name" TO :"db_user";

SQL

echo "Auth Service database initialized successfully."