snd3dw_play(scr_snd_powerup(), 0, false)
with (instance_create((x - 16), (y - 16), obj_koopa_red_b_res))
{
    wings = other.wings
    elem = other.elem
    paracaidas = other.paracaidas
    key = other.key
}
instance_destroy()

