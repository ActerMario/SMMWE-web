if (menu_tapa(depth)) exit
if (effect_hover == 0)
{
    snd3dw_stop(snd_settings_move)
    snd3dw_play(snd_settings_move, 0, false)
}
effect_hover = 1
