// Al saltarla se callan todos los sonidos de las intros
snd3dw_stop(snd_SMM_intro)
snd3dw_stop(snd_goomba_march)
snd3dw_stop(snd_SMB3_thwomp_original)
snd3dw_stop(snd_SMB_kick)
snd3dw_stop(snd_doorlock_open)
snd3dw_stop(snd_door)
snd3dw_stop(snd_door_close)
snd3dw_stop(snd_kick)
with (obj_mario_intro)
    instance_destroy()
with (obj_shell_intro)
    instance_destroy()
with (obj_thwomp_intro)
    instance_destroy()
with (obj_goomba_intro)
    instance_destroy()
with (obj_intro_viernes)
    instance_destroy()
with (obj_persistent)
    alarm[4] = 1
instance_destroy()


