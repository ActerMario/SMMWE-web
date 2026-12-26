// Canciones de la 3.6.0. Con 3D World o Newer (que no tienen las suyas para este tema) siguen las de antes
function scr_snd_autumn() {
	var _n = (global.modo_noche != 0)
	if (global.apariencia == 3 && global.estilo_3dw != 0)
	{
		if (_n) return snd_NSMBU_music_overworld_night
		return snd_NSMBU_music_autumn
	}
	switch (global.apariencia)
	{
		case 0: if (_n) return snd_SMB_music_autumn_night; else return snd_SMB_music_autumn;
		case 1: if (_n) return snd_SMB3_music_autumn_night; else return snd_SMB3_music_autumn;
		case 2: if (_n) return snd_music_autumn_night; else return snd_music_autumn;
		case 3: if (_n) return snd_NSMBU_music_autumn_night; else return snd_NSMBU_music_autumn;
	}
}
