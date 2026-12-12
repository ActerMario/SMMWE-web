if (enemy_dead == 1)
{
    snd3dw_play(scr_snd_kick(), 0, false)
    with (other.id)
        event_user(0)
}

