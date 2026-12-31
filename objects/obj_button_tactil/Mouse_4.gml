if (menu_tapa(depth)) exit
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
effect_hover = 0
instance_create_depth(0, 0, -12000, obj_tactil_ed)
