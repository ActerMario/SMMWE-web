function scr_snd_editor_ground() {
	if (global.apariencia == 3 && global.estilo_3dw != 0) return snd_NSMBU_editor_overworld   // 3D World y Newer
	switch (global.apariencia)
	{
		case 0: return snd_SMB_editor_overworld;
		case 1: return snd_SMB3_editor_overworld;
		case 2: return snd_editor_overworld;
		case 3: return snd_NSMBU_editor_overworld;
	}
}
