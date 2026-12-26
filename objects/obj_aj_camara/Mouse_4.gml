if (menu_tapa(depth)) exit   // hay un menú abierto delante
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
global.camara_invertida = 1 - global.camara_invertida
aj_juego_guardar()
