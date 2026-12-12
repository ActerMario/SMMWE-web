if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (obj_editormanager.expand_open == 0)
{
    if (active == 0)
        image_index = 1
    if (active == 0)
    {
        snd3dw_stop(snd_panel_right_move)
        snd3dw_play(snd_panel_right_move, 0, false)
    }
    effect_hover = 1
}

