-- Indices reales exportados por SQL Developer.
--  DDL for Index UQ_UNIVERSIDAD_NOMBRE
--------------------------------------------------------

  CREATE UNIQUE INDEX "UQ_UNIVERSIDAD_NOMBRE" ON "UNIVERSIDADES" ("NOMBRE") 
  ;
--------------------------------------------------------

--  DDL for Index UQ_UNIVERSIDAD_SIGLA
--------------------------------------------------------

  CREATE UNIQUE INDEX "UQ_UNIVERSIDAD_SIGLA" ON "UNIVERSIDADES" ("SIGLA") 
  ;
--------------------------------------------------------

--  DDL for Index UQ_USUARIOS_CORREO
--------------------------------------------------------

  CREATE UNIQUE INDEX "UQ_USUARIOS_CORREO" ON "USUARIOS" ("CORREO") 
  ;
--------------------------------------------------------

--  DDL for Index UQ_TESIS_TESISTA
--------------------------------------------------------

  CREATE UNIQUE INDEX "UQ_TESIS_TESISTA" ON "TESIS" ("TESISTA_ID") 
  ;
--------------------------------------------------------

--  DDL for Index IDX_REUNIONES_TESIS_FECHA
--------------------------------------------------------

  CREATE INDEX "IDX_REUNIONES_TESIS_FECHA" ON "REUNIONES" ("TESIS_ID", SYS_EXTRACT_UTC("FECHA_HORA") DESC) 
  ;
--------------------------------------------------------

--  DDL for Index IDX_TESIS_ASESOR
--------------------------------------------------------

  CREATE INDEX "IDX_TESIS_ASESOR" ON "TESIS" ("ASESOR_ID") 
  ;
--------------------------------------------------------

--  DDL for Index IDX_REFERENCIAS_TESIS
--------------------------------------------------------

  CREATE INDEX "IDX_REFERENCIAS_TESIS" ON "REFERENCIAS" ("TESIS_ID") 
  ;
--------------------------------------------------------

--  DDL for Index IDX_REVISIONES_AVANCE
--------------------------------------------------------

  CREATE INDEX "IDX_REVISIONES_AVANCE" ON "REVISIONES" ("AVANCE_ID") 
  ;
--------------------------------------------------------

--  DDL for Index IDX_AVANCES_TESIS_FECHA
--------------------------------------------------------

  CREATE INDEX "IDX_AVANCES_TESIS_FECHA" ON "AVANCES" ("TESIS_ID", SYS_EXTRACT_UTC("FECHA_ENTREGA") DESC) 
  ;
--------------------------------------------------------
