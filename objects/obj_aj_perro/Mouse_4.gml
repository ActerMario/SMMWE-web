if (menu_tapa(depth)) exit   // hay un menú abierto delante
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
global.perro_deshace = 1 - global.perro_deshace
aj_juego_guardar()
