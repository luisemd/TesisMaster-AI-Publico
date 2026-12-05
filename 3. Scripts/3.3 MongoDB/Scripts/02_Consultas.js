// MongoDB · Consultas NoSQL de TesisMaster AI. Ejecutar:  mongosh --quiet --file 02_Consultas.js
// Cada consulta indica el resultado esperado con los datos del respaldo.
const tm = db.getSiblingDB("tesismaster_ai");

print("\n--- C1. Tesis de un asesor (usa el índice asesorId_1). Esperado: 8 ---");
const asesor = ObjectId("6af9264928c39fbccc2f2d94");
printjson(tm.tesis.find({ asesorId: asesor }, { titulo: 1, estado: 1 }).toArray().length);
const plan = tm.tesis.find({ asesorId: asesor }).explain("executionStats").executionStats;
print("explain -> docsExaminados:", plan.totalDocsExamined, " devueltos:", plan.nReturned, " (IXSCAN con asesorId_1)");

print("\n--- C2. Tesis por universidad ($lookup + $group). Esperado: 5 universidades × 100 ---");
tm.tesis.aggregate([
  { $lookup: { from: "usuarios", localField: "tesistaId", foreignField: "_id", as: "tesista" } },
  { $unwind: "$tesista" },
  { $group: { _id: "$tesista.universidad", tesis: { $sum: 1 } } },
  { $sort: { _id: 1 } }
]).forEach(printjson);

print("\n--- C3. Avances por estado. Esperado: aprobado 440, observado 360, pendiente 60 ---");
tm.avances.aggregate([{ $group: { _id: "$estado", avances: { $sum: 1 } } }, { $sort: { avances: -1 } }]).forEach(printjson);

print("\n--- C4. Top 10 asesores por revisiones y tasa de aprobación. Esperado: 1.º con 14 revisiones, 6 aprobadas, 42.86 % ---");
tm.revisiones.aggregate([
  { $group: { _id: "$asesorId", revisiones: { $sum: 1 },
              aprobadas: { $sum: { $cond: [{ $eq: ["$decision", "aprobado"] }, 1, 0] } } } },
  { $addFields: { tasaAprobacion: { $round: [{ $multiply: [100, { $divide: ["$aprobadas", "$revisiones"] }] }, 2] } } },
  { $sort: { revisiones: -1, tasaAprobacion: -1, _id: 1 } },
  { $limit: 10 },
  { $lookup: { from: "usuarios", localField: "_id", foreignField: "_id", as: "asesor" } },
  { $unwind: "$asesor" },
  { $project: { _id: 1, asesor: { $concat: ["$asesor.nombres", " ", "$asesor.apellidos"] }, revisiones: 1, aprobadas: 1, tasaAprobacion: 1 } }
]).forEach(printjson);

print("\n--- C5. Referencias por año (índice tesisId_1_anio_1). Esperado: 2022→499, 2023→500, 2024→501 ---");
tm.referencias.aggregate([{ $group: { _id: "$anio", referencias: { $sum: 1 } } }, { $sort: { _id: 1 } }]).forEach(printjson);

print("\n--- C6. Historial de una tesis: avances con sus revisiones. Esperado: 3 avances (v1 y v2 con 1 revisión 'requiere_cambios', v3 sin revisión) ---");
tm.avances.aggregate([
  { $match: { tesisId: ObjectId("6af906a168138addd34a931e") } },
  { $sort: { numeroVersion: 1 } },
  { $lookup: { from: "revisiones", localField: "_id", foreignField: "avanceId", as: "revisiones" } },
  { $project: { numeroVersion: 1, estado: 1, decisiones: "$revisiones.decision" } }
]).forEach(printjson);

print("\n--- C7. Reuniones por modalidad. Esperado: virtual 380, presencial 220 ---");
tm.reuniones.aggregate([{ $group: { _id: "$modalidad", reuniones: { $sum: 1 } } }, { $sort: { reuniones: -1 } }]).forEach(printjson);

print("\n--- C8. CRUD sobre pruebas_crud (colección de práctica, queda vacía al final) ---");
const pc = tm.pruebas_crud;
pc.insertOne({ _id: "demo-1", nota: "creada", fecha: new Date() });
pc.updateOne({ _id: "demo-1" }, { $set: { nota: "actualizada" } });
printjson(pc.findOne({ _id: "demo-1" }));
pc.deleteOne({ _id: "demo-1" });
print("documentos al final:", pc.countDocuments(), "(esperado 0)");
