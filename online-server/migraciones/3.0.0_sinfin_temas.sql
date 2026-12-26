-- 3.0.0: temas de los puntos superados y nivel dejado a medias en Sin Fin (después de 3.0.0_kaizo_sinfin.sql)
ALTER TABLE endless_runs ADD COLUMN themes TEXT NOT NULL DEFAULT '';
ALTER TABLE endless_runs ADD COLUMN last TEXT NOT NULL DEFAULT '';
