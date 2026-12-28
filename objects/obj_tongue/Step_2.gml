if (instance_exists(obj_mario) && instance_exists(yo))
{
    if (yo.sprite_index == spr_yoshi_lick)
    {
        tongue1x = ((yo.x - 3) + (19 * yo.direct))
        tongue2x = ((t2 * yo.direct) + tongue1x)
        tongue3x = ((t3 * yo.direct) + tongue1x)
        tongue4x = ((t4 * yo.direct) + tongue1x)
    }
    else
    {
        tongue1x = ((yo.x - 3) + (13 * yo.direct))
        tongue2x = ((t2 * yo.direct) + tongue1x)
        tongue3x = ((t3 * yo.direct) + tongue1x)
        tongue4x = ((t4 * yo.direct) + tongue1x)
    }
    x = round(((t5 * yo.direct) + tongue1x))
    if (yo.locked == 2)
        y = (yo.y + 4)
    else
        y = (yo.y - 7)
    mj_lengua_paso()
    if (ready == 0)
    {
        if (t2 != 8)
            t2 += 4
        if (t3 != 16)
            t3 += 4
        if (t4 != 24)
            t4 += 4
        if (t5 != 32)
            t5 += 4
        else if (ready != 1)
        {
            ready = 1
            alarm[0] = 8
        }
    }
    else if (ready == 2)
    {
        if (t2 != 0)
            t2 -= 4
        if (t3 != 0)
            t3 -= 4
        if (t4 != 0)
            t4 -= 4
        if (t5 != 0)
            t5 -= 4
        else
        {
            yo.alarm[1] = 5
            mj_lengua_vuelve()   // multijugador: trae a otro jugador
            if hunger
            {
                if (powerup != noone)
                {
                    snd3dw_play(snd_yoshi_eat, 0, false)
                    yo.powerup = powerup
                    powerup = noone
                }
                else if (berry != noone)
                {
                    snd3dw_play(snd_yoshi_eat, 0, false)
                    yo.berry = berry
                    berry = noone
                }
                else if (yo.mouthholder == noone)
                {
                    snd3dw_play(snd_yoshi_eat, 0, false)
                    snd3dw_play(snd_coin, 0, false)
                    global.coins++
                }
            }
            instance_destroy()
        }
    }
}
else
{
    with (yo)
    {
        licking = 0
        locked = 0
    }
    instance_destroy()
}

