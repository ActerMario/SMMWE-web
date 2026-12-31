if (menu_tapa(depth)) exit   // hay un menú abierto delante
 if (instance_exists(obj_cursor) && obj_cursor.active_menu == 0 and !instance_exists(obj_settings_panel) and !(instance_exists(obj_nm_reportar) || instance_exists(obj_comentarios)))
{
    if (global.apk_red && image_index >= 1 && image_index <= 3)   // web de la APK: lo abre la app nativa
    {
        if (image_index == 1 && !online_logged_in()) exit
        var _ds = ["", "sesion", "ajustes", "salir"]
        apk_red_salir(_ds[image_index])
        exit
    }
    if (image_index == 2)
    {
        snd3dw_stop(snd_niveles_mundiales)
        snd3dw_play(snd_niveles_mundiales, 0, false)
        instance_create(camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), obj_settings_panel)
        if instance_exists(obj_edit_menu)
        {
            with (obj_edit_menu)
                instance_destroy()
        }
    }
    else if (image_index == 3)
    {
        snd3dw_play(snd_inventory, 0, false)
        scr_init_globals()
        if instance_exists(obj_creator_jugar_editar)
            snd3dw_stop(obj_creator_jugar_editar.music_editor)
        room_goto(rm_title)
    }
    else if (image_index == 1)
    {
        if (global.my1 == 0 || global.my2 == 0 || global.my3 == -1 || global.my4 == -1 || global.my5 == 0 || global.my6 == -1)
            exit
        else
        {
            online_logout()
            room_goto(rm_title)
        }
    }
}

