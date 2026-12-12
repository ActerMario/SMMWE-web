if (menu_tapa(depth)) exit   // hay un menú abierto delante
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
if (disabled = 1)
{
if (global.effect_star == 1)
{
    global.effect_star = 0
    text = scr_language(31)
}
else
{
    global.effect_star = 1
    text = scr_language(30)
}
}
