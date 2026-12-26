draw_sprite(sprite_index, image_index, (((camera_get_view_x(view_get_camera(0)) + camera_get_view_width(view_get_camera(0))) - 26) + obj_cursor.anim_right + global.vdx), (camera_get_view_y(view_get_camera(0)) + 159 + global.vdy))
if (effect_hover == 1)
{
    anim += 0.3
    scr_anim_hover((((camera_get_view_x(view_get_camera(0)) + camera_get_view_width(view_get_camera(0))) - 26) + obj_cursor.anim_right + global.vdx), (camera_get_view_y(view_get_camera(0)) + 160 + global.vdy), anim, 2)
}

