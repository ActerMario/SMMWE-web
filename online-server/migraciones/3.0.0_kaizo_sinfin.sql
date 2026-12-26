-- 3.0.0 (novedades de la 3.6.0): niveles Kaizo y partidas del Desafío de Mario Sin Fin guardadas en la cuenta
ALTER TABLE levels ADD COLUMN kaizo INTEGER NOT NULL DEFAULT 0;
CREATE TABLE IF NOT EXISTS endless_runs (
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  stars      INTEGER NOT NULL,
  lives      INTEGER NOT NULL DEFAULT 0,
  cleared    INTEGER NOT NULL DEFAULT 0,
  node       INTEGER NOT NULL DEFAULT 0,
  played     TEXT NOT NULL DEFAULT '',
  skipped    INTEGER NOT NULL DEFAULT 0,
  lost       INTEGER NOT NULL DEFAULT 0,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (user_id, stars)
);
