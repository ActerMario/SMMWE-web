/// @description Globo: ventana "INICIAR SESIÓN" (o al título si ya hay sesión)
if (menu_tapa(depth)) exit   // hay un menú abierto delante
// Con la ventana de Ajustes abierta, los botones del menú de detrás no responden
if (instance_exists(obj_settings_panel))
    exit
audio_play_sound(snd_aceptar, 0, false)
if online_logged_in()
    room_goto(rm_title)
else if (!instance_exists(obj_iname_control))
    instance_create((camera_get_view_x(view_get_camera(0)) + 112), (camera_get_view_y(view_get_camera(0)) + 12), obj_iname_control2)
