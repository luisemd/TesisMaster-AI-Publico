-- Consultas analíticas TesisMaster AI (Hive). Solo usan las vistas tipadas de 02_tablas_hive.hql.
USE tesismaster_hdfs;

-- C1. Tesis por universidad (la del tesista). Fragmentación por universidad: 5 fragmentos de 100.
SELECT un.sigla, un.nombre, COUNT(*) AS tesis
FROM v_tesis t
JOIN v_usuarios u  ON u.id = t.tesista_id
JOIN v_universidades un ON un.nombre = u.universidad
GROUP BY un.sigla, un.nombre
ORDER BY un.sigla;

-- C2. Avances por estado y universidad, con porcentaje de aprobación.
SELECT un.sigla,
       COUNT(*) AS avances,
       SUM(CASE WHEN a.estado = 'aprobado'  THEN 1 ELSE 0 END) AS aprobados,
       SUM(CASE WHEN a.estado = 'observado' THEN 1 ELSE 0 END) AS observados,
       SUM(CASE WHEN a.estado = 'pendiente' THEN 1 ELSE 0 END) AS pendientes,
       ROUND(100.0 * SUM(CASE WHEN a.estado = 'aprobado' THEN 1 ELSE 0 END) / COUNT(*), 2) AS pct_aprobado
FROM v_avances a
JOIN v_tesis t  ON t.id = a.tesis_id
JOIN v_usuarios u ON u.id = t.tesista_id
JOIN v_universidades un ON un.nombre = u.universidad
GROUP BY un.sigla
ORDER BY un.sigla;

-- C3. Los 10 asesores con más revisiones y su tasa de aprobación.
SELECT s.id AS asesor_id, s.nombres, s.apellidos,
       COUNT(*) AS revisiones,
       SUM(CASE WHEN r.decision = 'aprobado' THEN 1 ELSE 0 END) AS aprobadas,
       ROUND(100.0 * SUM(CASE WHEN r.decision = 'aprobado' THEN 1 ELSE 0 END) / COUNT(*), 2) AS tasa_aprobacion
FROM v_revisiones r
JOIN v_usuarios s ON s.id = r.asesor_id
GROUP BY s.id, s.nombres, s.apellidos
ORDER BY revisiones DESC, tasa_aprobacion DESC, s.id
LIMIT 10;

-- C4. Referencias por año de publicación.
SELECT anio, COUNT(*) AS referencias, COUNT(DISTINCT tesis_id) AS tesis_distintas
FROM v_referencias
GROUP BY anio
ORDER BY anio;

-- C5. Iteraciones de entrega: cuántos avances llegan a la versión 1, 2 y 3 y cómo terminan.
SELECT numero_version,
       COUNT(*) AS avances,
       SUM(CASE WHEN estado = 'aprobado'  THEN 1 ELSE 0 END) AS aprobados,
       SUM(CASE WHEN estado = 'observado' THEN 1 ELSE 0 END) AS observados,
       SUM(CASE WHEN estado = 'pendiente' THEN 1 ELSE 0 END) AS pendientes
FROM v_avances
GROUP BY numero_version
ORDER BY numero_version;

-- C6. Avances pendientes: aún sin ninguna revisión del asesor.
SELECT COUNT(*) AS avances_sin_revision
FROM v_avances a
LEFT JOIN v_revisiones r ON r.avance_id = a.id
WHERE r.id IS NULL;

-- C7. Reuniones por modalidad y universidad.
SELECT un.sigla, m.modalidad, COUNT(*) AS reuniones
FROM v_reuniones m
JOIN v_tesis t  ON t.id = m.tesis_id
JOIN v_usuarios u ON u.id = t.tesista_id
JOIN v_universidades un ON un.nombre = u.universidad
GROUP BY un.sigla, m.modalidad
ORDER BY un.sigla, m.modalidad;
