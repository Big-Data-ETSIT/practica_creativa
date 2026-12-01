#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_command mongoimport
[[ -f "${PROJECT_HOME}/data/origin_dest_distances.jsonl" ]] || \
  die "Falta data/origin_dest_distances.jsonl. Ejecuta resources/download_data.sh."

printf '%s\n' 'Comprobando MongoDB...'
python3 - <<'PY'
import socket

with socket.create_connection(("127.0.0.1", 27017), timeout=2):
    pass
PY

printf '%s\n' 'Importando distancias entre aeropuertos...'
mongoimport \
  --uri mongodb://127.0.0.1:27017/agile_data_science \
  --collection origin_dest_distances \
  --file "${PROJECT_HOME}/data/origin_dest_distances.jsonl" \
  --drop

if command -v mongosh >/dev/null 2>&1; then
  mongosh agile_data_science --quiet --eval \
    'db.origin_dest_distances.createIndex({Origin: 1, Dest: 1})'
elif command -v mongo >/dev/null 2>&1; then
  mongo agile_data_science --quiet --eval \
    'db.origin_dest_distances.createIndex({Origin: 1, Dest: 1})'
else
  die "Se necesita mongosh o mongo para crear el índice de distancias."
fi

printf '%s\n' 'Distancias importadas correctamente.'
