-- 4.0.0: Supermundos (uno publicado por jugador, como en SMM2) y Contrarrelojes Ninji
CREATE TABLE IF NOT EXISTS worlds (
  user_id    INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  code       TEXT NOT NULL UNIQUE,
  data       TEXT NOT NULL,
  theme      INTEGER NOT NULL DEFAULT 0,
  worlds     INTEGER NOT NULL DEFAULT 1,
  courses    INTEGER NOT NULL DEFAULT 0,
  plays      INTEGER NOT NULL DEFAULT 0,
  clears     INTEGER NOT NULL DEFAULT 0,
  likes      INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_worlds_created ON worlds (created_at DESC);
-- Quién ha jugado, superado y dado ¡Genial! a cada supermundo
CREATE TABLE IF NOT EXISTS world_players (
  code    TEXT NOT NULL,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  cleared INTEGER NOT NULL DEFAULT 0,
  liked   INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (code, user_id)
);
-- Un nivel cada semana (semanas contadas desde el lunes 5 de enero de 1970)
CREATE TABLE IF NOT EXISTS ninji_events (
  week INTEGER PRIMARY KEY,
  code TEXT NOT NULL
);
-- El mejor tiempo de cada jugador en cada evento, con su recorrido
CREATE TABLE IF NOT EXISTS ninji_runs (
  week       INTEGER NOT NULL,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  ms         INTEGER NOT NULL,
  ghost      TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (week, user_id)
);
CREATE INDEX IF NOT EXISTS idx_ninji_ms ON ninji_runs (week, ms);
