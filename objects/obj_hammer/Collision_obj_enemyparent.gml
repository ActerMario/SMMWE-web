if (other.visible == true && other.object_index != obj_grinder && other.object_index != obj_boo && other.hardness != 101)
{
    snd3dw_stop(snd_SMB3_kick)
    snd3dw_play(snd_SMB3_kick, 0, false)
    with (instance_create(other.x, other.y, obj_score))
        event_user(0)
    with (other.id)
        event_user(0)
    if (other.hardness >= 99)
        event_user(0)
}

