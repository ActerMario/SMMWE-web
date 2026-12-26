function scr_snd_mountain() {
	switch global.apariencia
	{
	    case 0:
	        if (global.modo_noche == 0)
	            return snd_SMB_music_mountain;
	        else
	            return snd_SMB_music_volcano;
	        break
	    case 1:
	        if (global.modo_noche == 0)
	            return snd_SMB3_music_mountain;
	        else
	            return snd_SMB3_music_volcano;
	        break
	    case 2:
	        if (global.modo_noche == 0)
	            return snd_music_mountain;
	        else
	            return (global.meteoritos == 1) ? snd_music_volcano : snd_music_volcano_calm;
	        break
	    case 3:
	        if (global.modo_noche == 0)
	            return (global.estilo_3dw == 0 && random(120) >= 119) ? snd_NSMBU_music_mountain_easter : snd_NSMBU_music_mountain;   // sorpresa de la 3.6.0: 1 de cada 120
	        else
	            return snd_NSMBU_music_volcano;
	        break
	}




}
