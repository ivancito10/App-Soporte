-- Agrega la columna comentario a las calificaciones de soporte sin borrar datos existentes
ALTER TABLE soporte.soporte_calificaciones
ADD COLUMN IF NOT EXISTS comentario TEXT NULL;
