if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (instance_exists(obj_cursor) && obj_cursor.active_menu == 0) and !instance_exists(obj_settings_panel)
{
    if (effect_hover == 0 && titulo == 0)   // en el menú principal, sin sonido (3.6.0)
    {
        snd3dw_stop(snd_menu_settings_button_move)
        snd3dw_play(snd_menu_settings_button_move, 0, false)
    }
    effect_hover = 1
}


