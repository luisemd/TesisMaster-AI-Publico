-- Probados sobre PostgreSQL 18.6, 30/11/2026.
CREATE OR REPLACE FUNCTION tesismaster_ai.contar_tesis_asesor(p_asesor_id text)
RETURNS bigint LANGUAGE sql STABLE AS $$
    SELECT COUNT(*) FROM tesismaster_ai.tesis WHERE asesor_id = p_asesor_id;
$$;
CREATE OR REPLACE PROCEDURE tesismaster_ai.resumen_datos()
LANGUAGE plpgsql AS $$
DECLARE v_usuarios bigint; v_tesis bigint; v_avances bigint; v_revisiones bigint; v_reuniones bigint; v_referencias bigint;
BEGIN
 SELECT COUNT(*) INTO v_usuarios FROM tesismaster_ai.usuarios;
 SELECT COUNT(*) INTO v_tesis FROM tesismaster_ai.tesis;
 SELECT COUNT(*) INTO v_avances FROM tesismaster_ai.avances;
 SELECT COUNT(*) INTO v_revisiones FROM tesismaster_ai.revisiones;
 SELECT COUNT(*) INTO v_reuniones FROM tesismaster_ai.reuniones;
 SELECT COUNT(*) INTO v_referencias FROM tesismaster_ai.referencias;
 RAISE NOTICE 'Usuarios: %', v_usuarios;
 RAISE NOTICE 'Tesis: %', v_tesis;
 RAISE NOTICE 'Avances: %', v_avances;
 RAISE NOTICE 'Revisiones: %', v_revisiones;
 RAISE NOTICE 'Reuniones: %', v_reuniones;
 RAISE NOTICE 'Referencias: %', v_referencias;
 RAISE NOTICE 'TOTAL: %', v_usuarios+v_tesis+v_avances+v_revisiones+v_reuniones+v_referencias;
END; $$;
-- Validar con: CALL tesismaster_ai.resumen_datos();
