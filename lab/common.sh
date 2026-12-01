#!/usr/bin/env bash

set -euo pipefail

LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_HOME="$(cd "${LAB_DIR}/.." && pwd)"
export PROJECT_HOME

die() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "No se encuentra '$1' en PATH."
}

find_kafka_home() {
  if [[ -n "${KAFKA_HOME:-}" && -x "${KAFKA_HOME}/bin/kafka-server-start.sh" ]]; then
    printf '%s\n' "${KAFKA_HOME}"
    return
  fi

  local kafka_start
  kafka_start="$(command -v kafka-server-start.sh 2>/dev/null || true)"
  if [[ -n "${kafka_start}" ]]; then
    cd "$(dirname "${kafka_start}")/.." && pwd
    return
  fi

  local candidate
  for candidate in /opt/kafka /usr/local/kafka "${HOME}/kafka"; do
    if [[ -x "${candidate}/bin/kafka-server-start.sh" ]]; then
      printf '%s\n' "${candidate}"
      return
    fi
  done

  die "No se encuentra Kafka. Define KAFKA_HOME con su directorio de instalación."
}

find_kafka_config() {
  local kafka_home="$1"
  local candidate
  for candidate in \
    "${kafka_home}/config/server.properties" \
    "${kafka_home}/config/kraft/server.properties"; do
    if [[ -f "${candidate}" ]]; then
      printf '%s\n' "${candidate}"
      return
    fi
  done

  die "No se encuentra server.properties dentro de ${kafka_home}."
}
