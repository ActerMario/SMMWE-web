if (aj_recien()) effect_hover = 1   // aparece debajo del cursor: marcado, pero sin sonido
if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (effect_hover == 0)
{
    snd3dw_stop(snd_settings_move)
    snd3dw_stop(snd_settings_player_move)
    snd3dw_play(snd_settings_player_move, 0, false)
}
effect_hover = 1

