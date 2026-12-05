-- Ejecutar con SYSTEM desde Oracle_local / XEPDB1. Solo lectura.
SELECT grantee, granted_role, default_role FROM dba_role_privs
WHERE grantee IN ('TM_ADMIN_USER','TM_OPERADOR_USER','TM_CONSULTA_USER')
ORDER BY grantee;

SELECT grantee AS ROL, table_name AS TABLA, privilege AS PERMISO
FROM dba_tab_privs
WHERE owner='TESISMASTER_AI'
AND grantee IN ('TM_ADMIN','TM_OPERADOR','TM_CONSULTA')
ORDER BY grantee, table_name, privilege;

SELECT object_type, COUNT(*) AS TOTAL FROM dba_objects
WHERE owner='TESISMASTER_AI'
GROUP BY object_type ORDER BY object_type;

SELECT object_name, object_type, status FROM dba_objects
WHERE owner='TM_RESTORE_TEST' AND status <> 'VALID'
ORDER BY object_type, object_name;
