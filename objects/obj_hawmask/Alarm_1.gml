if (global.timer > 4)
{
    alarm[1] = 1
    score += 250
    global.timer -= 8
}
else if ((global.timer < 5) && (global.timer > 0))
{
    alarm[1] = 2
    score += 50
    global.timer--
}
if (ready2 == 0)
{
    if (global.timer > 0)
    {
        ready2 = 1
        snd3dw_play(snd_count, 0, false)
    }
    else
    {
        ready2 = 2
        snd3dw_play(snd_countend, 0, false)
    }
}
else if ((global.timer < 1) && (ready2 == 1))
{
    ready2 = 2
    snd3dw_play(snd_countend, 0, false)
}

