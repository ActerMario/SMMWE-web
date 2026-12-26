if (key == 1)
{
    with (instance_create((x - 8), (y - 8), obj_key_appear))
        vspeed = -4
    key = 0   // una sola llave aunque le den dos veces en el mismo paso
}
imdead = instance_create(x, y, obj_enemy_dead)
imdead.direct = (-direct)
imdead.dead_boss = 1
imdead.sprite_index = spr_NSMBU_boomboom_dead_b
imdead.image_speed = 0.5
snd3dw_stop(snd_boomboom_dead)
snd3dw_play(snd_boomboom_dead, 0, false)
if (dead_h == 0)
{
    if (other.hspeed == 0 && direct == 1)
        imdead.hspeed = -1
    else if (other.hspeed == 0 && direct == -1)
        imdead.hspeed = 1
}
instance_destroy()

