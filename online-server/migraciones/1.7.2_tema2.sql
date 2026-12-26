-- Tema de la zona secundaria de cada nivel (-1 = no tiene), para enseñar los dos en Niveles Mundiales
ALTER TABLE levels ADD COLUMN theme2 INTEGER NOT NULL DEFAULT -1;
