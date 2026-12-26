if (ready == 0)
{
    ready = 1
    room_goto(rm_intro)
}
else
{
    with (obj_intro_controller)
        instance_destroy()
    with (obj_intro_viernes)   // la intro del viernes (la puerta) no debe quedarse en el título
        instance_destroy()
    snd3dw_play(snd_add_paracaidas, 0, false)
	__background_set( e__BG.Index, 0, bg_lg)
	// El color de fondo de la intro es amarillo: si la imagen del fondo aún no ha cargado (en la web
	// se carga al usarse) se veía un segundo amarillo. Lo cambiamos al gris oscuro de la pantalla.
	var _capa_color = layer_get_id("Compatibility_Colour")
	if (_capa_color != -1)
	{
	    var _fondo_color = layer_background_get_id(_capa_color)
	    if (_fondo_color != -1)
	        layer_background_blend(_fondo_color, make_colour_rgb(21, 21, 21))
	}
	/*
    with (instance_create(4, 11, obj_btn_idioma))
        value = 0
    with (instance_create(35, 11, obj_btn_idioma))
        value = 1
    with (instance_create(66, 11, obj_btn_idioma))
        value = 2
	/**/
    instance_create(0, 0, obj_login_control)
    instance_create(149, 138, obj_btn_invitado)
    instance_create(123, 138, obj_btn_iniciar)
    // Como en la 3.6.0 (Facebook, Discord y YouTube), con GitHub en el sitio de la web oficial y Twitter antes
    with (instance_create(286, 185, obj_btn_social))
    {
        image_index = 3
        link = url_tw
    }
    with (instance_create(264, 185, obj_btn_social))
    {
        image_index = 4
        link = CODIGO_FUENTE_URL
    }
    instance_create(308, 185, obj_btn_social)
    with (instance_create(330, 185, obj_btn_social))
    {
        image_index = 1
        link = url_dc
    }
    with (instance_create(352, 185, obj_btn_social))
    {
        image_index = 2
        link = url_yt
    }
    instance_create(0, 0, obj_cursor)
    instance_create((camera_get_view_x(view_get_camera(0)) + 36), (camera_get_view_y(view_get_camera(0)) + 189), obj_version)
    instance_create_depth(0, 0, -10000, obj_btn_borrar_datos)
    with (instance_create((camera_get_view_x(view_get_camera(0)) + 352), (camera_get_view_y(view_get_camera(0)) + 15), obj_settings_button))
    {
        image_index = 2
        titulo = 1   // como en la 3.6.0: gris con la llave blanca, blanco al pasar por encima
        sprite_index = spr_social   // (mide 16x16; se dibuja el fotograma 5)
    }
	}

