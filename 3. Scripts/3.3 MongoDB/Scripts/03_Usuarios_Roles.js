// MongoDB · Gestión de usuarios y roles. Equivale a tm_admin / tm_operador / tm_consulta de PostgreSQL y Oracle.
// Requisitos: mongod iniciado con autorización (--auth) y un usuario administrador creado.
// Ejecutar:  mongosh -u <admin> --authenticationDatabase admin --file 03_Usuarios_Roles.js
// Las contraseñas se piden por teclado; no se guardan en el archivo.
const admin = db.getSiblingDB("admin");
const BD = "tesismaster_ai";
const todas = { db: BD, collection: "" };

admin.createRole({ role: "tm_consulta", roles: [{ role: "read", db: BD }], privileges: [] });
admin.createRole({ role: "tm_operador", roles: [], privileges: [
  { resource: todas, actions: ["find", "insert", "update", "remove"] }] });
admin.createRole({ role: "tm_admin", roles: [{ role: "readWrite", db: BD }, { role: "dbAdmin", db: BD }], privileges: [] });

admin.createUser({ user: "tm_consulta_user", pwd: passwordPrompt(), roles: ["tm_consulta"] });
admin.createUser({ user: "tm_operador_user", pwd: passwordPrompt(), roles: ["tm_operador"] });
admin.createUser({ user: "tm_admin_user",    pwd: passwordPrompt(), roles: ["tm_admin"] });

print("\nRoles creados:");
printjson(admin.getRoles().map(r => r.role).filter(r => r.startsWith("tm_")));
print("Usuarios creados:");
printjson(admin.getUsers().users.map(u => u.user).filter(u => u.startsWith("tm_")));

// Prueba de permisos (capturas para el informe). Conéctate como cada usuario:
//   mongosh -u tm_consulta_user --authenticationDatabase admin tesismaster_ai
//     db.tesis.countDocuments()                        -> 500 (permitido)
//     db.tesis.insertOne({titulo:"x"})                 -> MongoServerError: not authorized (denegado)
//   mongosh -u tm_operador_user --authenticationDatabase admin tesismaster_ai
//     db.pruebas_crud.insertOne({_id:"t"})             -> permitido
//     db.dropDatabase()                                -> not authorized (denegado)
//   mongosh -u tm_admin_user --authenticationDatabase admin tesismaster_ai
//     db.tesis.getIndexes()                            -> permitido
