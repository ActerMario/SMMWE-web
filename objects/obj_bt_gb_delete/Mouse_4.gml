if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (global.levelguardabot != "" && press == 1 && image_index == 0 && obj_guardabot.active == 1)
{
    snd3dw_play(snd_delete_level, 0, false)
    image_index = 1
    alarm[1] = 6
}

