if (sprite_index == spr_back_button_white)
    draw_sprite(sprite_index, image_index, (camera_get_view_x(view_get_camera(0)) + 16 - floor(global.vdx)), (camera_get_view_y(view_get_camera(0)) + 177 + floor(global.vdy)))
else
{
    draw_sprite(sprite_index, image_index, (camera_get_view_x(view_get_camera(0)) + 137), (camera_get_view_y(view_get_camera(0)) + 182))
}

