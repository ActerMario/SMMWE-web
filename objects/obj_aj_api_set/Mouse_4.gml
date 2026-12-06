if (menu_tapa(depth)) exit   // hay un menú abierto delante
audio_stop_sound(snd_aceptar)
audio_play_sound(snd_aceptar, 0, false)
peticion = get_string_async("New IP Address", global.api_url_manual)
