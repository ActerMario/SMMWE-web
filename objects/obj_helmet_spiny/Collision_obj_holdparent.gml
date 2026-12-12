if (other.bbox_bottom < ((bbox_top - vvelocidad) + 5) && other.vspeed >= 0 && (!mj_k(global.lanzar_agarrar)))
{
    snd3dw_stop(snd_helmet_spiny)
    snd3dw_play(snd_helmet_spiny, 0, false)
    other.hspeed = lengthdir_x(1.5, point_direction(x, y, other.x, other.y))
    if (vvelocidad >= 0)
        other.vspeed = -2
    else
        other.vspeed = (vvelocidad + -1.5)
}
