-- Ejecutar con un administrador en un laboratorio con autenticación y autorización habilitadas.
CREATE ROLE IF NOT EXISTS tm_cass_consulta WITH LOGIN = false;
CREATE ROLE IF NOT EXISTS tm_cass_operador WITH LOGIN = false;
GRANT SELECT ON KEYSPACE tesismaster_ai_demo TO tm_cass_consulta;
GRANT SELECT ON KEYSPACE tesismaster_ai_demo TO tm_cass_operador;
GRANT MODIFY ON KEYSPACE tesismaster_ai_demo TO tm_cass_operador;
LIST ALL PERMISSIONS OF tm_cass_consulta;
LIST ALL PERMISSIONS OF tm_cass_operador;
