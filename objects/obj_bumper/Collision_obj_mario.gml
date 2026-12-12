mj_ctx_otro()
if (ready == 0)
{
    if (global.apariencia < 2)
        snd3dw_play(snd_SMB3_bumper1, 0, false)
    else if (global.apariencia == 2)
        snd3dw_play(snd_bumper1, 0, false)
    else if (global.apariencia == 3)
        snd3dw_play(snd_NSMBU_bumper1, 0, false)
    ready = 1
}
other.hspeed = lengthdir_x(3, point_direction(x, y, other.x, (other.y + 16)))
if ((other.y + 16) < (y - 12))
{
    with (other.id)
        event_user(1)
    if (mj_k(global.saltar) || mj_k(global.saltar_spin))
    {
        if (global.apariencia < 2)
        {
            snd3dw_stop(snd_SMB3_bumper1)
            snd3dw_play(snd_SMB3_bumper2, 0, false)
        }
        else if (global.apariencia == 2)
        {
            snd3dw_stop(snd_bumper1)
            snd3dw_play(snd_bumper2, 0, false)
        }
        else if (global.apariencia == 3)
        {
            snd3dw_stop(snd_NSMBU_bumper1)
            snd3dw_play(snd_NSMBU_bumper2, 0, false)
        }
    }
    if (global.bg_level == "underwater" || (global.bg_level == "sky" && global.modo_noche == 1))
        other.vspeed = -2.125
    else
        other.vspeed = -5
}
else if (global.bg_level == "underwater" || (global.bg_level == "sky" && global.modo_noche == 1))
    other.vspeed = 1.125
else
    other.vspeed = 3.125

