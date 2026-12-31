if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (obj_levelmanager.editor != 1 || obj_levelmanager.editor_sonidos != 0 || obj_editormanager.expand_open != 0 || obj_editormanager.zoom != 0 || obj_creator_jugar_editar.image_speed != 0) exit
if (active == 0)
{
    if (obj_erase.active == 1) with (obj_erase) event_user(0)   // o goma, o cubeta
    active = 1
    snd3dw_play(snd_add_trayectory, 0, false)
}
else
{
    active = 0
    snd3dw_play(snd_colocar_objectos, 0, false)
}
