function scr_snd_editor_mountain() {
	var _n = (global.modo_noche != 0)
	if (global.apariencia == 3 && global.estilo_3dw == 1)   // 3D World
	{
		if (_n) return snd_NSMBU_editor_volcano
		return snd_NSMBU_editor_sky
	}
	switch (global.apariencia)
	{
		case 0: if (_n) return snd_SMB_editor_volcano; else return snd_SMB_editor_mountain;
		case 1: if (_n) return snd_SMB3_editor_volcano; else return snd_SMB3_editor_mountain;
		case 2:
			if (!_n) return snd_editor_mountain;
			if (global.meteoritos == 1) return snd_editor_volcano; else return snd_editor_volcano_calm;
		case 3: if (_n) return snd_NSMBU_editor_volcano; else return snd_NSMBU_editor_mountain;
	}
}
