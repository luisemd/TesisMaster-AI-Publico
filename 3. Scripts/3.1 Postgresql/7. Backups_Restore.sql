-- Respaldo y restauración de PostgreSQL.
-- Los comandos 1 y 2 se ejecutan en la terminal (no dentro de psql).
--
-- 1) Respaldo lógico en formato custom:
--      pg_dump -Fc -f tesismaster.demo.dump BASE_DEMO
--
-- 2) Restauración en una base vacía:
--      pg_restore --exit-on-error --no-owner --no-acl -d BASE_RESTAURADA tesismaster.demo.dump
--
-- 3) Verificación: ejecutar en la base original y en la restaurada, y comparar los conteos.
SELECT 'universidades' AS tabla, count(*) AS registros FROM tesismaster_ai.universidades
UNION ALL SELECT 'usuarios',    count(*) FROM tesismaster_ai.usuarios
UNION ALL SELECT 'tesis',       count(*) FROM tesismaster_ai.tesis
UNION ALL SELECT 'avances',     count(*) FROM tesismaster_ai.avances
UNION ALL SELECT 'revisiones',  count(*) FROM tesismaster_ai.revisiones
UNION ALL SELECT 'reuniones',   count(*) FROM tesismaster_ai.reuniones
UNION ALL SELECT 'referencias', count(*) FROM tesismaster_ai.referencias;
