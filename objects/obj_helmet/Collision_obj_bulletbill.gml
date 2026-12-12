if (object_index == obj_helmet_spiny)
{
    snd3dw_stop(snd_helmet_spiny)
    snd3dw_play(snd_helmet_spiny, 0, false)
}
else
{
    snd3dw_stop(snd_helmet)
    snd3dw_play(snd_helmet, 0, false)
    with (instance_create(x, y, obj_smoke))
        sprite_index = spr_starhelmet
}
with (instance_create(x, y, obj_score))
    event_user(0)
with (other.id)
    event_user(0)

