if (sprite_index == spr_panel_entorno_anim)
{
    image_speed = 0
    image_index = 4
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 75), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 58), obj_bg1))
    {
        bg_s = "ground"
        image_index = 0
        subimage = image_index
        x_pos = 75
        y_pos = 58
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 75), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 82), obj_bg1))
    {
        bg_s = "underground"
        image_index = 1
        subimage = image_index
        x_pos = 75
        y_pos = 82
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 75), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 106), obj_bg1))
    {
        bg_s = "underwater"
        image_index = 2
        subimage = image_index
        x_pos = 75
        y_pos = 106
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 75), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 130), obj_bg1))
    {
        bg_s = "desert"
        image_index = 3
        subimage = image_index
        x_pos = 75
        y_pos = 130
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 75), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 154), obj_bg1))
    {
        bg_s = "snow"
        image_index = 4
        subimage = image_index
        x_pos = 75
        y_pos = 154
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 124), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 58), obj_bg1))
    {
        bg_s = "sky"
        image_index = 5
        subimage = image_index
        x_pos = 124
        y_pos = 58
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 124), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 82), obj_bg1))
    {
        bg_s = "forest"
        image_index = 6
        subimage = image_index
        x_pos = 124
        y_pos = 82
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 124), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 106), obj_bg1))
    {
        bg_s = "ghost"
        image_index = 7
        subimage = image_index
        x_pos = 124
        y_pos = 106
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 124), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 130), obj_bg1))
    {
        bg_s = "airship"
        image_index = 8
        subimage = image_index
        x_pos = 124
        y_pos = 130
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 124), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 154), obj_bg1))
    {
        bg_s = "castle"
        image_index = 9
        subimage = image_index
        x_pos = 124
        y_pos = 154
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 170), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 106), obj_bg1))
    {
        bg_s = "fall"
        image_index = 10
        subimage = image_index
        x_pos = 170
        y_pos = 106
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 170), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 130), obj_bg1))
    {
        bg_s = "beach"
        image_index = 11
        subimage = image_index
        x_pos = 170
        y_pos = 130
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 170), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 154), obj_bg1))
    {
        bg_s = "mountain"
		image_index = 12+global.modo_noche
        subimage = image_index
        x_pos = 170
        y_pos = 154
    }
    // Glitch: por dentro es cielo (ver es_glitch)
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 170), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 82), obj_bg1))
    {
        bg_s = "sky"
        es_glitch_card = 1
        image_index = 14
        subimage = image_index
        x_pos = 170
        y_pos = 82
    }
    // (más arriba que en la 3.5.1 para dejar sitio a la tarjeta glitch)
    instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 178), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 58), obj_night_change)
}

