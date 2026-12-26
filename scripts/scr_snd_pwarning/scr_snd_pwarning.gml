function scr_snd_pwarning() {
	switch global.apariencia
	{
        case 0:
            return snd_SMB3_explode;
        case 1:
            return snd_SMB3_explode;
        case 3:
            return snd_NSMBU_switch;
        default:
            return snd_door_close;
	}




}

// Sonido al abrir la pausa (3.6.0: uno por estilo)
function scr_snd_pausa() {
	switch (global.apariencia)
	{
		case 0: return snd_SMB_pausa;
		case 1: return snd_SMB3_pausa;
		case 3: if (global.estilo_3dw == 0) return snd_NSMBU_pausa;
	}
	return snd_pausa;
}
