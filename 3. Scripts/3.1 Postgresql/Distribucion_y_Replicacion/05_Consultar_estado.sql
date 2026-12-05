-- Ejecutar en cada destino despues de completar la copia inicial.
SELECT subname, pid, received_lsn, latest_end_lsn, latest_end_time FROM pg_stat_subscription;
SELECT s.subname, r.srrelid::regclass AS tabla, r.srsubstate FROM pg_subscription_rel r JOIN pg_subscription s ON s.oid=r.srsubid;
SELECT estado, count(*) FROM tesismaster_ai.tesis GROUP BY estado ORDER BY estado;
SELECT count(*) FILTER (WHERE estado='en_desarrollo') AS desarrollo,
 count(*) FILTER (WHERE estado IS DISTINCT FROM 'en_desarrollo') AS otros,
 count(*) AS total FROM tesismaster_ai.tesis;
-- En origen: SELECT slot_name, active, confirmed_flush_lsn FROM pg_replication_slots;
