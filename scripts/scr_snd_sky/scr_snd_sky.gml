function scr_snd_sky() {
	if (es_glitch()) return glitch_musica(false);
	    switch global.apariencia
	    {
	        case 0:
	            if (global.modo_noche == 0)
	                return snd_SMB_music_sky;
	            else
	                return snd_SMB_music_sky_night;
	            break
	        case 1:
	            if (global.modo_noche == 0)
	                return snd_SMB3_music_sky;
	            else
	                return snd_SMB3_music_sky_night;
	            break
	        case 2:
	            if (global.modo_noche == 0)
	                return (random(120) >= 119) ? snd_music_sky_easter : snd_music_sky;   // sorpresa de la 3.6.0
	            else
	                return snd_music_sky_night;
	            break
	        case 3:
	            if (global.modo_noche == 0)
	                return snd_NSMBU_music_sky;
	            else
	                return snd_NSMBU_music_sky_night;
	            break
	    }


}
