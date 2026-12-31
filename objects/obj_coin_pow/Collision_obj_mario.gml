mj_ctx_otro()
if (sprite_index == spr_coin || sprite_index == spr_SMB3_coin || sprite_index == spr_SMB3_coin_night || sprite_index == spr_SMB3_coin_dark || sprite_index == spr_SMB_coin || sprite_index == spr_SMB_coin_night || sprite_index == spr_SMB_coin_dark || sprite_index == spr_NSMBU_coin)
{
    snd3dw_stop(scr_snd_coin())
    snd3dw_play(scr_snd_coin(), 0, false)
    global.coins++
    with (instance_create(x, y, obj_score))
        event_user(12)
    if (global.apariencia != 0)
        instance_create(x, y, obj_sparkles_coin)
    instance_destroy()
}
else
{
    switch global.apariencia
    {
        case 2:
            snd3dw_stop(snd_coin10)
            snd3dw_play(snd_coin10, 0, false)
            break
        case 3:
            snd3dw_stop(snd_NSMBU_coin10)
            snd3dw_play(snd_NSMBU_coin10, 0, false)
            break
        default:
            snd3dw_stop(snd_SMB3_coin10)
            snd3dw_play(snd_SMB3_coin10, 0, false)
    }

    switch type
    {
        case 50:
            global.coins += 50; cond_suma(49)
            break
        case 30:
            global.coins += 30; cond_suma(48)
            break
        default:
            global.coins += 10; cond_suma(47)
    }

    with (instance_create(x, y, obj_score))
        event_user(12)
    if (global.apariencia != 0)
        instance_create(x, y, obj_sparkles_coin)
    instance_destroy()
}
