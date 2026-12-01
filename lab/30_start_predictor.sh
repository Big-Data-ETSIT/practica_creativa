#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_command spark-submit

jar_path="$(find "${PROJECT_HOME}/flight_prediction/target/scala-2.13" -maxdepth 1 -name 'flight_prediction_2.13-*.jar' -print -quit 2>/dev/null || true)"
[[ -n "${jar_path}" ]] || die "No existe el JAR. Ejecuta primero lab/01_prepare_once.sh."
[[ -d "${PROJECT_HOME}/models" ]] || die "No existe models/. Entrena o copia el modelo antes de continuar."

cd "${PROJECT_HOME}" || die "No se puede entrar en ${PROJECT_HOME}."
printf '%s\n' "Modelo: ${PROJECT_HOME}/models"
exec spark-submit \
  --class es.upm.dit.ging.predictor.MakePrediction \
  --master 'local[*]' \
  --packages org.mongodb.spark:mongo-spark-connector_2.13:10.4.1,org.apache.spark:spark-sql-kafka-0-10_2.13:4.1.1 \
  "${jar_path}"
