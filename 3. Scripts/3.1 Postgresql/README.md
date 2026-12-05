# TesisMaster AI · PostgreSQL

## Carga
Crea una base vacía de demostración y ejecuta **desde la carpeta `datos`** (las rutas de los CSV son relativas):

    psql -X -d BASE_DEMO -f ../instalar.psql

Queda con siete tablas en el esquema `tesismaster_ai` (5 universidades, 571 usuarios, 500 tesis, 860 avances, 800 revisiones, 600 reuniones, 1 500 referencias).
Después ejecuta `5. Usuario.sql` como administrador para crear los grupos de permisos (`tm_admin`, `tm_operador`, `tm_consulta`).

## Contenido
- `1. Base_datos.sql` … `6. Data.sql`: creación, tablas, índices, función/procedimiento, roles y carga.
- `7. Backups_Restore.sql`: respaldo con `pg_dump` y restauración con `pg_restore`, con verificación de conteos.
- `8. Consultas.sql`: consultas con `EXPLAIN ANALYZE`.
- `Fragmentacion/Scripts/`: particionamiento horizontal local por universidad (demostración, no es distribución multinodo).
- `DiagramaLogico.png`: diagrama entidad-relación de las 7 tablas.

## Datos
Datos de demostración: nombres y correos ficticios y hash de prueba sin capacidad de autenticación. Los usuarios son los mismos que en MongoDB, Cassandra y Oracle (antes este CSV estaba anonimizado como "Usuario 001" y los demás gestores traían otros nombres).
