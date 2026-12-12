vspeed = 0
y = ystart
if (ready2 == 1 && instance_exists(obj_mario) && place_meeting(x, (y - 16), obj_mario))
{
    ready2 = 0
    with (mj_cual(true)) repeat (mj_cargar())
    {
        snd3dw_stop(other.sound_block)
        snd3dw_play(other.sound_block, 0, false)
        if (isswim == 1)
            vspeed = -3
        else
            vspeed = -5
        y--
        state = 2
        helice_fly = 0
        if mj_k(global.saltar)
            jumpnow = 1
        else if (mj_k(global.saltar_spin) && holding == 0 && global.apariencia > 1)
        {
            if (global.apariencia == 3)
                snd3dw_play(snd_NSMBU_spinjump, 0, false)
            else
                snd3dw_play(snd_spin, 0, false)
            stompstyle = 1
        }
        else
            jumpnow = 2
    }
}
if (global.apariencia == 3)
{
    with (instance_create((x + 8), (y + 8), obj_smoke))
        sprite_index = spr_NSMBU_smoke_foo
}
else
    instance_create(x, y, obj_smoke)
instance_destroy()

