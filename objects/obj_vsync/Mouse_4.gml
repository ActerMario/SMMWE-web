if (menu_tapa(depth)) exit   // hay un menú abierto delante
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
if instance_exists(obj_persistent)
{
    if (global.vsync == 0)
        global.vsync = 1
    else
        global.vsync = 0
	with obj_persistent
		alarm[11] = 1
    image_index = global.vsync
}

