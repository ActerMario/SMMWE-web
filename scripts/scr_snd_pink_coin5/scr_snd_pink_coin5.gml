function scr_snd_pink_coin5()
{
if global.apariencia == 2
	snd3dw_play(snd_pink_coin5, 0, false)
else if global.apariencia == 3
	snd3dw_play(snd_NSMBU_pink_coin5, 0, false)
else
	snd3dw_play(snd_SMB_pink_coin5, 0, false)
}

