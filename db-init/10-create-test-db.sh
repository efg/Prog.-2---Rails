#!/bin/bash
# Runs once, on first database initialization (empty data volume).
# Creates the Rails TEST database and grants the app user access to it,
# so `bin/rails db:prepare` (which prepares every database in
# config/database.yml) works for development AND test.
set -euo pipefail

mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" <<SQL
CREATE DATABASE IF NOT EXISTS ${DB_NAME}_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
GRANT ALL PRIVILEGES ON ${DB_NAME}_test.* TO '${DB_USERNAME}'@'%';
FLUSH PRIVILEGES;
SQL
echo "[db-init] created ${DB_NAME}_test and granted access to ${DB_USERNAME}"
