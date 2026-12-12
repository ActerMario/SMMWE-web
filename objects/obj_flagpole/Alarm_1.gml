if (global.timer <= 0)
    global.timer = 0
else
{
    if (global.timer > 4)
    {
        alarm[1] = 1
        score += 250
        global.timer -= 8
    }
    else if (global.timer < 5 && global.timer > 0)
    {
        alarm[1] = 2
        score += 50
        global.timer--
    }
    if (ready3 == 0)
    {
        if (global.timer > 0)
        {
            ready3 = 1
            snd3dw_play(count[apariencia], 0, true)
        }
        else
        {
            ready3 = 2
			if apariencia == 3
				snd3dw_play(count_end[apariencia], 0, false)
			else
				snd3dw_stop(count[apariencia])
        }
    }
    else if (global.timer < 1 && ready3 == 1)
    {
        ready3 = 2
		if apariencia == 3{
		snd3dw_stop(snd_NSMBU_count)
        snd3dw_play(count_end[apariencia], 0, false)
		}
		else
			snd3dw_stop(count[apariencia])
    }
}

