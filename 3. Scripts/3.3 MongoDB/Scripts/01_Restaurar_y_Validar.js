// MongoDB · TesisMaster AI. Restaurar primero (desde la raíz del proyecto):
//   mongorestore --uri="mongodb://localhost:27017" "4. Backups/MongoDB"
// Validar:  mongosh --quiet --file "01_Restaurar_y_Validar.js"
const tm = db.getSiblingDB("tesismaster_ai");
const esperado = { usuarios: 571, tesis: 500, avances: 860, revisiones: 800, reuniones: 600, referencias: 1500 };
print("== Conteos (esperado en paréntesis) ==");
for (const [c, n] of Object.entries(esperado)) {
  const real = tm.getCollection(c).countDocuments();
  print(c.padEnd(12), String(real).padStart(5), "(" + n + ")", real === n ? "OK" : "REVISAR");
}
print("\n== Índices ==");
for (const c of Object.keys(esperado)) print(c.padEnd(12), tm.getCollection(c).getIndexes().map(i => i.name).join(", "));
print("\n== Integridad referencial (esperado 0 huérfanos en cada línea) ==");
const huerfanos = (col, campo, destino) => tm.getCollection(col).aggregate([
  { $lookup: { from: destino, localField: campo, foreignField: "_id", as: "x" } },
  { $match: { x: { $size: 0 } } }, { $count: "n" }]).toArray()[0]?.n ?? 0;
print("tesis.tesistaId   -> usuarios :", huerfanos("tesis", "tesistaId", "usuarios"));
print("tesis.asesorId    -> usuarios :", huerfanos("tesis", "asesorId", "usuarios"));
print("avances.tesisId   -> tesis    :", huerfanos("avances", "tesisId", "tesis"));
print("revisiones.avanceId -> avances:", huerfanos("revisiones", "avanceId", "avances"));
print("reuniones.tesisId -> tesis    :", huerfanos("reuniones", "tesisId", "tesis"));
print("referencias.tesisId -> tesis  :", huerfanos("referencias", "tesisId", "tesis"));
print("\n== Validador $jsonSchema de tesis ==");
printjson(tm.getCollectionInfos({ name: "tesis" })[0].options.validator.$jsonSchema.required);
