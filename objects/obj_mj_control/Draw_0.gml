// Animación de muerte de los que reaparecen (como obj_deadmario, sin reiniciar el nivel)
for (var i = 0; i < array_length(muertes); i++) 
{
	jug_j = muertes[i].j   // (con el personaje y la ropa de quien ha muerto)
	skin_dibujar(muertes[i].s, muertes[i].img, round(muertes[i].x), muertes[i].y, 1, 1, 0, c_white, 1)
}
// Encima de cada Mario, el número de jugador con su color
if (!global.mj_activo || instance_exists(obj_menu_pausa) || instance_exists(obj_settings_panel)) exit
var _cols = [make_colour_rgb(228, 32, 32), make_colour_rgb(20, 176, 30), make_colour_rgb(24, 84, 222), make_colour_rgb(238, 84, 160)]
// En red, durante la cuenta atrás: barrera de salida (rayas amarillas) delante de los jugadores
var _t_cuenta = (global.mp_cuenta >= 0) ? web_mp_frame() - global.mp_cuenta : -1
if (global.mp_red && _t_cuenta < MP_CUENTA && instance_exists(obj_mario))
{
	var _bx = -100000, _by1 = 100000, _by2 = -100000
	with (obj_mario) if (visible) { _bx = max(_bx, bbox_right); _by1 = min(_by1, bbox_top); _by2 = max(_by2, bbox_bottom) }
	if (_bx > -100000)
	{
		// Fija desde que empieza la cuenta atrás (antes, delante del que va más adelantado)
		_bx = (global.mp_cuenta >= 0) ? global.mp_barrera : _bx + 6
		// Fija desde que empieza la cuenta atrás: raya de arriba (techo) y raya vertical delante
		var _ty = (global.mp_cuenta >= 0) ? global.mp_techo : _by1 - 20, _cx0 = camera_get_view_x(view_get_camera(0))
		draw_set_colour(make_colour_rgb(255, 214, 0))
		for (var _dx = _bx - 4; _dx > _cx0 - 8; _dx -= 10) draw_rectangle(_dx - 5, _ty, _dx, _ty + 1, false)
		var _yb = (global.mp_cuenta >= 0) ? global.mp_suelo : _by2
		for (var _dy = _ty; _dy < _yb; _dy += 10) draw_rectangle(_bx, _dy, _bx + 1, _dy + 5, false)
	}
}
draw_set_font(global.font_google)
draw_set_halign(fa_center); draw_set_valign(fa_bottom)
with (obj_mario)
{
	if (!visible || !variable_instance_exists(id, "mj_j")) continue
	var _pj = global.mj_jug[mj_j].pj
	// Justo encima del píxel más alto del sprite (se dibuja en y + 1); la punta de la flecha queda
	// a un píxel del dibujo
	var _arriba = suave_y(y) + 1 + (sprite_get_bbox_top(jug_spr(sprite_index)) - sprite_get_yoffset(jug_spr(sprite_index))) * abs(image_yscale)
	var _ty = _arriba - 6
	// En red: tu personaje lleva una flecha naranja encima (los demás, su número)
	if (global.mp_red && global.mj_jug[mj_j].pad == MJ_RED_LOCAL)
	{
		var _nar = make_colour_rgb(255, 150, 20)
		draw_set_colour(c_black)
		draw_triangle(x - 6, _arriba - 9, x + 6, _arriba - 9, x, _arriba - 1, false)
		draw_rectangle(x - 3, _arriba - 15, x + 3, _arriba - 8, false)
		draw_set_colour(_nar)
		draw_triangle(x - 5, _arriba - 8, x + 5, _arriba - 8, x, _arriba - 2, false)
		draw_rectangle(x - 2, _arriba - 14, x + 2, _arriba - 8, false)
		continue
	}
	draw_set_colour(c_black)
	draw_text(x + 1, _ty + 1, "J" + string(mj_j + 1))
	draw_set_colour(_cols[_pj])
	draw_text(x, _ty, "J" + string(mj_j + 1))
	draw_triangle(x - 3, _ty + 1, x + 3, _ty + 1, x, _ty + 4, false)
}
draw_set_valign(fa_top); draw_set_halign(fa_left); draw_set_colour(c_white)
// En red: menú de pausa (sin congelar el juego)
mp_pausa_dibujar()
