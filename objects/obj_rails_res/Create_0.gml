event_inherited()
// Casilla de raíl (scr_rieles): sin sprite ni máscara, para poder poner cosas encima
sprite_index = -1
mask_index = -1
depth = 275    // detrás de bloques y enemigos, delante de la decoración (299 en el editor, 280 jugando)
riel_fl_pulsada = false
// direct_t: barrera on/off (0 nada, 1 roja, 2 azul, 3 verde, 4 rosa); rotacion: hacia dónde
// arranca lo que se pone encima (0 la primera salida, 1-8 elegida con la flecha)
riel_registrar(riel_mapa(false))
