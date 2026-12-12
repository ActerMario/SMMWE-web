if (menu_tapa(depth)) exit   // hay un menú abierto delante
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
if (global.controles_tactiles == 1)
{
    global.controles_tactiles = 0
    text = scr_language(31)
}
else
{
    global.controles_tactiles = 1
    text = scr_language(30)
}