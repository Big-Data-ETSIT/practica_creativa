#!/usr/bin/env bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

require_command python3
require_command curl
require_command spark-submit
require_command sbt

cd "${PROJECT_HOME}" || die "No se puede entrar en ${PROJECT_HOME}."

if [[ ! -f data/simple_flight_delay_features.jsonl.bz2 || ! -f data/origin_dest_distances.jsonl ]]; then
  printf '%s\n' 'Descargando datos...'
  ./resources/download_data.sh
else
  printf '%s\n' 'Los datos ya están descargados.'
fi

if [[ ! -d env ]]; then
  printf '%s\n' 'Creando entorno virtual Python...'
  python3 -m venv env
fi

source env/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt

"${LAB_DIR}/02_import_distances.sh"

printf '%s\n' 'Entrenando el modelo Spark...'
python resources/train_spark_mllib_model.py .

printf '%s\n' 'Compilando el predictor Scala...'
(cd flight_prediction && sbt package)

printf '%s\n' 'Preparación terminada. Conserva las carpetas models/ y data/.'
