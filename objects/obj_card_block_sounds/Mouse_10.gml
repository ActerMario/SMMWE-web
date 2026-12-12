if (menu_tapa(depth)) exit   // hay un menú abierto delante
if ((obj_editormanager.expand_open == 0 || obj_levelmanager.editor_sonidos == 1) && obj_levelmanager.editor == 1)
{
    if (effect_hover == 0)
    {
        snd3dw_stop(snd_pase_bloque_sonido)
        snd3dw_play(snd_pase_bloque_sonido, 0, false)
    }
    effect_hover = 1
}


