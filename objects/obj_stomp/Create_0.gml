with (instance_create((x - 16), y, obj_smoke))
{
    hspeed = -1
    depth = -6
}
with (instance_create(x, y, obj_smoke))
{
    hspeed = 1
    depth = -6
}
snd3dw_stop(scr_snd_bump())
snd3dw_play(scr_snd_bump(), 0, false)
image_speed = 0.5
hitpoint = 0

