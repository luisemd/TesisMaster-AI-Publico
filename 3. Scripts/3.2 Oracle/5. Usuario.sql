-- Inspeccion de usuarios y roles; no modifica permisos.
-- Ejecutar desde Oracle_local con privilegios de administrador.
SELECT grantee, granted_role, default_role FROM dba_role_privs
WHERE grantee IN ('TM_ADMIN_USER','TM_OPERADOR_USER','TM_CONSULTA_USER')
ORDER BY grantee;
SELECT grantee,table_name,privilege FROM dba_tab_privs
WHERE owner='TESISMASTER_AI' AND grantee IN ('TM_ADMIN','TM_OPERADOR','TM_CONSULTA')
ORDER BY grantee,table_name,privilege;
