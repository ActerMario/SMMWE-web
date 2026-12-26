if (sprite_index == spr_panel_apariencia_anim)
{
    image_speed = 0
    image_index = 4
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 68), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 65), obj_card_logo))
    {
        apariencia = 0
        image_index = 0
        x_pos = 68
        y_pos = 65
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 116), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 65), obj_card_logo))
    {
        apariencia = 1
        image_index = 1
        x_pos = 116
        y_pos = 65
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 68), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 92), obj_card_logo))
    {
        apariencia = 2
        image_index = 2
        x_pos = 68
        y_pos = 92
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 116), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 92), obj_card_logo))
    {
        apariencia = 3
        image_index = 3
        x_pos = 116
        y_pos = 92
    }
    // Super Mario 3D World (no existe en 3.5.1): NSMBU con los sprites del pack, en la parte de abajo
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 68), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 145), obj_card_logo))
    {
        apariencia = 3
        es3dw = 1
        image_index = 5
        x_pos = 68
        y_pos = 145
    }
    // Newer Super Mario Bros. Wii (scr_newer), a su lado
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 116), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 145), obj_card_logo))
    {
        apariencia = 3
        es3dw = 2
        image_index = 6
        x_pos = 116
        y_pos = 145
    }
}
