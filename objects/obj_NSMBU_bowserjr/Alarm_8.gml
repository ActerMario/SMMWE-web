if (fire != 3)
{
    snd3dw_stop(snd_NSMBU_bowserjr_fire)
    snd3dw_play(snd_NSMBU_bowserjr_fire, 0, false)
    if (direct == 1)
        instance_create((x + 13), (y + 3), obj_NSMBU_bowserjr_fire)
    else
        instance_create((x - 13), (y + 3), obj_NSMBU_bowserjr_fire)
}
switch fire
{
    case 2:
        fire = 3
        break
    default:
        fire++
}

