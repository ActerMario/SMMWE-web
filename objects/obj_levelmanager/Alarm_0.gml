if (!snd3dw_playing(levelmusic))
{
    if (musicdisabled == 0 && switchon == 0 && sound_effect == 0 && editor == 0 && (!instance_exists(obj_player_goal_parent)) && (!instance_exists(obj_deadmario)))
    {
        snd3dw_play(levelmusic, 1, true)
    }
}

