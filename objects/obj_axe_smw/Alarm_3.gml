if ((!snd3dw_playing(snd_SMB_course_clear_castle)) && (!snd3dw_playing(snd_SMB_clear_castle_link)) && (!snd3dw_playing(snd_SMB3_course_clear_castle)) && (!snd3dw_playing(bgm_smwclear_castle)) && (!snd3dw_playing(snd_NSMBU_clear_castle)))
{
    if instance_exists(obj_editormanager)
    {
        with (obj_creator_jugar_editar)
            event_user(2)
    }
    else if (room == rm_title)
        scr_restart()
    else if (global.level_g == 1)
    {
        // Nivel de los Niveles Mundiales: pantalla de ¡NIVEL SUPERADO! con los votos (como en 3.5.1)
        if (global.nm_play != 0 || global.hist_activo)
        {
            instance_create(camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), obj_superado_bg)
            exit
        }
        // Nivel completado desde el Guardabot: ya se puede publicar
        if (global.nm_play == 0)
            nivel_marcar_completado(global.levelguardabot)
        // Venía de "comprobar que puedes superarlo": ¡NIVEL SUPERADO! y se publica (como en 3.5.1)
        if (global.verpub == 1 && global.nm_play == 0)
        {
            instance_create_depth(0, 0, -100000, obj_publicar_nivel)
            exit
        }
        room_goto(rm_guardabot)
    }
    else
        instance_create(camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), obj_superado_bg)
}
else
    alarm[3] = 10