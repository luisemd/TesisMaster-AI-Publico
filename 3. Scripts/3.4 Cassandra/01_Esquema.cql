-- TESISMASTER AI: CQL modelo por consultas; usar IDs de Mongo como text.
CREATE KEYSPACE IF NOT EXISTS tesismaster_ai_demo WITH replication = {'class':'NetworkTopologyStrategy','datacenter1':1};
USE tesismaster_ai_demo;
CREATE TABLE IF NOT EXISTS usuarios_por_id (
 id text PRIMARY KEY, nombres text, apellidos text, correo text,
 rol text, universidad text, fecha_registro timestamp, activo boolean
);
CREATE TABLE IF NOT EXISTS tesis_por_id (
 id text PRIMARY KEY, tesista_id text, asesor_id text, titulo text,
 descripcion text, linea_investigacion text, nivel_academico text, estado text,
 etapa_actual int, etapas_json text, fecha_inicio timestamp, fecha_finalizacion timestamp
);
CREATE TABLE IF NOT EXISTS tesis_por_tesista (
 tesista_id text, tesis_id text, asesor_id text, titulo text, estado text,
 PRIMARY KEY ((tesista_id), tesis_id)
);
CREATE TABLE IF NOT EXISTS tesis_por_asesor (
 asesor_id text, tesis_id text, tesista_id text, titulo text, estado text,
 PRIMARY KEY ((asesor_id), tesis_id)
);
CREATE TABLE IF NOT EXISTS usuarios_por_universidad (
 universidad text, id text, nombres text, apellidos text, rol text,
 PRIMARY KEY ((universidad), id)
);
CREATE TABLE IF NOT EXISTS avances_por_tesis (
 tesis_id text, fecha_entrega timestamp, id text, etapa_id text,
 numero_version int, descripcion text, archivo_url text, estado text,
 PRIMARY KEY ((tesis_id), fecha_entrega, id)
) WITH CLUSTERING ORDER BY (fecha_entrega DESC, id ASC);
CREATE TABLE IF NOT EXISTS revisiones_por_avance (
 avance_id text, fecha_revision timestamp, id text, asesor_id text,
 observaciones text, decision text,
 PRIMARY KEY ((avance_id), fecha_revision, id)
) WITH CLUSTERING ORDER BY (fecha_revision DESC, id ASC);
CREATE TABLE IF NOT EXISTS reuniones_por_tesis (
 tesis_id text, fecha_hora timestamp, id text, asesor_id text,
 modalidad text, estado text, temas_json text, acuerdos_json text,
 PRIMARY KEY ((tesis_id), fecha_hora, id)
) WITH CLUSTERING ORDER BY (fecha_hora DESC, id ASC);
CREATE TABLE IF NOT EXISTS referencias_por_tesis (
 tesis_id text, id text, tipo_fuente text, autores_json text, titulo text,
 anio int, publicacion text, doi text, url text,
 metadatos_json text, referencia_apa text,
 PRIMARY KEY ((tesis_id), id)
);
-- La desnormalización exige actualizar varias tablas al modificar una tesis o usuario.
