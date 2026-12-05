-- DEMOSTRACION de particionamiento HORIZONTAL LOCAL. No es distribucion multinodo.
-- Ejecutar luego de 2. Tablas.sql y 6. Data.sql; solo una vez en base limpia.
-- NO modifica la tabla original tesismaster_ai.tesis ni sus FK.
BEGIN;
CREATE TABLE tesismaster_ai.tesis_fragmentadas (
 LIKE tesismaster_ai.tesis INCLUDING DEFAULTS,
 universidad text NOT NULL,
 PRIMARY KEY (universidad, id)
) PARTITION BY LIST (universidad);
CREATE TABLE tesismaster_ai.tesis_utp PARTITION OF tesismaster_ai.tesis_fragmentadas FOR VALUES IN ('Universidad Tecnologica del Peru');
CREATE TABLE tesismaster_ai.tesis_ucv PARTITION OF tesismaster_ai.tesis_fragmentadas FOR VALUES IN ('Universidad Cesar Vallejo');
CREATE TABLE tesismaster_ai.tesis_upn PARTITION OF tesismaster_ai.tesis_fragmentadas FOR VALUES IN ('Universidad Privada del Norte');
CREATE TABLE tesismaster_ai.tesis_cientifica PARTITION OF tesismaster_ai.tesis_fragmentadas FOR VALUES IN ('Universidad Cientifica del Sur');
CREATE TABLE tesismaster_ai.tesis_continental PARTITION OF tesismaster_ai.tesis_fragmentadas FOR VALUES IN ('Universidad Continental');
INSERT INTO tesismaster_ai.tesis_fragmentadas
 SELECT t.*, u.universidad FROM tesismaster_ai.tesis t JOIN tesismaster_ai.usuarios u ON t.tesista_id=u.id;
COMMIT;
