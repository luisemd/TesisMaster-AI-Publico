-- TesisMaster AI / Oracle, PDB XEPDB1 (confirma con: SELECT name FROM v$pdbs)
-- Verificacion de contexto. No crea una base nueva.
SELECT USER AS usuario, SYS_CONTEXT('USERENV','CON_NAME') AS contenedor FROM DUAL;
SELECT d.username, d.account_status FROM DBA_USERS d WHERE d.username IN ('TESISMASTER_AI','TM_RESTORE_TEST');
