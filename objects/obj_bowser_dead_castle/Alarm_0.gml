switch global.apariencia
{
    case 0:
        sprite_index = spr_SMB_bowse_fire
        break
    case 1:
        sprite_index = spr_SMB3_bowser_dead
        break
    case 2:
        sprite_index = spr_bowser_walk
        break
    case 3:
        sprite_index = spr_NSMBU_bowser_dead
        break
}

if (global.apariencia == 3)
{
    image_speed = 1
    snd3dw_stop(snd_NSMBU_bowser_castle1)
    snd3dw_play(snd_NSMBU_bowser_castle1, 0, false)
}
else
    image_speed = 0.15

