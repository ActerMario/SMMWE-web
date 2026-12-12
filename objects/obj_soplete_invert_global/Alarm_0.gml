sprite_index = soplete[0]
soplete_num = 0
image_speed = 0.3
invisible = 0
with (obj_soplete_invert)
{
    if (!outside_view())
        other.sound = 1
}
if (instance_exists(obj_soplete) && sound == 1)
{
    snd3dw_stop(scr_snd_soplete())
    snd3dw_play(scr_snd_soplete(), 0, false)
}
sound = 0

