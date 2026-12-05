-- Catálogo de las 5 universidades. Ejecutar conectado como TESISMASTER_AI, después de "2. Tablas.sql"
-- y ANTES de "3. Importar_CSV_Oracle.py" (el importador exige exactamente 5 filas).
-- Valores tomados del Data Pump original (TESISMASTER_ORACLE_BACKUP_01.DMP); los IDs coinciden con las vistas V_TESIS_*.
INSERT INTO UNIVERSIDADES (UNIVERSIDAD_ID, NOMBRE, SIGLA, PAIS) VALUES (1, 'Universidad Tecnologica del Peru', 'UTP',   'Peru');
INSERT INTO UNIVERSIDADES (UNIVERSIDAD_ID, NOMBRE, SIGLA, PAIS) VALUES (2, 'Universidad Cesar Vallejo',        'UCV',   'Peru');
INSERT INTO UNIVERSIDADES (UNIVERSIDAD_ID, NOMBRE, SIGLA, PAIS) VALUES (3, 'Universidad Privada del Norte',    'UPN',   'Peru');
INSERT INTO UNIVERSIDADES (UNIVERSIDAD_ID, NOMBRE, SIGLA, PAIS) VALUES (4, 'Universidad Cientifica del Sur',   'UCSUR', 'Peru');
INSERT INTO UNIVERSIDADES (UNIVERSIDAD_ID, NOMBRE, SIGLA, PAIS) VALUES (5, 'Universidad Continental',          'UC',    'Peru');
COMMIT;
SELECT COUNT(*) AS universidades FROM UNIVERSIDADES;  -- Esperado: 5
