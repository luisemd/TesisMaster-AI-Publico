-- Cantidad de tesis por universidad (consulta de negocio).
SELECT u.universidad,COUNT(t.id) AS total_tesis
FROM TESISMASTER_AI.USUARIOS u
JOIN TESISMASTER_AI.TESIS t ON t.tesista_id=u.id
WHERE u.rol='tesista'
GROUP BY u.universidad ORDER BY u.universidad;
-- Asesores con mas tesis.
SELECT u.nombres,u.apellidos,COUNT(t.id) AS total_tesis
FROM TESISMASTER_AI.USUARIOS u
JOIN TESISMASTER_AI.TESIS t ON t.asesor_id=u.id
WHERE u.rol='asesor'
GROUP BY u.id,u.nombres,u.apellidos
ORDER BY total_tesis DESC,u.nombres FETCH FIRST 10 ROWS ONLY;
