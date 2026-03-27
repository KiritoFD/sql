#!/usr/bin/env bash
set -euo pipefail

SOCKET="/run/mysqld/mysqld.sock"
LOG_FILE="lab3_run.log"

mysqladmin --socket="$SOCKET" -uroot ping >/dev/null

echo "[INFO] Running lab3_library.sql with --force ..."
mysql -uroot --socket="$SOCKET" --force < lab3_library.sql > "$LOG_FILE" 2>&1

echo "[INFO] Done. Output saved to $LOG_FILE"
echo "[INFO] Expected constraint/trigger errors captured below:"
rg "ERROR 1062|ERROR 3819|ERROR 1452|ERROR 1644" "$LOG_FILE" || true
