x = 64
y = 48
ready = 2
alarm[4] = 200
motion_set(270, 3)
if (global.apariencia == 3)
{
    if (global.modo_noche == 0)
        snd3dw_play(snd_NSMBU_angrysun, 0, false)
    else
        snd3dw_play(snd_NSMBU_happymoon, 0, false)
}

