if (switchon == 1)
{
    switchon = 0
    pswitch_music = 0
    snd3dw_stop(scr_snd_switchsong())
    pwarning = 0
    if (instance_exists(obj_invincibility) && editor == 0)
    {
        if (obj_invincibility.alarm[0] > -1) && !snd3dw_playing(snd_n64)
        {
            obj_invincibility.alarm[2] = 2
            snd3dw_play(scr_snd_starman(), 99, true)
            snd3dw_stop(snd_n64)
            snd3dw_stop(scr_music_link())
        }
        else
            alarm[0] = 2
    }
    else
        alarm[0] = 2
}

