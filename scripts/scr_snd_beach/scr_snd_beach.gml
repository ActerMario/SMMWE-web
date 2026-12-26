// Canciones de la 3.6.0. Con 3D World o Newer (que no tienen las suyas para este tema) siguen las de antes
function scr_snd_beach() {
	var _n = (global.modo_noche != 0)
	if (global.apariencia == 3 && global.estilo_3dw != 0)
	{
		if (_n) return snd_NSMBU_music_overworld_night
		return snd_NSMBU_music_beach
	}
	switch (global.apariencia)
	{
		case 0: if (_n) return snd_SMB_music_beach_night; else return snd_SMB_music_beach;
		case 1: if (_n) return snd_SMB3_music_beach_night; else return snd_SMB3_music_beach;
		case 2: if (_n) return snd_music_beach_night; else return snd_music_beach;
		case 3: if (_n) return snd_NSMBU_music_beach_night; else return snd_NSMBU_music_beach;
	}
}
