if (menu_tapa(depth)) exit   // hay un menú abierto delante
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
global.sombras = 1 - global.sombras
image_index = global.sombras
aj_juego_guardar()
