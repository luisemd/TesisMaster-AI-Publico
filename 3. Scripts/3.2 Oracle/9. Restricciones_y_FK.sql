-- Restricciones originales de Oracle.
--  Constraints for Table REUNIONES
--------------------------------------------------------

  ALTER TABLE "REUNIONES" MODIFY ("TESIS_ID" NOT NULL ENABLE);
  ALTER TABLE "REUNIONES" MODIFY ("ASESOR_ID" NOT NULL ENABLE);
  ALTER TABLE "REUNIONES" ADD CONSTRAINT "CK_REUNIONES_TEMAS_JSON" CHECK (TEMAS IS JSON) ENABLE;
  ALTER TABLE "REUNIONES" ADD CONSTRAINT "CK_REUNIONES_ACUERDOS_JSON" CHECK (ACUERDOS IS JSON) ENABLE;
  ALTER TABLE "REUNIONES" ADD PRIMARY KEY ("ID")
  USING INDEX  ENABLE;
--------------------------------------------------------

--  Constraints for Table REFERENCIAS
--------------------------------------------------------

  ALTER TABLE "REFERENCIAS" MODIFY ("TESIS_ID" NOT NULL ENABLE);
  ALTER TABLE "REFERENCIAS" ADD CONSTRAINT "CK_REFERENCIAS_AUTORES_JSON" CHECK (AUTORES IS JSON) ENABLE;
  ALTER TABLE "REFERENCIAS" ADD CONSTRAINT "CK_REFERENCIAS_METADATOS_JSON" CHECK (METADATOS IS JSON) ENABLE;
  ALTER TABLE "REFERENCIAS" ADD PRIMARY KEY ("ID")
  USING INDEX  ENABLE;
--------------------------------------------------------

--  Constraints for Table USUARIOS
--------------------------------------------------------

  ALTER TABLE "USUARIOS" MODIFY ("NOMBRES" NOT NULL ENABLE);
  ALTER TABLE "USUARIOS" MODIFY ("CORREO" NOT NULL ENABLE);
  ALTER TABLE "USUARIOS" MODIFY ("ROL" NOT NULL ENABLE);
  ALTER TABLE "USUARIOS" ADD CONSTRAINT "CK_USUARIOS_ROL" CHECK (ROL IN ('tesista', 'asesor', 'admin')) ENABLE;
  ALTER TABLE "USUARIOS" ADD PRIMARY KEY ("ID")
  USING INDEX  ENABLE;
  ALTER TABLE "USUARIOS" ADD CONSTRAINT "UQ_USUARIOS_CORREO" UNIQUE ("CORREO")
  USING INDEX  ENABLE;
--------------------------------------------------------

--  Constraints for Table TESIS
--------------------------------------------------------

  ALTER TABLE "TESIS" MODIFY ("TESISTA_ID" NOT NULL ENABLE);
  ALTER TABLE "TESIS" MODIFY ("ASESOR_ID" NOT NULL ENABLE);
  ALTER TABLE "TESIS" MODIFY ("TITULO" NOT NULL ENABLE);
  ALTER TABLE "TESIS" ADD CONSTRAINT "CK_TESIS_ETAPAS_JSON" CHECK (ETAPAS IS JSON) ENABLE;
  ALTER TABLE "TESIS" ADD PRIMARY KEY ("ID")
  USING INDEX  ENABLE;
  ALTER TABLE "TESIS" ADD CONSTRAINT "UQ_TESIS_TESISTA" UNIQUE ("TESISTA_ID")
  USING INDEX  ENABLE;
--------------------------------------------------------

