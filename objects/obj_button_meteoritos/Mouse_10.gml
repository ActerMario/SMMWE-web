if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (obj_editormanager.expand_open == 0 && obj_levelmanager.editor == 1 && image_index != 2)
{
    if (effect_hover == 0)
    {
        snd3dw_stop(snd_panel_izquierdo_move)
        snd3dw_play(snd_panel_izquierdo_move, 0, false)
    }
    effect_hover = 1
}

