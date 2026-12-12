if (!outside_view())
{
    switch global.apariencia
    {
        case 0:
            snd3dw_stop(snd_SMB3_magicbean)
            snd3dw_play(snd_SMB3_magicbean, 0, false)
            break
        case 1:
            snd3dw_stop(snd_SMB3_magicbean)
            snd3dw_play(snd_SMB3_magicbean, 0, false)
            break
        case 2:
            snd3dw_stop(snd_magicbean)
            snd3dw_play(snd_magicbean, 0, false)
            break
        case 3:
            snd3dw_stop(snd_NSMBU_magic)
            snd3dw_play(snd_NSMBU_magic, 0, false)
            break
    }

    if (direct == 1)
        instance_create((x + 14), (y + 5), obj_magic)
    else
        instance_create((x - 14), (y + 5), obj_magic)
}
if (global.apariencia != 3)
    image_speed = 0.09
alarm[1] = 70

