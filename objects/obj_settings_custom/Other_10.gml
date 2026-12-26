// Posiciones medidas sobre SMM:WE 3.5.1
with (instance_create((camera_get_view_x(view_get_camera(0)) + 78), (camera_get_view_y(view_get_camera(0)) + 51), obj_settings_controls))
{
    xx = 78
    yy = 51
    key = 2
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 24), (camera_get_view_y(view_get_camera(0)) + 92), obj_settings_controls))
{
    xx = 24
    yy = 92
    key = 4
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 132), (camera_get_view_y(view_get_camera(0)) + 92), obj_settings_controls))
{
    xx = 132
    yy = 92
    key = 5
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 78), (camera_get_view_y(view_get_camera(0)) + 133), obj_settings_controls))
{
    xx = 78
    yy = 133
    key = 3
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 242), (camera_get_view_y(view_get_camera(0)) + 44), obj_settings_controls))
{
    xx = 242
    yy = 44
    key = 1
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 242), (camera_get_view_y(view_get_camera(0)) + 76), obj_settings_controls))
{
    xx = 242
    yy = 76
    key = 0
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 242), (camera_get_view_y(view_get_camera(0)) + 108), obj_settings_controls))
{
    xx = 242
    yy = 108
    key = 6
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 242), (camera_get_view_y(view_get_camera(0)) + 140), obj_settings_controls))
{
    xx = 242
    yy = 140
    key = 7
}
	global.keymod = 1
	instance_create((camera_get_view_x(view_get_camera(0)) + 263), (camera_get_view_y(view_get_camera(0)) + 186), obj_button_settings_close2)
	instance_destroy(obj_settings_custom)
    instance_destroy(obj_button_settings_idioma)
    instance_destroy(obj_button_settings_sombras)
    instance_destroy(obj_selecting_player)
    instance_destroy(obj_selecting_fps)
    instance_destroy(obj_button_creditos)
	instance_destroy(obj_vsync)
	instance_destroy(obj_aj_sombras)
	instance_destroy(obj_aj_autoguardado)
    instance_destroy(obj_button_settings_estrella)
    instance_destroy(obj_button_settings_controls)
    instance_destroy(obj_button_settings_sm4j)
    instance_destroy(obj_window_select)
    instance_destroy(obj_st_slider)
    instance_destroy(obj_aj_musica)
	instance_destroy(obj_button_settings_close)