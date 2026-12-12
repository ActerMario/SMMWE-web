if (menu_tapa(depth)) exit   // hay un menú abierto delante
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
if (global.hd == 1)
{
    image_index = 1
    global.hd = 0
    text = text2
}
else
{
    image_index = 0
    global.hd = 1
    text = text1
}


