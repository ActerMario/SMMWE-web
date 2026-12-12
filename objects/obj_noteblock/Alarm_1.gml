vspeed = 0
y = ystart
event_user(downwards)
if (ready2 == 1 && instance_exists(obj_mario) && place_meeting(x, (y - 16), obj_mario))
{
    ready2 = 0
    with (mj_cual(true)) repeat (mj_cargar())
    {
        snd3dw_stop(other.sound_block)
        snd3dw_play(other.sound_block, 0, false)
        vspeed = (-(5 - (2 * isswim)))
        y--
        state = 2
        helice_fly = 0
        if mj_k(global.saltar)
            jumpnow = 1
        else if (mj_k(global.saltar_spin) && holding == 0 && global.apariencia > 1)
        {
            if (global.apariencia == 3)
            {
                snd3dw_stop(snd_NSMBU_spinjump)
                snd3dw_play(snd_NSMBU_spinjump, 0, false)
            }
            else
            {
                snd3dw_stop(snd_spin)
                snd3dw_play(snd_spin, 0, false)
            }
            stompstyle = 1
        }
        else
            jumpnow = 2
    }
}
ready2 = 0
alarm[4] = 2

