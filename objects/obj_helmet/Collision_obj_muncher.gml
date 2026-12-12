if (other.bbox_bottom < ((bbox_top - vvelocidad) + 5) && other.vspeed >= 0)
{
    snd3dw_stop(snd_helmet)
    snd3dw_play(snd_helmet, 0, false)
    with (instance_create(x, y, obj_smoke))
        sprite_index = spr_starhelmet
    if (vvelocidad >= 0)
        other.vspeed = -2
    else
        other.vspeed = (vvelocidad + -2)
}

