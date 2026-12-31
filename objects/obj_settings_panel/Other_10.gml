// Al volver de otra página, los botones salen con lo que está elegido ahora (no con lo que había al abrir Ajustes)
active1 = (global.jugador < 1 || global.jugador > 3) ? 1 : 0
active2 = (global.jugador == 1) ? 1 : 0
active3 = (global.jugador == 2) ? 1 : 0
active4 = (global.jugador == 3) ? 1 : 0
act1 = (global.w_scale < 2 || global.w_scale > 4) ? 1 : 0
act2 = (global.w_scale == 2) ? 1 : 0
act3 = (global.w_scale == 3) ? 1 : 0
act4 = (global.w_scale == 4) ? 1 : 0
instance_create((camera_get_view_x(view_get_camera(0)) + 232), (camera_get_view_y(view_get_camera(0)) + 138), obj_st_slider)
aj_crear(aj_vx() + 232, aj_vy() + 167, obj_aj_musica)
instance_create((camera_get_view_x(view_get_camera(0)) + 8), (camera_get_view_y(view_get_camera(0)) + 51), obj_settings_custom)
instance_create((camera_get_view_x(view_get_camera(0)) + 8), (camera_get_view_y(view_get_camera(0)) + 101), obj_button_settings_idioma)
if (obj_persistent.modo_android == 0)
    instance_create((camera_get_view_x(view_get_camera(0)) + 8), (camera_get_view_y(view_get_camera(0)) + 142), obj_button_settings_estrella)
else
    instance_create((camera_get_view_x(view_get_camera(0)) + 8), (camera_get_view_y(view_get_camera(0)) + 142), obj_button_settings_sm4j)
aj_tactil_crear()
instance_create((camera_get_view_x(view_get_camera(0)) + 8), (camera_get_view_y(view_get_camera(0)) + 191), obj_selecting_fps)
instance_create((camera_get_view_x(view_get_camera(0)) + 39), (camera_get_view_y(view_get_camera(0)) + 191), obj_button_creditos)
instance_create_depth((camera_get_view_x(view_get_camera(0)) + 102), (camera_get_view_y(view_get_camera(0)) + 191),-19, obj_vsync)
aj_abajo_crear()   // sombras y guardado automático (scr_ajustes2)
with (instance_create((camera_get_view_x(view_get_camera(0)) + 231), (camera_get_view_y(view_get_camera(0)) + 51), obj_selecting_player))
{
    value = 0
    image_draw = 0
    active = other.active1
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 260), (camera_get_view_y(view_get_camera(0)) + 51), obj_selecting_player))
{
    value = 1
    image_draw = 1
    active = other.active2
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 289), (camera_get_view_y(view_get_camera(0)) + 51), obj_selecting_player))
{
    value = 2
    image_draw = 2
    active = other.active3
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 318), (camera_get_view_y(view_get_camera(0)) + 51), obj_selecting_player))
{
    value = 3
    image_draw = 3
    active = other.active4
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 347), (camera_get_view_y(view_get_camera(0)) + 51), obj_selecting_player))
{
    value = 4
    image_draw = 4
    active = 2
}
if (obj_persistent.modo_android == 0)
{
    with (instance_create((camera_get_view_x(view_get_camera(0)) + 231), (camera_get_view_y(view_get_camera(0)) + 92), obj_window_select))
    {
        value = 0
        image_draw = 0
        active = other.act1
        tamano = aj_pc()
    }
    with (instance_create((camera_get_view_x(view_get_camera(0)) + 260), (camera_get_view_y(view_get_camera(0)) + 92), obj_window_select))
    {
        value = 1
        image_draw = 1
        active = other.act2
        tamano = aj_pc()
    }
    with (instance_create((camera_get_view_x(view_get_camera(0)) + 289), (camera_get_view_y(view_get_camera(0)) + 92), obj_window_select))
    {
        value = 2
        image_draw = 2
        active = other.act3
        tamano = aj_pc()
    }
    with (instance_create((camera_get_view_x(view_get_camera(0)) + 318), (camera_get_view_y(view_get_camera(0)) + 92), obj_window_select))
    {
        value = 3
        image_draw = 3
        active = other.act4
        tamano = aj_pc()
    }
    with (instance_create((camera_get_view_x(view_get_camera(0)) + 347), (camera_get_view_y(view_get_camera(0)) + 92), obj_window_select))
    {
        value = 4
        image_draw = 4
        active = 2
        tamano = aj_pc()
    }
}
else
    instance_create((camera_get_view_x(view_get_camera(0)) + 231), (camera_get_view_y(view_get_camera(0)) + 92), obj_button_settings_controls)
	instance_destroy(obj_button_settings_close2)
	instance_create((camera_get_view_x(view_get_camera(0)) + 263), (camera_get_view_y(view_get_camera(0)) + 186), obj_button_settings_close)
// En red no se puede cambiar de personaje a mitad de partida (desincronizaría a los demás)
if (global.mp_red) with (obj_selecting_player) instance_destroy()
