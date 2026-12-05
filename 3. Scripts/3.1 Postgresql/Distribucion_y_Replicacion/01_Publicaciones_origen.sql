\set ON_ERROR_STOP on
-- PostgreSQL >=15; ejecutar en la BD origen como propietario de tesis.
DO $$ BEGIN
 IF current_setting('wal_level') <> 'logical' THEN
  RAISE EXCEPTION 'Configurar wal_level=logical y reiniciar PostgreSQL antes de continuar';
 END IF;
END $$;
BEGIN;
-- El filtro usa estado, que no es parte de la PK: FULL permite replicar UPDATE/DELETE.
ALTER TABLE tesismaster_ai.tesis REPLICA IDENTITY FULL;
CREATE PUBLICATION tm_tesis_desarrollo FOR TABLE tesismaster_ai.tesis WHERE (estado = 'en_desarrollo');
CREATE PUBLICATION tm_tesis_otros FOR TABLE tesismaster_ai.tesis WHERE (estado IS DISTINCT FROM 'en_desarrollo');
COMMIT;
SELECT pubname, schemaname, tablename, rowfilter FROM pg_publication_tables WHERE pubname IN ('tm_tesis_desarrollo','tm_tesis_otros');
