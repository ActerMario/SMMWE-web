trans5_dibuja()   // cambio de apariencia o entorno (scr_anim_hover)
if (global.vdy > 0)   // en 4:3 solo se estira el centro, para que siga pegado a la barra de arriba
{
	var _px = camera_get_view_x(view_get_camera(0)) - obj_cursor.anim_left - global.vdx, _py = vista_y() + 36
	draw_sprite_part_ext(sprite_index, image_index, 0, 0, 56, 20, _px, _py, 1, 1, c_white, 1)
	draw_sprite_part_ext(sprite_index, image_index, 0, 20, 56, 101, _px, _py + 20, 1, (101 + 2 * global.vdy) / 101, c_white, 1)
	draw_sprite_part_ext(sprite_index, image_index, 0, 121, 56, 25, _px, _py + 121 + 2 * global.vdy, 1, 1, c_white, 1)   // la franja de la música y Mario
	exit
}
draw_sprite_ext(sprite_index, image_index, (camera_get_view_x(view_get_camera(0)) - obj_cursor.anim_left - global.vdx), vista_y(), 1, vista_h() / camera_get_view_height(view_get_camera(0)), 0, c_white, 1)


