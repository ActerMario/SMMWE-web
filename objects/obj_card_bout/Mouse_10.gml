if (menu_tapa(depth)) exit   // hay un menú abierto delante
var _usable = (global.bg_level == "forest" || global.bg_level == "beach" || global.bg_level == "castle" || (global.bg_level == "mountain" && global.modo_noche == 1))
if (obj_editormanager.expand_open == 0 && _usable)   // solo se ilumina si se puede usar
{
    if (effect_hover == 0)
    {
        snd3dw_stop(snd_panel_izquierdo_move)
        snd3dw_play(snd_panel_izquierdo_move, 0, false)
    }
    effect_hover = 1
}

