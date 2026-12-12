if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (obj_guardabot.active == 1 and image_index == 0)
{
    if (effect_hover == 0)
    {
        snd3dw_stop(snd_panel_right_move)
        snd3dw_play(snd_panel_right_move, 0, false)
    }
    effect_hover = 1
}

