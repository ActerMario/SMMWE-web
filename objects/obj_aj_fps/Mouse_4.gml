if (menu_tapa(depth)) exit   // hay un menú abierto delante
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
global.unlock_fps = 1 - global.unlock_fps
game_set_speed((global.unlock_fps == 1) ? 9999 : 60, gamespeed_fps)
if (IS_WEB) web_fps_libre(global.unlock_fps)
