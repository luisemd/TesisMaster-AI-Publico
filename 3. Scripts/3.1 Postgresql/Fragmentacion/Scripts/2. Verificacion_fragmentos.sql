SELECT tableoid::regclass AS particion, COUNT(*) AS tesis
FROM tesismaster_ai.tesis_fragmentadas GROUP BY tableoid ORDER BY particion;
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, titulo, universidad FROM tesismaster_ai.tesis_fragmentadas
WHERE universidad='Universidad Tecnologica del Peru';
SELECT (SELECT COUNT(*) FROM tesismaster_ai.tesis) AS originales,
       (SELECT COUNT(*) FROM tesismaster_ai.tesis_fragmentadas) AS fragmentadas,
       (SELECT COUNT(*) FROM tesismaster_ai.tesis_fragmentadas f JOIN tesismaster_ai.tesis t ON f.id=t.id) AS ids_coincidentes;
