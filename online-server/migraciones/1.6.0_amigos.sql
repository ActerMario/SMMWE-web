-- Amigos (pareja ordenada: user_a < user_b; status 0 = solicitud pendiente, 1 = amigos)
CREATE TABLE IF NOT EXISTS friends (
  user_a       INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  user_b       INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  status       INTEGER NOT NULL DEFAULT 0,
  requested_by INTEGER NOT NULL,
  created_at   INTEGER NOT NULL,
  PRIMARY KEY (user_a, user_b)
);
CREATE INDEX IF NOT EXISTS idx_friends_b ON friends (user_b);
-- Notificaciones: solicitud, aceptada, nivel_nuevo (un amigo subió un nivel), superado (un amigo superó tu nivel)
CREATE TABLE IF NOT EXISTS notifications (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  type       TEXT NOT NULL,
  from_id    INTEGER NOT NULL DEFAULT 0,
  code       TEXT NOT NULL DEFAULT '',
  created_at INTEGER NOT NULL,
  seen       INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications (user_id, id);
-- Chat entre amigos
CREATE TABLE IF NOT EXISTS chat (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  from_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  to_id      INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  text       TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  seen       INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_chat_par ON chat (from_id, to_id, id);
CREATE INDEX IF NOT EXISTS idx_chat_to ON chat (to_id, seen);
