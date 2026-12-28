snd3dw_play(snd_miniwindow_seleccionar, 0, false)
with (instance_create(x, y, obj_cinta_on_res))
{
    size_x = other.size_x
    size_y = other.size_y
    direct_t = other.direct_t
    color = other.color
}
instance_destroy()

