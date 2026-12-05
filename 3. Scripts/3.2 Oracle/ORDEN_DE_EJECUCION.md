# Oracle: reconstrucción desde cero (orden)

Opción rápida y fiable: restaurar el Data Pump `4. Backups/Oracle/TESISMASTER_ORACLE_BACKUP_01.DMP` (ver `7. Backups_Restore.md`).

**Antes de empezar:** confirma el servicio con `SELECT name FROM v$pdbs;` (en esta instalación: `XEPDB1`). Todos los scripts usan XEPDB1; el importador Python lo recibe con `--service`. Los scripts de reconstrucción crean objetos desde cero: no los ejecutes sobre el esquema `TESISMASTER_AI` que ya tiene datos. Úsalos en una instalación o esquema de prueba (por ejemplo, tras restaurar con `REMAP_SCHEMA` a otro nombre).

Opción con scripts (ejecutar en este orden):

| Paso | Archivo | Conexión |
|---|---|---|
| 1 | `0. Crear_Usuario_y_Roles.sql` | SYSTEM |
| 2 | `2. Tablas.sql` (ejecutar como script, no como sentencia) | TESISMASTER_AI |
| 3 | `2b. Universidades_Insert.sql` | TESISMASTER_AI |
| 4 | `3. Importar_CSV_Oracle.py --csv-dir "<carpeta 3.1 Postgresql/datos>"` (usa los mismos 6 CSV) | TESISMASTER_AI |
| 5 | `3. Indices.sql` (antes de las restricciones: los UNIQUE usan estos índices) | TESISMASTER_AI |
| 6 | `9. Restricciones_y_FK.sql`, luego `4. Procedure_Functions.sql` y `8. Vistas_Fragmentacion.sql` | TESISMASTER_AI |
| 7 | `10. Grants_Exportados.sql` | TESISMASTER_AI |
| 8 | `4. Validaciones.sql`, `verificaciones/` | SYSTEM / TESISMASTER_AI |

Los 6 CSV son los de `3.1 Postgresql/datos/`; ya no se duplican aquí. Tras el paso 4 deben salir 4 831 filas más 5 universidades (4 836).
