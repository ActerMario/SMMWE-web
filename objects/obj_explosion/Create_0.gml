if (global.apariencia == 0)
{
    sprite_index = spr_SMB3_explotion
    image_speed = 0.4
}
else if (global.apariencia == 1)
{
    sprite_index = spr_SMB3_explotion
    image_speed = 0.4
}
else if (global.apariencia == 3)
{
    sprite_index = spr_NSMBU_explotion
    image_speed = 0.5
}
else
    image_speed = 0.45
if (!outside_view())
{
    if (global.powerup == -85)
    {
        snd3dw_stop(snd_SMB_link_explosion)
        snd3dw_play(snd_SMB_link_explosion, 0, false)
    }
    else
    {
        snd3dw_stop(scr_snd_explode())
        snd3dw_play(scr_snd_explode(), 0, false)
    }
}
alarm[0] = 30
big = 0
active_block = 0
hitpoint = 0
ready = 0

