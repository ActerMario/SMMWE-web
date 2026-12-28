draw_sprite_ext(sprite_index, image_index, (((camera_get_view_x(view_get_camera(0)) + camera_get_view_width(view_get_camera(0))) - 26) + obj_cursor.anim_right + global.vdx), (camera_get_view_y(view_get_camera(0)) + 43 - global.vdy), 1, 1, 0, c_white, 1)
if (effect_hover == 1 && !menu_tapa(depth))   // con el menú abierto ya no está seleccionado
{
    anim += 0.3
    scr_anim_hover(((camera_get_view_x(view_get_camera(0)) + camera_get_view_width(view_get_camera(0)) - 26) + obj_cursor.anim_right + global.vdx), (camera_get_view_y(view_get_camera(0)) + 43 - global.vdy), anim, 2)
}

