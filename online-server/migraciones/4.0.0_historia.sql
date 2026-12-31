-- 4.0.0: la partida del Modo Historia, en la cuenta
CREATE TABLE IF NOT EXISTS story_runs (
  user_id    INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  m          INTEGER NOT NULL DEFAULT 0,
  h          TEXT NOT NULL DEFAULT '',
  p          TEXT NOT NULL DEFAULT '',
  fin        INTEGER NOT NULL DEFAULT 0,
  seen       INTEGER NOT NULL DEFAULT 0,
  updated_at INTEGER NOT NULL
);
