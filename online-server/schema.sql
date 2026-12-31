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
-- "Al jugar" (usar esa ropa en los niveles): 0 no, 1 sí, -1 nunca elegido
ALTER TABLE users ADD COLUMN skin_play INTEGER NOT NULL DEFAULT -1;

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

-- Tema de la zona secundaria de cada nivel (-1 = no tiene), para enseñar los dos en Niveles Mundiales
ALTER TABLE levels ADD COLUMN theme2 INTEGER NOT NULL DEFAULT -1;

-- Índices por jugador: sin ellos, cada "cuántos niveles ha jugado / superado X" leía la tabla entera y se
-- gastaba el límite diario gratuito de lecturas de D1 (5 millones de filas). No cambian ni borran datos.
CREATE INDEX IF NOT EXISTS idx_level_players_user ON level_players (user_id, code, created_at);
CREATE INDEX IF NOT EXISTS idx_level_clears_user  ON level_clears (user_id, code);
CREATE INDEX IF NOT EXISTS idx_level_votes_user   ON level_votes (user_id, code, vote);
CREATE INDEX IF NOT EXISTS idx_sessions_user      ON sessions (user_id, created_at);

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
  themes     TEXT NOT NULL DEFAULT '',
  last       TEXT NOT NULL DEFAULT '',
  PRIMARY KEY (user_id, stars)
);

-- 3.0.0: récord de tiempo de cada nivel (como en la 3.6.0): milisegundos (0 = nadie todavía) y quién lo tiene
ALTER TABLE levels ADD COLUMN record_ms INTEGER NOT NULL DEFAULT 0;
ALTER TABLE levels ADD COLUMN record_user INTEGER NOT NULL DEFAULT 0;
-- Para la clasificación Kaizo sin leer todos los niveles
CREATE INDEX IF NOT EXISTS idx_levels_kaizo ON levels (kaizo, record_user);

-- 4.0.0: vincular la cuenta con Discord (src/vinculos.js). status: 0 pendiente, 1 aceptada, 2 rechazada
CREATE TABLE IF NOT EXISTS discord_links (
  code       TEXT PRIMARY KEY,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  status     INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_discord_links_user ON discord_links (user_id, status);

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
