if (other.bbox_bottom < ((bbox_top - vvelocidad) + 8) && other.vspeed >= 0 && obj_levelmanager.editor == 0)
{
    snd3dw_stop(snd_helmet_spiny)
    snd3dw_play(snd_helmet_spiny, 0, false)
    with (instance_create(x, y, obj_score))
        event_user(0)
    with (other.id)
        event_user(0)
}
