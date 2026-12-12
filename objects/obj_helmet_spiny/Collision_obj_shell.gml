if (other.bbox_bottom < ((bbox_top - vvelocidad) + 5) && other.vspeed >= 0 && (!mj_k(global.lanzar_agarrar)) && other.inmune == 0)
{
    snd3dw_stop(snd_helmet_spiny)
    snd3dw_play(snd_helmet_spiny, 0, false)
    with (instance_create(x, y, obj_score))
        event_user(0)
    with (other.id)
        event_user(0)
}
