#!/usr/bin/env bash
# Fragmentación (sharding) de la colección avances por tesisId. Ejecutar desde la raíz del proyecto, con compose.sharding.yaml arriba.
set -euo pipefail
ejec() { docker exec "$1" mongosh --quiet --port "$2" --eval "$3"; }

ejec tm_cfg1    27019 'rs.initiate({_id:"cfgRS",configsvr:true,members:[{_id:0,host:"cfg1:27019"}]})'
ejec tm_shardA1 27018 'rs.initiate({_id:"shardARS",members:[{_id:0,host:"shardA1:27018"}]})'
ejec tm_shardB1 27018 'rs.initiate({_id:"shardBRS",members:[{_id:0,host:"shardB1:27018"}]})'
sleep 10
ejec tm_mongos 27017 'sh.addShard("shardARS/shardA1:27018"); sh.addShard("shardBRS/shardB1:27018")'

docker cp "4. Backups/MongoDB" tm_mongos:/tmp/respaldo
docker exec tm_mongos mongorestore --uri="mongodb://localhost:27017" /tmp/respaldo

# Clave de fragmentación: tesisId (rango). Es prefijo del índice único tesis_etapa_version_unico, por lo que es compatible.
# Todas las versiones y etapas de una misma tesis quedan en el mismo shard (consulta de historial sin broadcast).
ejec tm_mongos 27017 '
sh.enableSharding("tesismaster_ai");
sh.shardCollection("tesismaster_ai.avances", { tesisId: 1 });
// Con 860 documentos MongoDB no divide solo (los chunks son de 128 MB): se parte en la mediana y se mueve una mitad.
const ids = db.getSiblingDB("tesismaster_ai").avances.distinct("tesisId").map(o => o.toHexString()).sort();
const mid = ObjectId(ids[Math.floor(ids.length / 2)]);
sh.splitAt("tesismaster_ai.avances", { tesisId: mid });
sh.moveChunk("tesismaster_ai.avances", { tesisId: mid }, "shardBRS");
sleep(3000);
db.getSiblingDB("tesismaster_ai").avances.getShardDistribution();
'
# Resultado esperado: dos shards con ~50 % de los 860 documentos cada uno. Evidencia: captura de getShardDistribution() y de sh.status().
# Consulta dirigida (un solo shard): db.avances.find({tesisId: ObjectId("6af906a168138addd34a931e")}).explain().queryPlanner.winningPlan.stage  → SINGLE_SHARD
