instance_create(x, y, obj_invincibility)
if (obj_levelmanager.switchon == 0) && (!snd3dw_playing(scr_snd_starman()))
    snd3dw_play(scr_snd_starman(), 99, true)
with (obj_levelmanager)
    alarm[1] = 1

