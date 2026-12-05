# Cambios de esta revisión (2 dic 2026)

| Gestor | Cambio |
|---|---|
| PostgreSQL | `datos/usuarios.csv`: nombres, correos y hash ahora son los mismos que en MongoDB, Cassandra y Oracle (antes "Usuario 001"). Carga completa probada con `instalar.psql`, roles y fragmentación (5 × 100). Se generó el respaldo `4. Backups/PostgreSQL/tesismaster.demo.dump` y se restauró con los mismos conteos. |
| Cassandra | `02_Datos.cql`: eliminados los 4 360 `null` literales (se omiten esas columnas). Verificado contra MongoDB: mismos IDs, datos y proyecciones. |
| Oracle | Nuevos `0. Crear_Usuario_y_Roles.sql`, `2b. Universidades_Insert.sql` y `ORDEN_DE_EJECUCION.md` (faltaban universidades, usuario y roles para reconstruir sin el .DMP). Sin ejecutar en Oracle: no hay motor en este entorno. |
| MongoDB | Sin cambios; ya coincidía con PostgreSQL en IDs y contenido. Siguen pendientes sus consultas, usuarios, replicación y sharding. |
| Hadoop | Nueva carpeta `3.5 Hadoop` (CSV con LF, carga a HDFS, tablas Hive, 7 consultas, resultados esperados). Hive no se ejecutó aquí; las consultas se verificaron en PostgreSQL con el mismo texto SQL. |

## Segunda revisión (guiada por la rúbrica)
- MongoDB: nuevos `Scripts/01..04` (validación, 8 consultas, usuarios y roles, respaldo) y `Replicacion/Scripts/` (replica set de 3 nodos y sharding de `avances`). Escritos y revisados, **sin ejecutar** (no hay MongoDB en el entorno de preparación).
- Diagramas: `DiagramaLogico.png` (7 tablas) y `2. Anexos/Arquitectura_de_datos.png`.
- Se eliminaron los README/LEEME que solo decían "pendiente" (MongoDB) o duplicaban a otro (Oracle).
- Siguen pendientes y dependen del grupo: informe (.docx), Project Charter/Canvas, diccionario de datos, cronograma, y ejecutar/capturar el laboratorio de Cassandra (2 nodos) y los scripts de MongoDB.

- Oracle: servicio por defecto cambiado de FREEPDB1 a XEPDB1 (importador Python y comentarios); advertencia de no ejecutar la reconstrucción sobre el esquema con datos.

## Tercera revisión (2 dic 2026)
- Cassandra: generados los 9 CSV de respaldo en `4. Backups/Cassandra/` (6 402 filas). Salen de `02_Datos.cql`; no vienen de un clúster en vivo.
- Verificado con scripts: los 6 CSV de PostgreSQL y de Hadoop son idénticos; sus IDs coinciden con los `.bson` de MongoDB y con los CSV de Cassandra; todas las claves foráneas resuelven, un tesista por tesis, correos únicos, 100 tesis por universidad.
- Corregido `Replicacion/Scripts/02_sharding.sh`: `ObjectId.str` no existe en mongosh; ahora usa `toHexString()`.
- Sintaxis revisada (`node --check`, `bash -n`, YAML) en scripts de MongoDB, Cassandra y Hadoop: sin errores.
- Sigue sin ejecutarse en motor real (no hay motores en el entorno de preparación): scripts de MongoDB, replica set y sharding, laboratorio Cassandra de 2 nodos, Hive y la reconstrucción Oracle por scripts.

