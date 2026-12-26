mj_cargar()
if (isswim == 0 && state == 1 && isduck == 0 && skidnow == 0)
{
    if (pmeter > 6)
        var steps_sound = 9
    else if (abs(hspeed) <= 1)
        steps_sound = 16
    else if (abs(hspeed) <= 1.6)
        steps_sound = 12
    else if (abs(hspeed) > 1.6)
        steps_sound = 12
    if (steps_count > 0)
    {
        steps_count--
        exit
    }
    if ((global.powerup == -38 && !martillo_3dw()))
    {
        if (step_inter == 0)
            snd3dw_play(snd_NSMBU_step_penguin1, 0, false)
        else
            snd3dw_play(snd_NSMBU_step_penguin2, 0, false)
    }
    else
    {
        scr_step_sounds(paso_material(bbox_left, bbox_bottom, bbox_right), step_inter)
    }
    if (step_inter == 0)
        step_inter = 1
    else
        step_inter = 0
    steps_count = steps_sound
}
else
{
    steps_count = 0
    step_inter = 0
}


