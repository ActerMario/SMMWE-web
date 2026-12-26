-- Índices por jugador: sin ellos, cada "cuántos niveles ha jugado / superado X" leía la tabla entera y se
-- gastaba el límite diario gratuito de lecturas de D1 (5 millones de filas). No cambian ni borran datos.
CREATE INDEX IF NOT EXISTS idx_level_players_user ON level_players (user_id, code, created_at);
CREATE INDEX IF NOT EXISTS idx_level_clears_user  ON level_clears (user_id, code);
CREATE INDEX IF NOT EXISTS idx_level_votes_user   ON level_votes (user_id, code, vote);
CREATE INDEX IF NOT EXISTS idx_sessions_user      ON sessions (user_id, created_at);
