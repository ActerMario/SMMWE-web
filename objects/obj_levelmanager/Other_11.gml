if (switchon == 0)
{
    switchon = 1
    alarm[1] = 1
    snd3dw_stop(scr_snd_switchsong())
    pswitch_music = snd3dw_play(scr_snd_switchsong(), 1, true)
    snd3dw_stop(scr_snd_starman())
    snd3dw_stop(snd_n64)
    snd3dw_stop(scr_music_link())
}
else if (pswitch_music != snd_SMB_music_ground)
    audio_sound_set_track_position(pswitch_music, 0)

