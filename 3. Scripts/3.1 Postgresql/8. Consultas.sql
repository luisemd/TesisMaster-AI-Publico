SELECT a.nombres, a.correo, COUNT(t.id) AS total_tesis
FROM tesismaster_ai.usuarios a JOIN tesismaster_ai.tesis t ON t.asesor_id=a.id
WHERE a.rol='asesor' GROUP BY a.id,a.nombres,a.correo ORDER BY total_tesis DESC,a.nombres LIMIT 10;
EXPLAIN (ANALYZE,BUFFERS)
SELECT a.nombres, a.correo, COUNT(t.id) AS total_tesis
FROM tesismaster_ai.usuarios a JOIN tesismaster_ai.tesis t ON t.asesor_id=a.id
WHERE a.rol='asesor' GROUP BY a.id,a.nombres,a.correo ORDER BY total_tesis DESC,a.nombres LIMIT 10;
