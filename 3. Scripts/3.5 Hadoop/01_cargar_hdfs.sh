#!/usr/bin/env bash
# Sube los 7 CSV a HDFS, un directorio por tabla (Hive lee directorios, no archivos sueltos).
# Uso:  bash 01_cargar_hdfs.sh            (ejecutar desde esta carpeta, con el cliente hdfs en el PATH)
set -euo pipefail
BASE=/tesismaster/raw
TABLAS="universidades usuarios tesis avances revisiones reuniones referencias"
for t in $TABLAS; do
  hdfs dfs -mkdir -p "$BASE/$t"
  hdfs dfs -put -f "datos_hdfs/$t.csv" "$BASE/$t/$t.csv"
done
echo "== Contenido en HDFS =="
hdfs dfs -ls -R "$BASE"
hdfs dfs -du -h "$BASE"
echo "== Filas por archivo (esperado: 6 / 572 / 501 / 861 / 801 / 601 / 1501 incluyendo la cabecera) =="
for t in $TABLAS; do printf '%-14s' "$t"; hdfs dfs -cat "$BASE/$t/$t.csv" | wc -l; done
