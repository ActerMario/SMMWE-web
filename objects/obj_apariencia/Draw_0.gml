if (panel5_antes()) exit   // (scr_anim_hover)
var offset;
if global.idioma = 3
	offset = 15
else
	offset = 0
draw_sprite_ext(sprite_index, image_index, (camera_get_view_x(view_get_camera(0)) - global.vdx), (camera_get_view_y(view_get_camera(0)) - global.vdy), 1, 1, 0, c_white, 1);
draw_set_color(c_white);
draw_set_font(global.font_google);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
if text = 1
{
	draw_text((x + (sprite_width / 2) + offset) , y + 37, scr_language(80))
	// La barra de abajo, con el nombre que le da SMM2 (Edit_MainPage_00, T_Sikin_00)
	// (a la izquierda y más pequeño que el título: su letra mide 0.572 de la de T_ContentName_00)
	draw_set_valign(fa_middle)
	draw_text_transformed(camera_get_view_x(view_get_camera(0)) - global.vdx + 69.7, camera_get_view_y(view_get_camera(0)) - global.vdy + 131.5 + texto_dy() * 0.6, tr("Especiales", "Extra Game Styles", "Especiais", "Extra", "特别风格"), 0.6, 0.6, 0)
}
draw_set_halign(fa_left);
draw_set_valign(fa_left);
