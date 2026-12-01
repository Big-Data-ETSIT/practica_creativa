#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_command mongod

mongo_data="${PROJECT_HOME}/.runtime/mongo"
mkdir -p "${mongo_data}"

printf '%s\n' "MongoDB: mongodb://127.0.0.1:27017"
printf '%s\n' "Datos: ${mongo_data}"
exec mongod --port 27017 --dbpath "${mongo_data}" --bind_ip 127.0.0.1
