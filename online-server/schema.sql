-- Esquema de la base de datos D1 del online de OpenWE
CREATE TABLE IF NOT EXISTS users (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  username   TEXT NOT NULL UNIQUE COLLATE NOCASE,
  pass_hash  TEXT NOT NULL,
  salt       TEXT NOT NULL,
  created_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS sessions (
  token      TEXT PRIMARY KEY,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  created_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS levels (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  code        TEXT NOT NULL UNIQUE,
  user_id     INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name        TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  style       INTEGER NOT NULL DEFAULT 0,
  theme       INTEGER NOT NULL DEFAULT 0,
  tag1        INTEGER NOT NULL DEFAULT -1,
  tag2        INTEGER NOT NULL DEFAULT -1,
  data        TEXT NOT NULL,
  plays       INTEGER NOT NULL DEFAULT 0,
  created_at  INTEGER NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_levels_created ON levels(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_levels_plays   ON levels(plays DESC);
CREATE INDEX IF NOT EXISTS idx_levels_user    ON levels(user_id);

-- Jugadores distintos que han jugado cada nivel (levels.plays es su recuento)
CREATE TABLE IF NOT EXISTS level_players (
  code       TEXT NOT NULL,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (code, user_id)
);

-- Votos ¡Genial! (1) / ¡Así no! (-1); levels.likes y levels.boos son sus recuentos
ALTER TABLE levels ADD COLUMN likes INTEGER NOT NULL DEFAULT 0;
ALTER TABLE levels ADD COLUMN boos  INTEGER NOT NULL DEFAULT 0;
CREATE TABLE IF NOT EXISTS level_votes (
  code       TEXT NOT NULL,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  vote       INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (code, user_id)
);

-- Reportes de niveles (motivo 0-3), uno por jugador y nivel
CREATE TABLE IF NOT EXISTS level_reports (
  code       TEXT NOT NULL,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  reason     INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (code, user_id)
);

-- Desafío de Mario Sin Fin: quién superó cada nivel (levels.clears) y mejores récords por dificultad
ALTER TABLE levels ADD COLUMN clears INTEGER NOT NULL DEFAULT 0;
CREATE TABLE IF NOT EXISTS level_clears (
  code       TEXT NOT NULL,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (code, user_id)
);
CREATE TABLE IF NOT EXISTS endless_records (
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  stars      INTEGER NOT NULL,
  best       INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (user_id, stars)
);

-- Idioma del juego de quien publicó el nivel (0 español, 1 inglés, 2 portugués, 3 italiano, 4 chino; -1 desconocido)
ALTER TABLE levels ADD COLUMN lang INTEGER NOT NULL DEFAULT -1;

-- Administración: cuentas de administrador, cuentas bloqueadas y niveles prometedores (estrella)
ALTER TABLE users ADD COLUMN is_admin INTEGER NOT NULL DEFAULT 0;
ALTER TABLE users ADD COLUMN banned   INTEGER NOT NULL DEFAULT 0;
ALTER TABLE levels ADD COLUMN promising INTEGER NOT NULL DEFAULT 0;

-- Personaje elegido en el juego (0 Mario, 1 Luigi, 2 Toad, 3 Toadette)
ALTER TABLE users ADD COLUMN character INTEGER NOT NULL DEFAULT 0;

-- Intentos fallidos de inicio de sesión (clave: resumen de conexión + usuario)
CREATE TABLE IF NOT EXISTS login_attempts (
  key          TEXT PRIMARY KEY,
  fails        INTEGER NOT NULL DEFAULT 0,
  locked_until INTEGER NOT NULL DEFAULT 0,
  updated_at   INTEGER NOT NULL
);

-- Cosas bloqueadas a cada cuenta por un administrador (claves de src/bloqueos.js separadas por comas)
ALTER TABLE users ADD COLUMN blocks TEXT NOT NULL DEFAULT '';

-- Última actividad (el panel /admin muestra quién está jugando ahora)
ALTER TABLE users ADD COLUMN last_seen INTEGER NOT NULL DEFAULT 0;

-- En qué menú del juego está cada cuenta (lo manda el juego con el aviso de "sigo conectado")
ALTER TABLE users ADD COLUMN menu TEXT NOT NULL DEFAULT '';

-- Mensajes de un administrador a una cuenta: le salen arriba en la pantalla al recibir el aviso
CREATE TABLE IF NOT EXISTS admin_mensajes (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id    INTEGER NOT NULL,
  de         TEXT NOT NULL,
  texto      TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  entregado  INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_admin_mensajes_user ON admin_mensajes (user_id, entregado);

-- Ropa del personaje de cada jugador (pantalla del creador de Niveles Mundiales)
ALTER TABLE users ADD COLUMN outfit TEXT NOT NULL DEFAULT '';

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
