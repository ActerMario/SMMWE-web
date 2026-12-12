if (obj_levelmanager.editor == 0)
{
    snd3dw_stop(snd_stomp)
    snd3dw_play(snd_stomp, 0, false)
    if (rot == 0)
        rot = 1
    hspeed = lengthdir_x(3, point_direction(other.x, other.y, x, y))
}
