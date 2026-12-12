if (other.bbox_bottom < ((bbox_top - vvelocidad) + 8) && other.vspeed >= 0)
{
    snd3dw_stop(snd_helmet)
    snd3dw_play(snd_helmet, 0, false)
    with (instance_create(x, y, obj_smoke))
        sprite_index = spr_starhelmet
    with (other.id)
        event_user(5)
}

