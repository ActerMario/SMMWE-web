event_inherited()
if (instance_exists(obj_mario) && held == 0 && ready2 == 1)
{
    if (image_index >= 2.7)
    {
        ready2 = 2
        if (global.apariencia == 3)
        {
            if (mj_k(global.saltar) || mj_k(global.saltar_spin))
                snd3dw_play(snd_NSMBU_spring_high, 0, false)
            else
            {
                snd3dw_stop(snd_NSMBU_spring)
                snd3dw_play(snd_NSMBU_spring, 0, false)
            }
        }
        else
        {
            snd3dw_stop(scr_snd_spring())
            snd3dw_play(scr_snd_spring(), 0, false)
        }
        with (mj_cual(true)) repeat (mj_cargar())
        {
            if (disablecontrols == 0)
            {
                jump_type = choose(1, 2, 3)
                event_user(1)
            }
            if (global.bg_level == "underwater" || (global.bg_level == "sky" && global.modo_noche == 1) || (instance_exists(obj_lava_water) && y > (obj_lava_water.y + 16)))
                vspeed = -3.625
            else
                vspeed = -5.225
        }
    }
    if (ready2 == 1)
    {
        var _sy = ((y + (image_index * 4)) - 31)
        with (mj_cual(true))
        {
            state = 0
            jumpnow = 0
            y = _sy
        }
    }
}

