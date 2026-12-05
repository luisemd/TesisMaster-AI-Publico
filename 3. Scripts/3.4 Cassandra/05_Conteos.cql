USE tesismaster_ai_demo;
SELECT count(*) FROM usuarios_por_id; -- Esperado: 571
SELECT count(*) FROM tesis_por_id; -- Esperado: 500
SELECT count(*) FROM tesis_por_tesista; -- Esperado: 500
SELECT count(*) FROM tesis_por_asesor; -- Esperado: 500
SELECT count(*) FROM usuarios_por_universidad; -- Esperado: 571
SELECT count(*) FROM avances_por_tesis; -- Esperado: 860
SELECT count(*) FROM revisiones_por_avance; -- Esperado: 800
SELECT count(*) FROM reuniones_por_tesis; -- Esperado: 600
SELECT count(*) FROM referencias_por_tesis; -- Esperado: 1500
