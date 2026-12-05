-- CARGA DE DATOS ORIGINALES: ejecutar con psql, NO con Query Tool de pgAdmin.
-- Antes: ejecutar 2. Tablas.sql contra la BD tesismaster_ai.
-- En PowerShell ubíquese en la carpeta datos para que funcionen las rutas ./*.csv.
-- Comando: psql -U postgres -d tesismaster_ai -v ON_ERROR_STOP=1 -f "RUTA_COMPLETA\6. Data.sql"
-- IMPORTANTE: Este script reutiliza ObjectId hexadecimales de MongoDB y NO inventa datos.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL search_path TO tesismaster_ai;
CREATE SCHEMA IF NOT EXISTS importacion;

CREATE TABLE IF NOT EXISTS importacion.usuarios_staging (
  "_id" text,
  "nombres" text,
  "apellidos" text,
  "correo" text,
  "passwordHash" text,
  "rol" text,
  "universidad" text,
  "fechaRegistro" text,
  "activo" text
);
TRUNCATE importacion.usuarios_staging;

CREATE TABLE IF NOT EXISTS importacion.tesis_staging (
  "_id" text,
  "tesistaId" text,
  "asesorId" text,
  "titulo" text,
  "descripcion" text,
  "lineaInvestigacion" text,
  "nivelAcademico" text,
  "estado" text,
  "etapaActual" text,
  "etapas" text,
  "fechaInicio" text,
  "fechaFinalizacion" text
);
TRUNCATE importacion.tesis_staging;

CREATE TABLE IF NOT EXISTS importacion.avances_staging (
  "_id" text,
  "tesisId" text,
  "etapaId" text,
  "numeroVersion" text,
  "descripcion" text,
  "archivoUrl" text,
  "fechaEntrega" text,
  "estado" text
);
TRUNCATE importacion.avances_staging;

CREATE TABLE IF NOT EXISTS importacion.revisiones_staging (
  "_id" text,
  "avanceId" text,
  "asesorId" text,
  "observaciones" text,
  "decision" text,
  "fechaRevision" text
);
TRUNCATE importacion.revisiones_staging;

CREATE TABLE IF NOT EXISTS importacion.reuniones_staging (
  "_id" text,
  "tesisId" text,
  "asesorId" text,
  "fechaHora" text,
  "modalidad" text,
  "estado" text,
  "temas" text,
  "acuerdos" text
);
TRUNCATE importacion.reuniones_staging;

CREATE TABLE IF NOT EXISTS importacion.referencias_staging (
  "_id" text,
  "tesisId" text,
  "tipoFuente" text,
  "autores" text,
  "titulo" text,
  "anio" text,
  "publicacion" text,
  "doi" text,
  "url" text,
  "metadatos" text,
  "referenciaApa" text
);
TRUNCATE importacion.referencias_staging;

\copy importacion.usuarios_staging FROM './usuarios.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
INSERT INTO tesismaster_ai.usuarios (id, nombres, apellidos, correo, password_hash, rol, universidad, fecha_registro, activo)
SELECT NULLIF(_id, ''), nombres, apellidos, correo, NULLIF("passwordHash", ''), rol, NULLIF(universidad, ''), NULLIF("fechaRegistro", '')::timestamptz, activo::boolean
FROM importacion.usuarios_staging
ON CONFLICT (id) DO NOTHING;

\copy importacion.tesis_staging FROM './tesis.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
INSERT INTO tesismaster_ai.tesis (id, tesista_id, asesor_id, titulo, descripcion, linea_investigacion, nivel_academico, estado, etapa_actual, etapas, fecha_inicio, fecha_finalizacion)
SELECT _id, "tesistaId", "asesorId", titulo, NULLIF(descripcion, ''), NULLIF("lineaInvestigacion", ''), NULLIF("nivelAcademico", ''), NULLIF(estado, ''), NULLIF("etapaActual", '')::integer, etapas::jsonb, NULLIF("fechaInicio", '')::timestamptz, NULLIF("fechaFinalizacion", '')::timestamptz
FROM importacion.tesis_staging
ON CONFLICT (id) DO NOTHING;

\copy importacion.avances_staging FROM './avances.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
INSERT INTO tesismaster_ai.avances (id, tesis_id, etapa_id, numero_version, descripcion, archivo_url, fecha_entrega, estado)
SELECT _id, "tesisId", NULLIF("etapaId", ''), NULLIF("numeroVersion", '')::integer, NULLIF(descripcion, ''), NULLIF("archivoUrl", ''), NULLIF("fechaEntrega", '')::timestamptz, NULLIF(estado, '')
FROM importacion.avances_staging
ON CONFLICT (id) DO NOTHING;

\copy importacion.revisiones_staging FROM './revisiones.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
INSERT INTO tesismaster_ai.revisiones (id, avance_id, asesor_id, observaciones, decision, fecha_revision)
SELECT _id, "avanceId", "asesorId", NULLIF(observaciones, ''), NULLIF(decision, ''), NULLIF("fechaRevision", '')::timestamptz
FROM importacion.revisiones_staging
ON CONFLICT (id) DO NOTHING;

\copy importacion.reuniones_staging FROM './reuniones.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
INSERT INTO tesismaster_ai.reuniones (id, tesis_id, asesor_id, fecha_hora, modalidad, estado, temas, acuerdos)
SELECT _id, "tesisId", "asesorId", NULLIF("fechaHora", '')::timestamptz, NULLIF(modalidad, ''), NULLIF(estado, ''), NULLIF(temas, '')::jsonb, NULLIF(acuerdos, '')::jsonb
FROM importacion.reuniones_staging
ON CONFLICT (id) DO NOTHING;

\copy importacion.referencias_staging FROM './referencias.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
INSERT INTO tesismaster_ai.referencias (id, tesis_id, tipo_fuente, autores, titulo, anio, publicacion, doi, url, metadatos, referencia_apa)
SELECT _id, "tesisId", NULLIF("tipoFuente", ''), NULLIF(autores, '')::jsonb, NULLIF(titulo, ''), NULLIF(anio, '')::integer, NULLIF(publicacion, ''), NULLIF(doi, ''), NULLIF(url, ''), NULLIF(metadatos, '')::jsonb, NULLIF("referenciaApa", '')
FROM importacion.referencias_staging
ON CONFLICT (id) DO NOTHING;

COMMIT;

-- Si la carga falla: se revierte la transacción y psql detiene la ejecución.
-- Los conteos de validación están al final de este archivo.


-- ===== Catalogo de universidades (se ejecuta despues de la carga) =====
-- Ejecutar como propietario después de cargar o restaurar tesismaster_ai.
-- El catálogo se obtiene de los nombres registrados en usuarios.
BEGIN;

CREATE TABLE tesismaster_ai.universidades (
    id_universidad integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre text NOT NULL UNIQUE,
    CHECK (length(btrim(nombre)) > 0)
);

INSERT INTO tesismaster_ai.universidades (nombre)
SELECT DISTINCT universidad
FROM tesismaster_ai.usuarios
WHERE universidad IS NOT NULL
ORDER BY universidad;

-- Usa la columna original para mantener la compatibilidad de las consultas y cargas.
ALTER TABLE tesismaster_ai.usuarios
    ADD CONSTRAINT usuarios_universidad_fk
    FOREIGN KEY (universidad) REFERENCES tesismaster_ai.universidades (nombre)
    ON UPDATE CASCADE;

DO $$
BEGIN
    IF EXISTS (SELECT FROM pg_roles WHERE rolname = 'tm_admin') THEN
        GRANT SELECT, INSERT, UPDATE, DELETE ON tesismaster_ai.universidades TO tm_admin;
        GRANT USAGE, SELECT ON SEQUENCE tesismaster_ai.universidades_id_universidad_seq TO tm_admin;
    END IF;
    IF EXISTS (SELECT FROM pg_roles WHERE rolname = 'tm_operador') THEN
        GRANT SELECT ON tesismaster_ai.universidades TO tm_operador;
    END IF;
    IF EXISTS (SELECT FROM pg_roles WHERE rolname = 'tm_consulta') THEN
        GRANT SELECT ON tesismaster_ai.universidades TO tm_consulta;
    END IF;
END
$$;

COMMIT;

SELECT 'universidades' AS entidad, count(*) AS registros FROM tesismaster_ai.universidades
UNION ALL SELECT 'usuarios', count(*) FROM tesismaster_ai.usuarios
UNION ALL SELECT 'tesis', count(*) FROM tesismaster_ai.tesis;
