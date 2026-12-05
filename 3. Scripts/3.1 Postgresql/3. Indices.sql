-- Indices de negocio adicionales, ya presentes en 2. Tablas.sql.
-- Idempotente para reproducir el proyecto.
CREATE INDEX IF NOT EXISTS idx_usuario_rol_universidad ON tesismaster_ai.usuarios (rol, universidad);
CREATE INDEX IF NOT EXISTS idx_tesis_asesor ON tesismaster_ai.tesis (asesor_id);
CREATE INDEX IF NOT EXISTS idx_avances_tesis_fecha ON tesismaster_ai.avances (tesis_id, fecha_entrega DESC);
CREATE INDEX IF NOT EXISTS idx_revision_avance ON tesismaster_ai.revisiones (avance_id);
CREATE INDEX IF NOT EXISTS idx_reuniones_tesis_fecha ON tesismaster_ai.reuniones (tesis_id, fecha_hora DESC);
CREATE INDEX IF NOT EXISTS idx_referencias_tesis ON tesismaster_ai.referencias (tesis_id);
-- Los 6 PK y 2 restricciones UNIQUE generan otros 8 indices automaticamente.
