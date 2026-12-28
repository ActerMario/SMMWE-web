if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (global.hd && current_time - golpe_t < 700) exit   // aún está dando el golpe
if (global.editor_activity == 1 && image_speed == 0 && instance_exists(obj_cursor) && instance_exists(obj_editormanager) && obj_editormanager.expand_open == 0 && obj_editormanager.zoom == 0 && obj_cursor.cont_panel_creator == 0 && (!instance_exists(obj_apariencia)) && (!instance_exists(obj_bg_selection)) && (!instance_exists(obj_mario_transform2)) && obj_cursor.move == 0)
{
    if (global.play_lock == 0)
        event_user(2)
    else
        snd3dw_play(snd_wrong, 0, false)
}

