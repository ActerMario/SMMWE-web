if (menu_tapa(depth)) exit   // hay un menú abierto delante
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
global.autoguardado = (global.autoguardado + 1) mod 8
global.ag_t = current_time
aj_juego_guardar()
