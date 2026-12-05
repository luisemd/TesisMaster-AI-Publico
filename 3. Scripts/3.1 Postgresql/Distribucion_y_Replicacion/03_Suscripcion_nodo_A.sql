\set ON_ERROR_STOP on
-- psql en nodo A: -v origen_conn='host=... port=5432 dbname=... user=...'
-- Credenciales mediante archivo passfile del servidor destino o autenticacion configurada.
CREATE SUBSCRIPTION tm_sub_desarrollo CONNECTION :'origen_conn' PUBLICATION tm_tesis_desarrollo WITH (copy_data=true, create_slot=true, enabled=true, synchronous_commit=off);
