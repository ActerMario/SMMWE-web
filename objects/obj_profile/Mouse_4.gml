// Todo el botón abre tu perfil; sin la sesión iniciada, la ventana para iniciarla
if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (!instance_exists(obj_cursor) || obj_cursor.active_menu != 0 || instance_exists(obj_settings_panel) || (instance_exists(obj_nm_reportar) || instance_exists(obj_comentarios)) || instance_exists(obj_iname_control2)) exit
if (!online_logged_in())
{
    snd3dw_play(snd_abrir_menu, 0, false)
    instance_create(camera_get_view_x(view_get_camera(0)) + 112, camera_get_view_y(view_get_camera(0)) + 12, obj_iname_control2)
    exit
}
if (room == rm_course_world && instance_exists(obj_online_mundo) && !instance_exists(obj_sinfin) && !instance_exists(obj_supermundo) && !instance_exists(obj_nj_menu) && !global.apk_red)   // ya en Niveles Mundiales
{
    with (obj_edit_menu) instance_destroy()
    obj_online_mundo.abrir_perfil_de(global.online_user)
    exit
}
// Desde fuera, como el botón de Niveles Mundiales, pero entra directo a tu perfil
with (obj_button_home)
{
    if (bh_cual() == 2 && disabled == 0 && press == 1)
    {
        global.perfil_abrir = 1
        event_perform(ev_mouse, ev_left_press)
    }
}
