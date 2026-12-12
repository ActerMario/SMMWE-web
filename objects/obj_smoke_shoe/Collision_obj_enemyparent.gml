if (other.hardness < 99)
{
    snd3dw_stop(scr_snd_kick())
    snd3dw_play(scr_snd_kick(), 0, false)
    with (other.id)
        event_user(0)
}

