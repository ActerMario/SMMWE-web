function scr_snd_editor_beach() {
	if (global.apariencia == 3 && global.estilo_3dw == 1) return snd_NSMBU_editor_overworld   // 3D World
	switch (global.apariencia)
	{
		case 0: return snd_SMB_editor_beach;
		case 1: return snd_SMB3_editor_beach;
		case 2: return snd_editor_beach;
		case 3: return snd_NSMBU_editor_beach;
	}
}

function scr_snd_editor_autumn() {
	if (global.apariencia == 3 && global.estilo_3dw == 1) return snd_NSMBU_editor_forest   // 3D World
	switch (global.apariencia)
	{
		case 0: return snd_SMB_editor_autumn;
		case 1: return snd_SMB3_editor_autumn;
		case 2: return snd_editor_autumn;
		case 3: return snd_NSMBU_editor_autumn;
	}
}
