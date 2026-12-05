-- TesisMaster AI / Oracle: crea el esquema propietario, los 3 roles y las 3 cuentas de prueba.
-- Ejecutar UNA vez con SYSTEM (o SYS) en la PDB de tu instalación (XEPDB1), ANTES de "2. Tablas.sql".
-- Las contraseñas se piden al ejecutar (SQL Developer: Ejecutar como script, F5). No se guardan en el archivo.
-- Script reconstruido a partir de los GRANT del DDL original y de 5. Usuario.sql; no se pudo ejecutar en este entorno,
-- pruébalo primero en una instancia de prueba.
ACCEPT pwd_owner PROMPT 'Contraseña de TESISMASTER_AI: ' HIDE
ACCEPT pwd_user  PROMPT 'Contraseña de las cuentas TM_*_USER: ' HIDE

CREATE USER TESISMASTER_AI IDENTIFIED BY "&pwd_owner" DEFAULT TABLESPACE USERS QUOTA UNLIMITED ON USERS;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE PROCEDURE, CREATE SEQUENCE, CREATE TYPE TO TESISMASTER_AI;

CREATE ROLE TM_ADMIN;
CREATE ROLE TM_OPERADOR;
CREATE ROLE TM_CONSULTA;
GRANT CREATE SESSION TO TM_ADMIN, TM_OPERADOR, TM_CONSULTA;

CREATE USER TM_ADMIN_USER    IDENTIFIED BY "&pwd_user";
CREATE USER TM_OPERADOR_USER IDENTIFIED BY "&pwd_user";
CREATE USER TM_CONSULTA_USER IDENTIFIED BY "&pwd_user";
GRANT TM_ADMIN    TO TM_ADMIN_USER;
GRANT TM_OPERADOR TO TM_OPERADOR_USER;
GRANT TM_CONSULTA TO TM_CONSULTA_USER;

-- Los permisos sobre tablas y vistas se otorgan con "10. Grants_Exportados.sql" cuando las tablas ya existen.
