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
    snd3dw_stop(snd_skewer2)
    snd3dw_stop(snd_skewer4)
    snd3dw_play(snd_skewer4, 1, true)
}
ready = 5


