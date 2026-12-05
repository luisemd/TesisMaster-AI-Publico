-- Conteo y claves foraneas habilitadas.
SELECT COUNT(*) AS total_tesis FROM TESISMASTER_AI.TESIS;
SELECT table_name,constraint_name,status FROM all_constraints
WHERE owner='TESISMASTER_AI' AND constraint_type='R'
ORDER BY table_name,constraint_name;
SELECT COUNT(*) AS total_tesis_restauradas FROM TM_RESTORE_TEST.TESIS;
