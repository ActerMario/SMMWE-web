if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (value != global.autoavance)
{
    snd3dw_stop(snd_aceptar)
    snd3dw_play(snd_aceptar, 0, false)
    global.autoavance = value
    with (obj_button_autoavance)
    {
        image_index = 0
        c_button = make_colour_rgb(89, 15, 16)
    }
    image_index = 1
    c_button = 16777215
}
else
{
    snd3dw_stop(snd_wrong)
    snd3dw_play(snd_wrong, 0, false)
}


