# Despliegue rápido en el laboratorio

La evaluación intermedia solo requiere que funcione una predicción completa. No
es necesario utilizar Airflow ni dockerizar la aplicación.

## 1. Comprobar el ordenador

Desde la raíz del proyecto:

```bash
./lab/00_check_environment.sh
```

El ordenador debe disponer de Java 17, Python, Spark 4.1.1, Scala/SBT, Kafka y
MongoDB. Si Kafka no se detecta automáticamente:

```bash
export KAFKA_HOME=/ruta/a/kafka
```

## 2. Preparación única

Primero, abrir una terminal y arrancar MongoDB:

```bash
./lab/10_start_mongo.sh
```

En otra terminal, descargar los datos, instalar las dependencias, importar las
distancias, entrenar el modelo y compilar el predictor:

```bash
./lab/01_prepare_once.sh
```

El entrenamiento se realiza una sola vez. Después hay que conservar, al menos:

- `models/`
- `data/origin_dest_distances.jsonl`
- `flight_prediction/target/scala-2.13/flight_prediction_2.13-*.jar`

Conviene copiar el proyecto preparado a una memoria USB o almacenamiento
personal. No se debe depender de entrenar el modelo durante la evaluación.

## 3. Arranque para la evaluación

Abrir cuatro terminales desde la raíz del proyecto y ejecutar, por orden:

Terminal 1 — MongoDB:

```bash
./lab/10_start_mongo.sh
```

Terminal 2 — Kafka:

```bash
export KAFKA_HOME=/ruta/a/kafka  # solo si no está configurado
./lab/20_start_kafka.sh
```

Terminal 3 — predictor Spark:

```bash
./lab/30_start_predictor.sh
```

Terminal 4 — servidor web Flask:

```bash
./lab/40_start_web.sh
```

Abrir en el navegador:

```text
http://localhost:5001/flights/delays/predict_kafka
```

Valores de prueba:

- `DepDelay`: `5`
- `Carrier`: `AA`
- `FlightDate`: `2016-12-25`
- `Origin`: `ATL`
- `Dest`: `SFO`

El navegador enviará la petición a Flask, Flask la publicará en Kafka, Spark
calculará la predicción y la guardará en MongoDB. La página hará polling hasta
mostrar el resultado.

## 4. Si se cambia de ordenador

La ruta del proyecto se obtiene automáticamente mediante `PROJECT_HOME`; no es
necesario editar `MakePrediction.scala`. Los scripts funcionan aunque el
proyecto se copie a otro directorio.

Si se copia solamente `models/` pero se crea una base de MongoDB nueva, hay que
volver a importar las distancias, sin reentrenar el modelo:

```bash
./lab/02_import_distances.sh
```
