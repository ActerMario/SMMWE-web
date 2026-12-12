if (other.object_index != obj_egg && other.object_index != obj_egg_red && other.object_index != obj_grinder && other.visible == true && other.bbox_bottom < (bbox_top + 10))
{
    snd3dw_stop(snd_helmet_spiny)
    snd3dw_play(snd_helmet_spiny, 0, false)
    with (instance_create(x, y, obj_score))
        event_user(0)
    with (other.id)
        event_user(0)
}
