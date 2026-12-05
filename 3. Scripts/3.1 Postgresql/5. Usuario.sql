-- Cuentas del motor aparte. Asigna estos roles a las cuentas locales que correspondan.
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'tm_admin') THEN CREATE ROLE tm_admin NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'tm_operador') THEN CREATE ROLE tm_operador NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'tm_consulta') THEN CREATE ROLE tm_consulta NOLOGIN; END IF;
END
$$;
GRANT USAGE ON SCHEMA tesismaster_ai TO tm_admin, tm_operador, tm_consulta;
GRANT CREATE ON SCHEMA tesismaster_ai TO tm_admin;
GRANT ALL ON ALL TABLES IN SCHEMA tesismaster_ai TO tm_admin;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA tesismaster_ai TO tm_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA tesismaster_ai TO tm_operador;
GRANT SELECT ON ALL TABLES IN SCHEMA tesismaster_ai TO tm_consulta;
