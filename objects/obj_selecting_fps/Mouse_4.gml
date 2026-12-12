if (menu_tapa(depth)) exit   // hay un menú abierto delante
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
if instance_exists(obj_persistent)
{
    if (global.showfps == 0)
        global.showfps = 1
    else
        global.showfps = 0
    image_index = global.showfps
}

