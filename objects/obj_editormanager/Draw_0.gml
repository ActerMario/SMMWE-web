var offsetx;
if instance_exists(obj_erase)
{
    if (obj_erase.active == 1 && zoom == 0)
        draw_sprite_stretched(spr_bg_goma_de_borrar, anim_goma, vista_x(), vista_y(), vista_w(), vista_h())
}
var _prx = camera_get_view_x(view_get_camera(0)) + camera_get_view_width(view_get_camera(0)) - 35 + obj_cursor.anim_right + global.vdx
draw_sprite_part_ext(spr_panel_right, 0, 0, 0, 35, 60, _prx, vista_y(), 1, 1, c_white, 1)
draw_sprite_part_ext(spr_panel_right, 0, 0, 60, 35, 156, _prx, vista_y() + 60, 1, (156 + 2 * global.vdy) / 156, c_white, 1)
draw_sprite_ext(spr_banner, 0, vista_x(), (camera_get_view_y(view_get_camera(0)) - obj_cursor.anim_top - global.vdy), vista_w() / camera_get_view_width(view_get_camera(0)), 1, 0, c_white, 1)

if (instance_exists(obj_erase) && obj_erase.active == 1 && zoom == 0){
	if global.idioma = 1
		offsetx = string_width(scr_language(156))
	else if global.idioma = 2
		offsetx = (string_width(scr_language(156)) - 23)
	else if global.idioma = 3
		offsetx = 16
	else if global.idioma = 4
		offsetx = (string_width(scr_language(156)) - 12)
	else
		offsetx = 0
    draw_sprite(spr_minitabs_en, 3, ((camera_get_view_x(view_get_camera(0)) + 60) - obj_cursor.anim_left - global.vdx), ((camera_get_view_y(view_get_camera(0)) + 34) - obj_cursor.anim_top - global.vdy))
	draw_set_font(global.font_google);
	draw_set_color(c_white);
	draw_set_halign(fa_left);
	draw_text(((camera_get_view_x(view_get_camera(0)) + 27) + sprite_get_width(spr_minitabs_en)/2 + offsetx - obj_cursor.anim_left - global.vdx), ((camera_get_view_y(view_get_camera(0)) + 33) - obj_cursor.anim_top - global.vdy), scr_language(156))
}
draw_set_halign(fa_left);