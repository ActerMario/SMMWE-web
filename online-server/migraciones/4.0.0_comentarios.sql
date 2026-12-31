-- 4.0.0: comentarios en los niveles (como en SMM2) y estadísticas de la ficha del jugador
ALTER TABLE levels ADD COLUMN comments INTEGER NOT NULL DEFAULT 0;
-- 0: los comentarios se ven cuando quieras; 1: solo después de superar el nivel
ALTER TABLE levels ADD COLUMN comments_lock INTEGER NOT NULL DEFAULT 0;
-- type: 0 texto, 1 dibujo, 2 sello. x, y, zone: dónde estaba el jugador al escribirlo
CREATE TABLE IF NOT EXISTS level_comments (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  code       TEXT NOT NULL,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  type       INTEGER NOT NULL,
  body       TEXT NOT NULL,
  emotion    INTEGER NOT NULL DEFAULT 0,
  x          INTEGER NOT NULL DEFAULT 0,
  y          INTEGER NOT NULL DEFAULT 0,
  zone       INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_comments_code ON level_comments (code, id DESC);
CREATE INDEX IF NOT EXISTS idx_comments_user ON level_comments (user_id, created_at);
CREATE TABLE IF NOT EXISTS comment_reports (
  comment_id INTEGER NOT NULL,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (comment_id, user_id)
);
-- Partidas en compañía, intentos y vidas perdidas
CREATE TABLE IF NOT EXISTS user_stats (
  user_id   INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  vs_plays  INTEGER NOT NULL DEFAULT 0,
  vs_wins   INTEGER NOT NULL DEFAULT 0,
  rating    INTEGER NOT NULL DEFAULT 0,
  co_plays  INTEGER NOT NULL DEFAULT 0,
  co_clears INTEGER NOT NULL DEFAULT 0,
  tries     INTEGER NOT NULL DEFAULT 0,
  deaths    INTEGER NOT NULL DEFAULT 0
);
