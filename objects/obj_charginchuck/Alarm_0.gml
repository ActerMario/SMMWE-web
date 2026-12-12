alarm[0] = 7
if (lookout == 1 && gravity == 0 && global.apariencia > 1)
{
    if (sprite_index == s_charginchuck_walk)
    {
        snd3dw_stop(scr_snd_bump())
        snd3dw_play(scr_snd_bump(), 0, false)
    }
}

