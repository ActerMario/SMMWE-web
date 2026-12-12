if (menu_tapa(depth)) exit   // hay un menú abierto delante
if ((!instance_exists(obj_edit_menu)) && ((!instance_exists(obj_settings_panel))))
{
    if (effect_hover == 0)
    {
        snd3dw_stop(snd_panel_right_move)
        snd3dw_play(snd_panel_right_move, 0, false)
    }
    effect_hover = 1
}
