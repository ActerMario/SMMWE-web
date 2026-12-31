var _vx = vista_x(), _vy = vista_y(), _vw = vista_w(), _vh = vista_h(), cx = _vx + global.vdx, cy = _vy + global.vdy, _r = -1
draw_set_alpha(1)
if (fase == 1 || (fase == 2 && t < 1))
{
	draw_set_colour(c_black); px_caja(_vx - 1, _vy - 1, _vw + 2, _vh + 2)
	draw_set_colour(make_colour_rgb(18, 18, 18))
	for (var _i = cx - floor((cx - _vx) / 16) * 16; _i < _vx + _vw; _i += 16) px_caja(_i, _vy, 0.5, _vh)
	for (var _i = cy - floor((cy - _vy) / 16) * 16; _i < _vy + _vh; _i += 16) px_caja(_vx, _i, _vw, 0.5)
	draw_set_colour(c_white)
	tactil_dibuja(3, true)
	// Reiniciar | Guardar
	draw_set_colour(c_white); px_roundrect(cx + 129, _vy - 14, cx + 255, _vy + 18.5, 14, 14, false)
	draw_set_colour(make_colour_rgb(40, 40, 40)); px_caja(cx + 191.75, _vy, 0.5, 18.5)
	draw_set_font(global.font_google); draw_set_halign(fa_center); draw_set_valign(fa_middle)
	draw_text(cx + 161, _vy + 9.5 + texto_dy(), txt_rei)
	draw_text(cx + 223, _vy + 9.5 + texto_dy(), txt_gua)
	// Ancho, alto y opacidad del último botón tocado
	draw_set_halign(fa_left)
	for (var _i = 0; _i < 3; _i++)
	{
		var _v = barra_valor(_i), _y = _vy + 33 + _i * 16, _k = 150 + 84 * _v
		draw_set_colour(make_colour_rgb(200, 200, 200)); px_roundrect(cx + 148, _y - 1.25, cx + 236, _y + 1.25, 2, 2, false)
		draw_set_colour(make_colour_rgb(237, 75, 92)); px_roundrect(cx + 148, _y - 1.25, cx + _k, _y + 1.25, 2, 2, false)
		draw_set_colour((barra == _i) ? make_colour_rgb(255, 160, 0) : make_colour_rgb(255, 0, 0)); px_ovalo(cx + _k - 4, _y - 4, 8, 8, false)
		draw_set_colour(make_colour_rgb(140, 24, 30)); draw_text(cx + 239, _y + texto_dy(), string(round(_v * 100)) + "%")
	}
	draw_set_valign(fa_top); draw_set_colour(c_white)
	if (hover != "" && fase == 1)
	{
		var _x0 = cx + ((hover == "guardar") ? 192 : 129)
		anim += 0.3
		esquina_hover(spr_nm_buttons_hover, anim, _x0 + 1, _vy + 1, 1, 1, 0, c_white, 1)
		esquina_hover(spr_nm_buttons_hover, anim, _x0 + 62, _vy + 1, 1, 1, 270, c_white, 1)
		esquina_hover(spr_nm_buttons_hover, anim, _x0 + 1, _vy + 18, 1, 1, 90, c_white, 1)
		esquina_hover(spr_nm_buttons_hover, anim, _x0 + 62, _vy + 18, 1, 1, 180, c_white, 1)
	}
}
// Paso en círculo
if (fase == 0) _r = 260 * (1 - t / 13)
else if (fase == 2) _r = 260 * (t / 15)
if (_r >= 0)
{
	draw_set_colour(c_black)
	draw_primitive_begin(pr_trianglestrip)
	for (var _i = 0; _i <= 48; _i++)
	{
		var _a = _i * 7.5
		draw_vertex(cx + 192 + lengthdir_x(max(0, _r), _a), cy + 108 + lengthdir_y(max(0, _r), _a))
		draw_vertex(cx + 192 + lengthdir_x(700, _a), cy + 108 + lengthdir_y(700, _a))
	}
	draw_primitive_end()
	draw_set_colour(c_white)
}
