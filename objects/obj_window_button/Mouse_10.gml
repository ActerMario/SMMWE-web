if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (effect_hover == 0)
{
    snd3dw_stop(snd_miniwindow_desplazarse)
    snd3dw_play(snd_miniwindow_desplazarse, 0, false)
}
effect_hover = 1

