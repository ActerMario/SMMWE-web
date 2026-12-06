if (menu_tapa(depth)) exit   // hay un menú abierto delante
audio_stop_sound(snd_aceptar)
audio_play_sound(snd_aceptar, 0, false)
global.unlock_fps = 1 - global.unlock_fps
game_set_speed((global.unlock_fps == 1) ? 9999 : 60, gamespeed_fps)
