menu_empujar(183 - men_px)
draw_sprite_ext(spr_expand_bg, 1, vista_x(), vista_y(), (vista_w() / 16), (vista_h() / 16), 0, c_white, 1 - men_px / 183)
draw_sprite_ext(sprite_index, image_index, camera_get_view_x(view_get_camera(0)) + global.vdx + men_px, camera_get_view_y(view_get_camera(0)), 1, 1, 0, c_white, 1)
if (global.vdy > 0)   // en 4:3, el amarillo sigue hasta arriba y hasta abajo
{
	// (el título va en el dibujo, en las 28 filas de arriba: se tapa y se pone arriba del todo, a la altura de la X)
	draw_sprite_part_ext(sprite_index, image_index, 0, 0, 183, 1, camera_get_view_x(view_get_camera(0)) + 201 + global.vdx + men_px, vista_y(), 1, global.vdy + 28, c_white, 1)
	draw_sprite_part_ext(sprite_index, image_index, 0, 0, 183, 28, camera_get_view_x(view_get_camera(0)) + 201 + global.vdx + men_px, camera_get_view_y(view_get_camera(0)) - floor(global.vdy), 1, 1, c_white, 1)
	draw_sprite_part_ext(sprite_index, image_index, 0, 215, 183, 1, camera_get_view_x(view_get_camera(0)) + 201 + global.vdx + men_px, camera_get_view_y(view_get_camera(0)) + 216, 1, global.vdy, c_white, 1)
}

