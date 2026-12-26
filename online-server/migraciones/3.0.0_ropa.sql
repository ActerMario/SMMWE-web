-- 3.0.0: el "al jugar" de la ropa del personaje se guarda en la cuenta (0 no, 1 sí, -1 nunca elegido)
ALTER TABLE users ADD COLUMN skin_play INTEGER NOT NULL DEFAULT -1;
