-- 3.0.0: récord de tiempo de cada nivel (como en la 3.6.0): milisegundos (0 = nadie todavía) y quién lo tiene
ALTER TABLE levels ADD COLUMN record_ms INTEGER NOT NULL DEFAULT 0;
ALTER TABLE levels ADD COLUMN record_user INTEGER NOT NULL DEFAULT 0;
-- Para la clasificación Kaizo sin leer todos los niveles
CREATE INDEX IF NOT EXISTS idx_levels_kaizo ON levels (kaizo, record_user);
