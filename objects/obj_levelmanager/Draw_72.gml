// Justo antes de dibujar cada vista: el fondo, con la cámara de este mismo fotograma
if (!variable_instance_exists(id, "fondo_dibujando")) exit
fondo_dibujando = true
event_user(11)
fondo_dibujando = false
