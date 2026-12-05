# Generación del nuevo respaldo Oracle XE 21c

El ZIP original conserva el DMP de otra instalación. Este complemento NO contiene un DMP nuevo: debe crearse desde el Oracle real de la laptop. No se debe renombrar el DMP antiguo como si fuera nuevo.

1. Abrir SQLPlus como SYSDBA: `sqlplus / as sysdba`, ejecutar `@"RUTA\01_Permisos_SYS.sql"` y salir.
2. Abrir SQLPlus con `sqlplus -L TESISMASTER_AI@localhost:1521/XEPDB1`, introducir la contraseña de forma interactiva. Ejecutar `@"RUTA\02_Exportar_DBMS_DATAPUMP.sql"`. Se usa la API desde la sesión autenticada, evitando los problemas previos del prompt de expdp. Requiere CREATE TABLE/cuota para la tabla maestra de Data Pump. No exporta otros esquemas.
3. Revisar estado COMPLETED y el log real (incluidos errores por objeto, si los hay). Copiar DMP y LOG desde la ruta indicada por SQLPlus con `03_Copiar_respaldo.ps1`, pasando `-DirectorioOracle`, `-NombreBase` (sin extensión) y `-RaizProyecto`. Ejecutar con permisos de lectura de esa carpeta, sin cambiar ACL innecesariamente. El respaldo previo se conserva.
4. La restauración en un esquema de prueba y los conteos se comprobarán en la etapa de validaciones. No importar encima del esquema actual.

No se han generado archivos DMP ni logs simulados. No se ha ejecutado este script en Oracle. Revisar los respaldos antes de publicar: contienen datos y hashes de usuarios.
