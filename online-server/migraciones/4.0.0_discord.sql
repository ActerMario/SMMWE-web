-- 4.0.0: vincular la cuenta con Discord (src/vinculos.js). status: 0 pendiente, 1 aceptada, 2 rechazada
CREATE TABLE IF NOT EXISTS discord_links (
  code       TEXT PRIMARY KEY,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  status     INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_discord_links_user ON discord_links (user_id, status);
