snd3dw_play(scr_snd_powerup(), 0, false)
with (instance_create((x - 16), (y - 16), obj_goombrat_b_res))
{
    paracaidas = other.paracaidas
    wings = other.wings
    elem = other.elem
}
instance_destroy()

