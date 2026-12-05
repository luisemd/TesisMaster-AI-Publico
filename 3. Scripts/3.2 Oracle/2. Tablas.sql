-- DDL real de tablas, extraido de SQL Developer. Ejecutar conectado como TESISMASTER_AI.
--  DDL for Table AVANCES
--------------------------------------------------------

  CREATE TABLE "AVANCES" 
   (	"ID" CHAR(24 BYTE), 
	"TESIS_ID" CHAR(24 BYTE), 
	"ETAPA_ID" CHAR(24 BYTE), 
	"NUMERO_VERSION" NUMBER(5,0), 
	"DESCRIPCION" CLOB, 
	"ARCHIVO_URL" VARCHAR2(1000 BYTE), 
	"FECHA_ENTREGA" TIMESTAMP (6) WITH TIME ZONE, 
	"ESTADO" VARCHAR2(50 BYTE)
   ) ;


















--------------------------------------------------------

--  DDL for Table REFERENCIAS
--------------------------------------------------------

  CREATE TABLE "REFERENCIAS" 
   (	"ID" CHAR(24 BYTE), 
	"TESIS_ID" CHAR(24 BYTE), 
	"TIPO_FUENTE" VARCHAR2(80 BYTE), 
	"AUTORES" CLOB, 
	"TITULO" VARCHAR2(1000 BYTE), 
	"ANIO" NUMBER(4,0), 
	"PUBLICACION" VARCHAR2(1000 BYTE), 
	"DOI" VARCHAR2(500 BYTE), 
	"URL" VARCHAR2(2000 BYTE), 
	"METADATOS" CLOB, 
	"REFERENCIA_APA" CLOB
   ) ;


















--------------------------------------------------------

--  DDL for Table REUNIONES
--------------------------------------------------------

  CREATE TABLE "REUNIONES" 
   (	"ID" CHAR(24 BYTE), 
	"TESIS_ID" CHAR(24 BYTE), 
	"ASESOR_ID" CHAR(24 BYTE), 
	"FECHA_HORA" TIMESTAMP (6) WITH TIME ZONE, 
	"MODALIDAD" VARCHAR2(50 BYTE), 
	"ESTADO" VARCHAR2(50 BYTE), 
	"TEMAS" CLOB, 
	"ACUERDOS" CLOB
   ) ;


















--------------------------------------------------------

--  DDL for Table REVISIONES
--------------------------------------------------------

  CREATE TABLE "REVISIONES" 
   (	"ID" CHAR(24 BYTE), 
	"AVANCE_ID" CHAR(24 BYTE), 
	"ASESOR_ID" CHAR(24 BYTE), 
	"COMENTARIOS" CLOB, 
	"CALIFICACION" NUMBER(5,2), 
	"ESTADO" VARCHAR2(50 BYTE), 
	"FECHA_REVISION" TIMESTAMP (6) WITH TIME ZONE, 
	"OBSERVACIONES" CLOB, 
	"DECISION" VARCHAR2(100 BYTE)
   ) ;


















--------------------------------------------------------

--  DDL for Table TESIS
--------------------------------------------------------

  CREATE TABLE "TESIS" 
   (	"ID" CHAR(24 BYTE), 
	"TESISTA_ID" CHAR(24 BYTE), 
	"ASESOR_ID" CHAR(24 BYTE), 
	"TITULO" VARCHAR2(500 BYTE), 
	"DESCRIPCION" CLOB, 
	"LINEA_INVESTIGACION" VARCHAR2(250 BYTE), 
	"NIVEL_ACADEMICO" VARCHAR2(100 BYTE), 
	"ESTADO" VARCHAR2(50 BYTE), 
	"ETAPA_ACTUAL" NUMBER(3,0), 
	"ETAPAS" CLOB, 
	"FECHA_INICIO" TIMESTAMP (6) WITH TIME ZONE, 
	"FECHA_FINALIZACION" TIMESTAMP (6) WITH TIME ZONE
   ) ;


















--------------------------------------------------------

--  DDL for Table UNIVERSIDADES
--------------------------------------------------------

  CREATE TABLE "UNIVERSIDADES" 
   (	"UNIVERSIDAD_ID" NUMBER(2,0), 
	"NOMBRE" VARCHAR2(150 BYTE), 
	"SIGLA" VARCHAR2(15 BYTE), 
	"PAIS" VARCHAR2(50 BYTE) DEFAULT 'Peru'
   ) ;












--------------------------------------------------------

--  DDL for Table USUARIOS
--------------------------------------------------------

  CREATE TABLE "USUARIOS" 
   (	"ID" CHAR(24 BYTE), 
	"NOMBRES" VARCHAR2(120 BYTE), 
	"APELLIDOS" VARCHAR2(120 BYTE), 
	"CORREO" VARCHAR2(200 BYTE), 
	"ROL" VARCHAR2(30 BYTE), 
	"UNIVERSIDAD" VARCHAR2(150 BYTE), 
	"UNIVERSIDAD_ID" NUMBER(2,0), 
	"FECHA_REGISTRO" TIMESTAMP (6) WITH TIME ZONE, 
	"PASSWORD_HASH" VARCHAR2(500 BYTE), 
	"ACTIVO" VARCHAR2(5 BYTE)
   ) ;


















--------------------------------------------------------
