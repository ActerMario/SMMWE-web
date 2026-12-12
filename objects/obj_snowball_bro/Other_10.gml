if (global.apariencia == 3)
{
    snd3dw_stop(snd_NSMBU_snowball_break)
    snd3dw_play(snd_NSMBU_snowball_break, 0, false)
    with (instance_create(x, y, obj_smoke))
        sprite_index = spr_NSMBU_smoke_snowball
}
else
    instance_create((x - 8), y, obj_smoke)
instance_destroy()


