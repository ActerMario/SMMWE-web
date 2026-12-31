if (sprite_index == spr_panel_condiciones)
{
    image_speed = 0
    image_index = 3
    can_draw = 1
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 83), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 86), obj_tabs_condiciones))
    {
        index = 0
		text = scr_language(43)
        selected = 1
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 160), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 86), obj_tabs_condiciones))
    {
        index = 1
		text = scr_language(44)
    }
    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 237), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 86), obj_tabs_condiciones))
    {
        index = 2
		text = scr_language(45)
    }

    with (instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 313), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 64), obj_tabs_condiciones))
    {
		sprite_index = spr_conditions_clear
        index = 3
        if (global.condiciones == 1)
            disabled = 0
        else
            disabled = 1
    }
    cond_botones()   // (scr_condiciones)
    instance_create(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 224), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 154), obj_button_ok)
}

