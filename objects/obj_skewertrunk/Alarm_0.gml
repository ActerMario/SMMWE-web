switch direct_t
{
    case 1:
        vspeed = -1
        break
    case 2:
        hspeed = -1
        break
    case 3:
        vspeed = 1
        break
    case 4:
        hspeed = 1
        break
}

if (global.apariencia == 3)
{
    vuelta = 1
    image_speed = 0.5
    snd3dw_stop(snd_skewer1)
    snd3dw_play(snd_skewer1, 0, false)
}
ready = 1


