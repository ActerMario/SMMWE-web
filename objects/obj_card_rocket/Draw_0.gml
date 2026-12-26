draw_sprite(spr_rocket_draw, 0, (((camera_get_view_x(view_get_camera(0)) + camera_get_view_width(view_get_camera(0))) - 26) + obj_cursor.anim_right + global.vdx), (camera_get_view_y(view_get_camera(0)) + 184 + global.vdy))
if (ready == 0)
    draw_sprite_ext(sprite_index, image_index, (((camera_get_view_x(view_get_camera(0)) + camera_get_view_width(view_get_camera(0))) - 26) + obj_cursor.anim_right + global.vdx), (camera_get_view_y(view_get_camera(0)) + 184 + global.vdy), 1, 1, 0, c_white, 1)
else
    draw_sprite_ext(sprite_index, image_index, (camera_get_view_x(view_get_camera(0)) + camera_get_view_width(view_get_camera(0))), (camera_get_view_y(view_get_camera(0)) + 216 + global.vdy), 1, 1, 0, c_white, 1)
if (counter_draw == 1)
    draw_sprite(spr_rocket_counter, counter_anim, (camera_get_view_x(view_get_camera(0)) + 192), (camera_get_view_y(view_get_camera(0)) + 108 + global.vdy))