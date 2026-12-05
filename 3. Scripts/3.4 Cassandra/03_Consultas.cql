USE tesismaster_ai_demo;

-- ¿Qué tesis tiene asignadas un asesor y en qué estado están?
-- De la partición devuelta, considera activas las de estado registrado, en_desarrollo o en_revision.
-- 8 tesis activas esperadas para este asesor en el respaldo.
SELECT tesis_id, titulo, estado FROM tesis_por_asesor WHERE asesor_id = '6af9264928c39fbccc2f2d94';

-- ¿Qué referencias bibliográficas tiene una tesis? Se esperan 3 filas.
SELECT tipo_fuente, titulo, anio, referencia_apa
FROM referencias_por_tesis WHERE tesis_id = '6af906a168138addd34a931e';

-- ¿Cuándo se revisó un avance y qué decidió el asesor? Se espera 1 fila.
SELECT fecha_revision, decision, observaciones
FROM revisiones_por_avance WHERE avance_id = '6af9110968138addd34a9339' LIMIT 10;
