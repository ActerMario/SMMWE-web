if (other.hardness < 99 && other.visible == true && (bbox_bottom - vspeed) < other.bbox_top)
{
    snd3dw_play(scr_snd_kick(), 0, false)
    snd3dw_stop(scr_snd_kick())
    with (other.id)
        event_user(0)
}

