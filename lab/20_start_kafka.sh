#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

kafka_home="$(find_kafka_home)"
kafka_config="$(find_kafka_config "${kafka_home}")"
storage_command="${kafka_home}/bin/kafka-storage.sh"
topics_command="${kafka_home}/bin/kafka-topics.sh"
server_command="${kafka_home}/bin/kafka-server-start.sh"

if ! "${storage_command}" info -c "${kafka_config}" >/dev/null 2>&1; then
  printf '%s\n' 'Inicializando almacenamiento KRaft...'
  cluster_id="$("${storage_command}" random-uuid)"
  "${storage_command}" format -t "${cluster_id}" -c "${kafka_config}"
fi

(
  for _ in {1..30}; do
    if "${topics_command}" --bootstrap-server localhost:9092 --list >/dev/null 2>&1; then
      "${topics_command}" \
        --bootstrap-server localhost:9092 \
        --create \
        --if-not-exists \
        --partitions 1 \
        --replication-factor 1 \
        --topic flight-delay-ml-request
      printf '%s\n' 'Topic flight-delay-ml-request preparado.'
      exit 0
    fi
    sleep 1
  done
  printf '%s\n' 'AVISO: Kafka arrancó, pero no se pudo comprobar el topic.' >&2
) &

printf '%s\n' "Kafka: ${kafka_home}"
exec "${server_command}" "${kafka_config}"
