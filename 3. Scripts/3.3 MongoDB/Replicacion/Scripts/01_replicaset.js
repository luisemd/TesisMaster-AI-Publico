// Replicación MongoDB (asincrónica por defecto: el primario confirma y los secundarios copian después).
// 1) docker compose -f compose.replicaset.yaml up -d
// 2) docker exec -it tm_mongo1 mongosh --file /scripts/01_replicaset.js
rs.initiate({ _id: "rsTesis", members: [
  { _id: 0, host: "mongo1:27017", priority: 2 },
  { _id: 1, host: "mongo2:27017", priority: 1 },
  { _id: 2, host: "mongo3:27017", priority: 1 } ] });
sleep(8000);
printjson(rs.status().members.map(m => ({ nodo: m.name, estado: m.stateStr })));   // 1 PRIMARY + 2 SECONDARY
// 3) Restaurar los datos en el primario (desde la raíz del proyecto, en la terminal del host):
//    docker cp "4. Backups/MongoDB" tm_mongo1:/tmp/respaldo
//    docker exec tm_mongo1 mongorestore --uri="mongodb://localhost:27017" /tmp/respaldo
// 4) Verificar que los secundarios recibieron los datos (esperado 500 en cada nodo):
//    docker exec tm_mongo2 mongosh --quiet --eval 'db.getMongo().setReadPref("secondary"); print(db.getSiblingDB("tesismaster_ai").tesis.countDocuments())'
//    docker exec tm_mongo3 mongosh --quiet --eval 'db.getMongo().setReadPref("secondary"); print(db.getSiblingDB("tesismaster_ai").tesis.countDocuments())'
// 5) Asincronía y durabilidad (conectado al primario con mongosh):
//    db.getSiblingDB("tesismaster_ai").pruebas_crud.insertOne({_id:"w1"}, {writeConcern:{w:1}})           // confirma el primario solamente (asincrónico)
//    db.getSiblingDB("tesismaster_ai").pruebas_crud.insertOne({_id:"wm"}, {writeConcern:{w:"majority"}})  // espera a la mayoría
//    rs.printSecondaryReplicationInfo()                                                                    // retraso de cada secundario
// 6) Conmutación por falla: docker stop tm_mongo1 → esperar ~10 s → en mongo2: rs.status() muestra un nuevo PRIMARY → docker start tm_mongo1.