--  Constraints for Table UNIVERSIDADES
--------------------------------------------------------

  ALTER TABLE "UNIVERSIDADES" MODIFY ("NOMBRE" NOT NULL ENABLE);
  ALTER TABLE "UNIVERSIDADES" MODIFY ("SIGLA" NOT NULL ENABLE);
  ALTER TABLE "UNIVERSIDADES" MODIFY ("PAIS" NOT NULL ENABLE);
  ALTER TABLE "UNIVERSIDADES" ADD PRIMARY KEY ("UNIVERSIDAD_ID")
  USING INDEX  ENABLE;
  ALTER TABLE "UNIVERSIDADES" ADD CONSTRAINT "UQ_UNIVERSIDAD_NOMBRE" UNIQUE ("NOMBRE")
  USING INDEX  ENABLE;
  ALTER TABLE "UNIVERSIDADES" ADD CONSTRAINT "UQ_UNIVERSIDAD_SIGLA" UNIQUE ("SIGLA")
  USING INDEX  ENABLE;
--------------------------------------------------------

--  Constraints for Table AVANCES
--------------------------------------------------------

  ALTER TABLE "AVANCES" MODIFY ("TESIS_ID" NOT NULL ENABLE);
  ALTER TABLE "AVANCES" ADD PRIMARY KEY ("ID")
  USING INDEX  ENABLE;
--------------------------------------------------------

--  Constraints for Table REVISIONES
--------------------------------------------------------

  ALTER TABLE "REVISIONES" MODIFY ("AVANCE_ID" NOT NULL ENABLE);
  ALTER TABLE "REVISIONES" MODIFY ("ASESOR_ID" NOT NULL ENABLE);
  ALTER TABLE "REVISIONES" ADD PRIMARY KEY ("ID")
  USING INDEX  ENABLE;
--------------------------------------------------------

--  Ref Constraints for Table AVANCES
--------------------------------------------------------

  ALTER TABLE "AVANCES" ADD CONSTRAINT "FK_AVANCES_TESIS" FOREIGN KEY ("TESIS_ID")
	  REFERENCES "TESIS" ("ID") ENABLE;
--------------------------------------------------------

--  Ref Constraints for Table REFERENCIAS
--------------------------------------------------------

  ALTER TABLE "REFERENCIAS" ADD CONSTRAINT "FK_REFERENCIAS_TESIS" FOREIGN KEY ("TESIS_ID")
	  REFERENCES "TESIS" ("ID") ENABLE;
--------------------------------------------------------

--  Ref Constraints for Table REUNIONES
--------------------------------------------------------

  ALTER TABLE "REUNIONES" ADD CONSTRAINT "FK_REUNIONES_TESIS" FOREIGN KEY ("TESIS_ID")
	  REFERENCES "TESIS" ("ID") ENABLE;
  ALTER TABLE "REUNIONES" ADD CONSTRAINT "FK_REUNIONES_ASESOR" FOREIGN KEY ("ASESOR_ID")
	  REFERENCES "USUARIOS" ("ID") ENABLE;
--------------------------------------------------------

--  Ref Constraints for Table REVISIONES
--------------------------------------------------------

  ALTER TABLE "REVISIONES" ADD CONSTRAINT "FK_REVISIONES_AVANCE" FOREIGN KEY ("AVANCE_ID")
	  REFERENCES "AVANCES" ("ID") ENABLE;
  ALTER TABLE "REVISIONES" ADD CONSTRAINT "FK_REVISIONES_ASESOR" FOREIGN KEY ("ASESOR_ID")
	  REFERENCES "USUARIOS" ("ID") ENABLE;
--------------------------------------------------------

--  Ref Constraints for Table TESIS
--------------------------------------------------------

  ALTER TABLE "TESIS" ADD CONSTRAINT "FK_TESIS_TESISTA" FOREIGN KEY ("TESISTA_ID")
	  REFERENCES "USUARIOS" ("ID") ENABLE;
  ALTER TABLE "TESIS" ADD CONSTRAINT "FK_TESIS_ASESOR" FOREIGN KEY ("ASESOR_ID")
	  REFERENCES "USUARIOS" ("ID") ENABLE;
--------------------------------------------------------

--  Ref Constraints for Table USUARIOS
--------------------------------------------------------

  ALTER TABLE "USUARIOS" ADD CONSTRAINT "FK_USUARIOS_UNIVERSIDAD" FOREIGN KEY ("UNIVERSIDAD_ID")
	  REFERENCES "UNIVERSIDADES" ("UNIVERSIDAD_ID") ENABLE;
