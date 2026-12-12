snd3dw_stop(snd_SMB_link_guardbullet)
snd3dw_play(snd_SMB_link_guardbullet, 0, false)
imdead = instance_create(x, y, obj_enemy_dead)
imdead.girar = 1
imdead.sprite_index = sprite_index
imdead.rot_max = 1
instance_destroy()


