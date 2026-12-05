\set ON_ERROR_STOP on
-- Ejecutar en cada base DESTINO dedicada y vacia, nunca en la BD origen.
BEGIN;
CREATE SCHEMA IF NOT EXISTS tesismaster_ai;
CREATE TABLE tesismaster_ai.tesis (
 id CHAR(24) PRIMARY KEY, tesista_id CHAR(24) NOT NULL UNIQUE,
 asesor_id CHAR(24) NOT NULL, titulo TEXT NOT NULL, descripcion TEXT,
 linea_investigacion TEXT, nivel_academico TEXT, estado TEXT,
 etapa_actual INTEGER, etapas JSONB NOT NULL, fecha_inicio TIMESTAMPTZ,
 fecha_finalizacion TIMESTAMPTZ
);
COMMIT;
-- No se definen FK hacia usuarios: los nodos contienen solo fragmentos de tesis.
