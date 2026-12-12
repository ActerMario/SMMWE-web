if (global.timer <= 0)
    global.timer = 0
else
{
    if (global.timer > 4)
    {
        alarm[0] = 1
        score += 250
        global.timer -= 8
    }
    else if (global.timer < 5 && global.timer > 0)
    {
        alarm[0] = 2
        score += 50
        global.timer--
    }
    if (ready3 == 0)
    {
        if (global.timer > 0)
        {
            ready3 = 1
            snd3dw_play(snd_count, 0, false)
        }
        else
        {
            ready3 = 2
            snd3dw_stop(snd_count)
            snd3dw_play(snd_countend, 0, false)
        }
    }
    else if (global.timer < 1 && ready3 == 1)
    {
        ready3 = 2
        snd3dw_stop(snd_count)
        snd3dw_play(snd_countend, 0, false)
    }
}

