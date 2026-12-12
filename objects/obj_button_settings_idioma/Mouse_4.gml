if (menu_tapa(depth)) exit   // hay un menú abierto delante
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
if (global.idioma = 0)
	global.idioma = 1
else if (global.idioma = 1)
	global.idioma = 2
else if (global.idioma = 2)
	global.idioma = 3
else if (global.idioma = 3)
	global.idioma = 4
else 
	global.idioma = 0


