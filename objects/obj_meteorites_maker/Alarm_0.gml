if global.apariencia = 3
	snd3dw_play(snd_NSMBU_erupcion, 0, false)
else if (global.apariencia == 2)
	snd3dw_play(snd_erupcion, 0, false)
init_shake(2)
alarm[1] = 100