-- Integración analítica de las 4 bases: el conteo de Hadoop (HDFS/Hive) debe coincidir con el de cada gestor.
-- Los conteos de los otros gestores salen de sus propios scripts de verificación:
--   PostgreSQL: 7. Backups_Restore.sql · Oracle: 4. Validaciones.sql / 7 tablas · MongoDB: db.<coleccion>.countDocuments() · Cassandra: 05_Conteos.cql
-- Oracle tiene además la tabla UNIVERSIDADES (5); MongoDB y Cassandra no la tienen como colección/tabla.
USE tesismaster_hdfs;
SELECT tabla, hadoop, postgresql, oracle, mongodb, cassandra,
       CASE WHEN hadoop = postgresql AND hadoop = oracle AND hadoop = mongodb AND hadoop = cassandra THEN 'OK' ELSE 'REVISAR' END AS estado
FROM (
  SELECT 'usuarios' AS tabla, COUNT(*) AS hadoop, 571 AS postgresql, 571 AS oracle, 571 AS mongodb, 571 AS cassandra FROM v_usuarios
  UNION ALL SELECT 'tesis',       COUNT(*), 500,  500,  500,  500  FROM v_tesis
  UNION ALL SELECT 'avances',     COUNT(*), 860,  860,  860,  860  FROM v_avances
  UNION ALL SELECT 'revisiones',  COUNT(*), 800,  800,  800,  800  FROM v_revisiones
  UNION ALL SELECT 'reuniones',   COUNT(*), 600,  600,  600,  600  FROM v_reuniones
  UNION ALL SELECT 'referencias', COUNT(*), 1500, 1500, 1500, 1500 FROM v_referencias
) c
ORDER BY tabla;

-- Total de registros (sin universidades): 4 831. Con universidades (PostgreSQL y Oracle): 4 836.
SELECT SUM(n) AS total_hadoop FROM (
  SELECT COUNT(*) AS n FROM v_usuarios UNION ALL SELECT COUNT(*) FROM v_tesis UNION ALL SELECT COUNT(*) FROM v_avances
  UNION ALL SELECT COUNT(*) FROM v_revisiones UNION ALL SELECT COUNT(*) FROM v_reuniones UNION ALL SELECT COUNT(*) FROM v_referencias
) t;
