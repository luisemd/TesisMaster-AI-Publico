#!/usr/bin/env bash
# MongoDB · Respaldo y restauración lógica. Ejecutar en la terminal (no en mongosh).
# Ajusta la URI si usas autenticación: mongodb://usuario:clave@localhost:27017/?authSource=admin
URI="mongodb://localhost:27017"

# 1) Respaldo (formato BSON comprimido) de la base completa:
mongodump --uri="$URI" --db=tesismaster_ai --gzip --out="./respaldo_mongo_$(date +%Y%m%d)"

# 2) Restauración de prueba en otra base (remapea el nombre):
mongorestore --uri="$URI" --gzip --drop \
  --nsFrom='tesismaster_ai.*' --nsTo='tesismaster_ai_restore.*' "./respaldo_mongo_$(date +%Y%m%d)"

# 3) Comparar conteos origen vs restaurada (deben ser iguales):
mongosh --quiet "$URI" --eval '
  for (const c of ["usuarios","tesis","avances","revisiones","reuniones","referencias"])
    print(c, db.getSiblingDB("tesismaster_ai")[c].countDocuments(), db.getSiblingDB("tesismaster_ai_restore")[c].countDocuments())'
