-- TESISMASTER AI: DDL PostgreSQL (estructura inicial; ejecutar sobre base nueva)
-- IDs MongoDB ObjectId representados como CHAR(24), para conservar vínculos.
CREATE SCHEMA IF NOT EXISTS tesismaster_ai;
SET search_path TO tesismaster_ai;
CREATE TABLE IF NOT EXISTS usuarios (
 id CHAR(24) PRIMARY KEY, nombres TEXT NOT NULL, apellidos TEXT NOT NULL,
 correo TEXT NOT NULL UNIQUE, password_hash TEXT, rol TEXT NOT NULL,
 universidad TEXT, fecha_registro TIMESTAMPTZ, activo BOOLEAN NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_usuario_rol_universidad ON usuarios(rol, universidad);
CREATE TABLE IF NOT EXISTS tesis (
 id CHAR(24) PRIMARY KEY, tesista_id CHAR(24) NOT NULL UNIQUE REFERENCES usuarios(id),
 asesor_id CHAR(24) NOT NULL REFERENCES usuarios(id), titulo TEXT NOT NULL,
 descripcion TEXT, linea_investigacion TEXT, nivel_academico TEXT,
 estado TEXT, etapa_actual INTEGER, etapas JSONB NOT NULL,
 fecha_inicio TIMESTAMPTZ, fecha_finalizacion TIMESTAMPTZ
);
CREATE INDEX IF NOT EXISTS idx_tesis_asesor ON tesis(asesor_id);
CREATE TABLE IF NOT EXISTS avances (
 id CHAR(24) PRIMARY KEY, tesis_id CHAR(24) NOT NULL REFERENCES tesis(id),
 etapa_id CHAR(24), numero_version INTEGER, descripcion TEXT,
 archivo_url TEXT, fecha_entrega TIMESTAMPTZ, estado TEXT
);
CREATE INDEX IF NOT EXISTS idx_avances_tesis_fecha ON avances(tesis_id,fecha_entrega DESC);
CREATE TABLE IF NOT EXISTS revisiones (
 id CHAR(24) PRIMARY KEY, avance_id CHAR(24) NOT NULL REFERENCES avances(id),
 asesor_id CHAR(24) NOT NULL REFERENCES usuarios(id), observaciones TEXT,
 decision TEXT, fecha_revision TIMESTAMPTZ
);
CREATE INDEX IF NOT EXISTS idx_revision_avance ON revisiones(avance_id);
CREATE TABLE IF NOT EXISTS reuniones (
 id CHAR(24) PRIMARY KEY, tesis_id CHAR(24) NOT NULL REFERENCES tesis(id),
 asesor_id CHAR(24) NOT NULL REFERENCES usuarios(id), fecha_hora TIMESTAMPTZ,
 modalidad TEXT, estado TEXT, temas JSONB, acuerdos JSONB
);
CREATE INDEX IF NOT EXISTS idx_reuniones_tesis_fecha ON reuniones(tesis_id, fecha_hora DESC);
CREATE TABLE IF NOT EXISTS referencias (
 id CHAR(24) PRIMARY KEY, tesis_id CHAR(24) NOT NULL REFERENCES tesis(id),
 tipo_fuente TEXT, autores JSONB, titulo TEXT, anio INTEGER,
 publicacion TEXT, doi TEXT, url TEXT, metadatos JSONB, referencia_apa TEXT
);
CREATE INDEX IF NOT EXISTS idx_referencias_tesis ON referencias(tesis_id);
-- La colección vacía pruebas_crud no se materializa en esta primera versión.
