if (inup > 0 && other.vspeed < 0 && bbox_bottom < (other.yprevious + 5) && vspeed >= 0)
{
    snd3dw_stop(scr_snd_kick())
    snd3dw_play(scr_snd_kick(), 0, false)
    event_user(0)
    with (instance_create(x, y, obj_score))
        event_user(0)
}

