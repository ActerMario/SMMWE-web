if (wings == 0)
{
    snd3dw_play(snd_agregar_wings, 0, false)
    wings = 1
}
else
{
    snd3dw_play(snd_remove_wings, 0, false)
    with (instance_create((x + wings_x), ((y - wings_y) + 16), obj_wings_dead))
        direct = -1
    wings = 0
}

