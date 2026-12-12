if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (global.levelguardabot != "" && press == 1 && image_index == 0 && obj_guardabot.active == 1)
{
    image_index = 1
    c_button = make_colour_rgb(253, 203, 0)
    snd3dw_stop(snd_guardabot)
    snd3dw_play(snd_inventory, 0, false)
    alarm[1] = 6
}

