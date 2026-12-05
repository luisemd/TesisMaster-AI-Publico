-- TesisMaster AI · Hive. Ejecutar:  beeline -u jdbc:hive2://localhost:10000 -f 02_tablas_hive.hql
-- Capa 1: tablas EXTERNAS sobre los CSV de HDFS (OpenCSVSerde lee todo como string; la cabecera se omite).
-- Capa 2: vistas v_* con los tipos correctos (fechas, enteros, booleanos). Las consultas usan solo las vistas.
CREATE DATABASE IF NOT EXISTS tesismaster_hdfs;
USE tesismaster_hdfs;

CREATE EXTERNAL TABLE IF NOT EXISTS raw_universidades (
  universidad_id STRING, nombre STRING, sigla STRING, pais STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"', 'escapeChar'='"')
STORED AS TEXTFILE LOCATION '/tesismaster/raw/universidades'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS raw_usuarios (
  id STRING, nombres STRING, apellidos STRING, correo STRING, password_hash STRING,
  rol STRING, universidad STRING, fecha_registro STRING, activo STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"', 'escapeChar'='"')
STORED AS TEXTFILE LOCATION '/tesismaster/raw/usuarios'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS raw_tesis (
  id STRING, tesista_id STRING, asesor_id STRING, titulo STRING, descripcion STRING,
  linea_investigacion STRING, nivel_academico STRING, estado STRING, etapa_actual STRING,
  etapas STRING, fecha_inicio STRING, fecha_finalizacion STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"', 'escapeChar'='"')
STORED AS TEXTFILE LOCATION '/tesismaster/raw/tesis'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS raw_avances (
  id STRING, tesis_id STRING, etapa_id STRING, numero_version STRING, descripcion STRING,
  archivo_url STRING, fecha_entrega STRING, estado STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"', 'escapeChar'='"')
STORED AS TEXTFILE LOCATION '/tesismaster/raw/avances'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS raw_revisiones (
  id STRING, avance_id STRING, asesor_id STRING, observaciones STRING, decision STRING, fecha_revision STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"', 'escapeChar'='"')
STORED AS TEXTFILE LOCATION '/tesismaster/raw/revisiones'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS raw_reuniones (
  id STRING, tesis_id STRING, asesor_id STRING, fecha_hora STRING, modalidad STRING,
  estado STRING, temas STRING, acuerdos STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"', 'escapeChar'='"')
STORED AS TEXTFILE LOCATION '/tesismaster/raw/reuniones'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE IF NOT EXISTS raw_referencias (
  id STRING, tesis_id STRING, tipo_fuente STRING, autores STRING, titulo STRING, anio STRING,
  publicacion STRING, doi STRING, url STRING, metadatos STRING, referencia_apa STRING)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES ('separatorChar'=',', 'quoteChar'='"', 'escapeChar'='"')
STORED AS TEXTFILE LOCATION '/tesismaster/raw/referencias'
TBLPROPERTIES ('skip.header.line.count'='1');

-- Fechas ISO "2026-11-15T01:55:21.204+00:00": se toman los primeros 23 caracteres (UTC) y se cambia la T por espacio.
CREATE VIEW IF NOT EXISTS v_universidades AS
SELECT CAST(universidad_id AS INT) AS universidad_id, nombre, sigla, pais FROM raw_universidades;

CREATE VIEW IF NOT EXISTS v_usuarios AS
SELECT id, nombres, apellidos, correo, rol, universidad,
       CAST(regexp_replace(substr(fecha_registro,1,23),'T',' ') AS TIMESTAMP) AS fecha_registro,
       (activo = 'true') AS activo
FROM raw_usuarios;

CREATE VIEW IF NOT EXISTS v_tesis AS
SELECT id, tesista_id, asesor_id, titulo, linea_investigacion, nivel_academico, estado,
       CAST(etapa_actual AS INT) AS etapa_actual, etapas,
       CAST(regexp_replace(substr(fecha_inicio,1,23),'T',' ') AS TIMESTAMP) AS fecha_inicio
FROM raw_tesis;

CREATE VIEW IF NOT EXISTS v_avances AS
SELECT id, tesis_id, etapa_id, CAST(numero_version AS INT) AS numero_version, estado,
       CAST(regexp_replace(substr(fecha_entrega,1,23),'T',' ') AS TIMESTAMP) AS fecha_entrega
FROM raw_avances;

CREATE VIEW IF NOT EXISTS v_revisiones AS
SELECT id, avance_id, asesor_id, decision,
       CAST(regexp_replace(substr(fecha_revision,1,23),'T',' ') AS TIMESTAMP) AS fecha_revision
FROM raw_revisiones;

CREATE VIEW IF NOT EXISTS v_reuniones AS
SELECT id, tesis_id, asesor_id, modalidad, estado,
       CAST(regexp_replace(substr(fecha_hora,1,23),'T',' ') AS TIMESTAMP) AS fecha_hora
FROM raw_reuniones;

CREATE VIEW IF NOT EXISTS v_referencias AS
SELECT id, tesis_id, tipo_fuente, titulo, CAST(anio AS INT) AS anio, publicacion
FROM raw_referencias;
