snd3dw_stop(snd_NSMBU_bowser_fire)
snd3dw_play(snd_NSMBU_bowser_fire, 0, false)
if (direct == 1)
    instance_create((x + 24), (y - 10), obj_NSMBU_bowser_fire)
else
    instance_create((x - 24), (y - 10), obj_NSMBU_bowser_fire)

