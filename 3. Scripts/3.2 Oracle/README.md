# TesisMaster AI — Oracle (entrega académica)

## Estado verificado
- Oracle SQL Developer: 7 tablas, 4,836 filas (5 universidades, 571 usuarios, 500 tesis, 860 avances, 800 revisiones, 600 reuniones y 1,500 referencias).
- Exportación Data Pump del esquema `TESISMASTER_AI` completada con éxito (evidencia gráfica).
- Recuperación en `TM_RESTORE_TEST`: las 7 tablas y sus recuentos coinciden con el origen (evidencia gráfica).

Para reconstruir desde cero sigue `ORDEN_DE_EJECUCION.md`; la ruta más fiable es restaurar el `.DMP`.

## Código original incorporado
`00. Estructura_Original_Oracle.sql` es el DDL **real** proporcionado por el usuario, exportado desde SQL Developer el 01/12/2026. Contiene 7 tablas, 5 vistas, 9 índices, 1 función, 1 procedimiento, restricciones, claves foráneas y GRANTs de objetos.

También hay extractos temáticos del mismo archivo:
- `2. Tablas.sql` — definiciones de tablas.
- `3. Indices.sql` — índices.
- `4. Procedure_Functions.sql` — función y procedimiento.
- `8. Vistas_Fragmentacion.sql` — vistas por universidad.
- `9. Restricciones_y_FK.sql` — restricciones y claves foráneas.
- `10. Grants_Exportados.sql` — permisos sobre objetos, **requieren los roles creados previamente**.

No ejecutar el archivo completo y los extractos temáticos en la misma base sin planificarlo: se duplicarían objetos. No ejecutar `CREATE TABLE` sobre el esquema de producción actual.

## Advertencias para una instalación nueva
El DDL extraído **no incluye la creación de cuentas ni de los roles** (`TM_ADMIN`, `TM_OPERADOR`, `TM_CONSULTA`) ni sus asignaciones a usuarios. Los GRANT del DDL requieren esos roles previamente creados. Las versiones SQL numeradas que no están señaladas como extractos de origen pueden ser scripts de consulta, verificación o guía, y no necesariamente comandos históricos de creación.

El DDL contiene objetos que dependen de otros. Para usar los extractos temáticos, preparar primero el usuario y roles en un entorno de prueba, después tablas, índices/restricciones, vistas, rutinas y permisos; validar compatibilidad con la versión de Oracle. El script Python adjunto importa los 6 CSV de `3.1 Postgresql/datos/` (mismos datos que MongoDB; ver `ORDEN_DE_EJECUCION.md`); puede requerir ajustes de entorno y credenciales. El `.dmp` es una alternativa más fiable para restauración del esquema completo.

## Respaldo Data Pump incluido
El respaldo real (`TESISMASTER_ORACLE_BACKUP_01.DMP`) y los logs de exportación e importación están en `4. Backups/Oracle/`. Revisar `LEEME_BACKUP.md`: la importación terminó con 1 error (`ORA-31684`, el usuario `TM_RESTORE_TEST` ya existía); los datos se importaron completos.

## GitHub y privacidad
No publicar contraseñas, datos personales, correos, hashes ni respaldos con datos sensibles en un repositorio público sin autorización. Considerar mantener los CSV y el archivo `.dmp` fuera de GitHub o usar un repositorio privado. Las evidencias están en `Evidencias/`.
