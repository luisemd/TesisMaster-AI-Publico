# MongoDB — tesismaster_ai

Respaldo generado con `mongodump` (herramientas 100.20.1, servidor 9.0.8), guardado en `4. Backups/MongoDB/`.

Colecciones (documentos): usuarios 571, tesis 500, avances 860, revisiones 800, reuniones 600, referencias 1 500. `pruebas_crud` está vacía.
Cada colección tiene validador `$jsonSchema` e índices (`avances` tiene un índice único `tesisId + etapaId + numeroVersion`).

## Restaurar (desde la raíz del repositorio)
    mongorestore --uri="mongodb://localhost:27017" "4. Backups/MongoDB"

## Scripts (ejecutar en este orden)
| Archivo | Contenido |
|---|---|
| `Scripts/01_Restaurar_y_Validar.js` | Conteos, índices, integridad referencial y validador |
| `Scripts/02_Consultas.js` | 8 consultas (find, `$lookup`, `$group`, `explain`, CRUD) con el resultado esperado de cada una |
| `Scripts/03_Usuarios_Roles.js` | Roles `tm_consulta`, `tm_operador`, `tm_admin` y sus usuarios, con pruebas de permisos |
| `Scripts/04_Respaldo_y_Restauracion.sh` | `mongodump` / `mongorestore` y comparación de conteos |
| `Replicacion/Scripts/compose.replicaset.yaml` + `01_replicaset.js` | Replica set de 3 nodos, replicación asincrónica, `w:1` vs `majority`, conmutación por falla |
| `Replicacion/Scripts/compose.sharding.yaml` + `02_sharding.sh` | Fragmentación de `avances` por `tesisId` en 2 shards |

Estado: scripts escritos y revisados, **pendientes de ejecutar** en un MongoDB real. Hay que correrlos y guardar las capturas como evidencia.
