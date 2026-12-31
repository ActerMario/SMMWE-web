if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (disabled == 0 && press == 1 && (!instance_exists(obj_settings_panel)) && !pulsado)
{
    // Web de la APK (multijugador en red): la pantalla la abre la app nativa
    if (global.apk_red)
    {
        press = 0
        var _ds = ["editor", "desafio", "mundiales", "guardabot", "mundiales", "mundiales"]
        apk_red_salir(_ds[bh_cual()])
        exit
    }
    if instance_exists(obj_creator_jugar_editar)
        snd3dw_stop(obj_creator_jugar_editar.music_editor)
    snd3dw_stop(snd_titlemusic)
    snd3dw_stop(snd_titlemusic_modern)
    snd3dw_stop(snd_titlemusic_night)
    snd3dw_stop(snd_titlemusic_night_normal)
	snd3dw_stop(snd_titlemusic_smw)
	snd3dw_stop(snd_titlemusic_navidad)
    snd3dw_stop(snd_super_experto)
    // Música del Desafío Super Mario
    snd3dw_stop(snd_DSM_1)
    snd3dw_stop(snd_DSM_2)
    snd3dw_stop(snd_DSM_3)
    snd3dw_stop(snd_DSM_4)
    snd3dw_stop(snd_guardabot)
    sm_para_musica()
    snd3dw_stop(snd_music_mario_land)
    snd3dw_stop(snd_SMB_master_sword)
    snd3dw_stop(snd_SMB_master_sword_underground)
    snd3dw_stop(snd_SMB_master_sword_castle)
    scr_stop_effect_sounds()
    press = 0
    if instance_exists(obj_cursor)
        obj_cursor.active_menu = 1
    global.type_consult = -4
    global.map_consult = -4
    switch (bh_cual())
    {
        case 0:
            snd3dw_play(snd_modo_historia, 0, false)
            bh_pulsa()
            alarm[1] = 15
            break
        case 1:
            if (!online_logged_in())
            {
                if instance_exists(obj_cursor)
                    obj_cursor.active_menu = 0
                press = 1
                instance_create((camera_get_view_x(view_get_camera(0)) + 112), (camera_get_view_y(view_get_camera(0)) + 12), obj_iname_control2)
            }
            else
            {
                // Desafío Super Mario: el Desafío de Mario Sin Fin (en la sala de Niveles Mundiales)
                global.sf_abrir = 1
                snd3dw_play(snd_modo_historia, 0, false)
                bh_pulsa()
                alarm[1] = 15
            }
            break
        case 2:
            if (!online_logged_in())
            {
                if instance_exists(obj_cursor)
                    obj_cursor.active_menu = 0
                press = 1
                instance_create((camera_get_view_x(view_get_camera(0)) + 112), (camera_get_view_y(view_get_camera(0)) + 12), obj_iname_control2)
            }
            else
            {
                snd3dw_play(snd_modo_historia, 0, false)
                bh_pulsa()
                alarm[1] = 15
            }
            break
        case 3:
		    snd3dw_play(snd_modo_historia, 0, false)
            bh_pulsa()
            alarm[1] = 15
            break
        case 4:
        case 5:
            // Crear un mundo y Mundobot (obj_supermundo, en la sala de Niveles Mundiales): sin cuenta también,
            // que solo hace falta para publicar el mundo
            global.sm_abrir = (bh_cual() == 4) ? "editor" : "robot"
            snd3dw_play(snd_modo_historia, 0, false)
            bh_pulsa()
            alarm[1] = 15
            break
    }

}
