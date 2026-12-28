// Ruedas del editor (objetos y sonidos): los circulitos de los lados con lo que hay en la página a la que llevan,
// y las animaciones de pasar de una página a otra y de una sección a otra.

// Botones de arriba: x de la sección _i estando elegida _sel (la elegida es la barra ancha, en 133)
function cab_x(_i, _sel)
{
	if (_i < _sel) return 133 - 28 * (_sel - _i)
	if (_i > _sel) return 260 + 28 * (_i - _sel - 1)
	return 133
}
function rueda_suave(_t)
{
	_t = clamp(_t, 0, 1)
	return _t * _t * (3 - 2 * _t)
}
// Sección (0-3) de una página (0-13) de la rueda de objetos
function rueda_seccion(_p)
{
	if (_p < 2) return 0
	if (_p < 3) return 1
	if (_p < 9) return 2
	return 3
}
// Se está animando el cambio de página de la rueda de objetos
function rueda_moviendo()
{
	if (!instance_exists(obj_panel_expand)) return false
	return obj_panel_expand.rt < 1
}
// Apunta qué cartas tiene cada página de la rueda de objetos (obj_panel_circle, al abrirla)
function rueda_apuntar()
{
	var _todas = [], _tipo = type, _spr = sprite_index, _img = image_index, _sel = image_selected
	var _cab = obj_panel_expand.header, _pag = obj_header.page
	for (var _p = 0; _p < 14; _p++)
	{
		event_user(_p)
		var _l = []
		with (obj_card_circle)
		{
			if (apuntada == 0)
			{
				apuntada = 1
				array_push(_l, [x - other.x, y - other.y, sprite_index, floor(image_index), disabled])
			}
		}
		with (obj_card_circle) instance_destroy()
		array_push(_todas, [_l, (sprite_index == spr_panel_circle_7) ? 7 : 8, floor(image_index), image_selected])
	}
	type = _tipo
	sprite_index = _spr
	image_index = _img
	image_selected = _sel
	obj_panel_expand.header = _cab
	obj_header.page = _pag
	posicion = obj_panel_expand.value - 1
	image_selected = _todas[posicion][3]   // lo del medio, desde que empieza a abrirse
	obj_panel_expand.paginas = _todas
}
// Página que hay al lado (-1 = ninguna). _n = cuántas hay si da la vuelta, 0 si no
function rueda_vecina(_son, _p, _d)
{
	var _q = _p + _d
	if (_son) return (_q + 8) mod 8
	if (_q < 0 || _q > 13) return -1
	return _q
}
// Dibuja la página _p con el centro en _cx, _cy. _e = tamaño (1 = la grande, 0.5 = el circulito).
// _f = 0 circulito transparente, 1 rueda normal. _c = tamaño de lo del medio
function rueda_pinta(_son, _p, _cx, _cy, _e, _f, _c, _a)
{
	if (_p < 0 || _e <= 0.01) exit
	var _ca = lerp(0.85, 1, _f) * _a, _cen = 0, _cs = -1, _ci = 0
	if (_son)
	{
		if (_f < 1) draw_sprite_ext(spr_rueda_sonidos_mini, _p, _cx, _cy, _e, _e, 0, c_white, (1 - _f) * _a)
		if (_f > 0) draw_sprite_ext(spr_rueda_sonidos_sin, _p, _cx, _cy, _e, _e, 0, c_white, _f * _a)
		var _l = obj_rueda_sonidos.cartas[_p], _s = obj_rueda_sonidos.sitios[_p]
		for (var _i = 0; _i < array_length(_l); _i++)
		{
			var _o = _s[_i]
			draw_sprite_ext(spr_cards_sounds, _l[_i], _cx + (_o[0] - 192) * _e, _cy + (_o[1] - 131) * _e, _e, _e, 0, c_white, _ca)
		}
		_cen = spr_rueda_sonidos_centro
		_ci = _p
		_cs = spr_cards_sounds
	}
	else
	{
		var _g = obj_panel_expand.paginas[_p]
		if (_f < 1) draw_sprite_ext(spr_rueda_mini, _p, _cx, _cy, _e, _e, 0, c_white, (1 - _f) * _a)
		if (_f > 0) draw_sprite_ext((_g[1] == 7) ? spr_panel_circle_7_sin : spr_panel_circle_sin, _g[2], _cx, _cy, _e, _e, 0, c_white, _f * _a)
		var _l = _g[0]
		for (var _i = 0; _i < array_length(_l); _i++)
		{
			var _o = _l[_i], _ox = _cx + _o[0] * _e, _oy = _cy + _o[1] * _e
			draw_sprite_ext(_o[2], _o[3], _ox, _oy, _e, _e, 0, c_white, _ca)
			if (_o[4] == 1) draw_sprite_ext(spr_card_circle_disabled, 0, _ox, _oy + 6 * _e, _e, _e, 0, c_white, _ca)
		}
		_cen = spr_panel_circle_centro
		_ci = _g[2]
		_cs = spr_cards_SMB
		if (instance_exists(obj_panel_circle)) _cs = obj_panel_circle.sprite_selected
	}
	if (_c <= 0.01) exit
	draw_sprite_ext(_cen, _ci, _cx, _cy, _c * _e, _c * _e, 0, c_white, 1)
	var _im = 0
	if (_son) _im = obj_rueda_sonidos.elegida
	else if (instance_exists(obj_panel_circle)) _im = obj_panel_circle.image_selected
	draw_sprite_ext(_cs, _im, _cx - 11 * _c * _e, _cy - 18 * _c * _e, _c * _e, _c * _e, 0, c_white, 1)
}
// La rueda pasando de la página _de a la _a: el circulito viene al medio y crece, la que estaba se va al otro lado
function rueda_anima(_son, _t, _de, _a, _dir, _x, _y)
{
	// si no es la página de al lado (se ha pulsado una sección lejana) sale puesta, sin animación
	if (rueda_vecina(_son, _de, 1) != _a && rueda_vecina(_son, _de, -1) != _a)
	{
		rueda_pinta(_son, rueda_vecina(_son, _a, -1), _x + 65, _y + 126, 0.5, 0, 0, 1)
		rueda_pinta(_son, rueda_vecina(_son, _a, 1), _x + 319, _y + 126, 0.5, 0, 0, 1)
		rueda_pinta(_son, _a, _x + 192, _y + 125, 1, 1, 1, 1)
		if (_son || _a > 0) draw_sprite(spr_next_before, 0, _x + 51, _y + 111)
		if (_son || _a < 13) draw_sprite(spr_next_before, 1, _x + 304, _y + 111)
		exit
	}
	_dir = (rueda_vecina(_son, _de, 1) == _a) ? 1 : -1   // viene del lado en el que estaba
	var _u = rueda_suave(_t / 0.72), _c = clamp((_t - 0.66) / 0.34, 0, 1)
	_c = _c * (1 + 0.6 * (1 - _c))   // lo del medio sale un pelín más grande y se asienta
	var _ini = _x + 192 + 127 * _dir, _fin = _x + 192 - 127 * _dir
	// los circulitos nuevo y viejo
	rueda_pinta(_son, rueda_vecina(_son, _de, -_dir), _fin, _y + 126, 0.5 * (1 - _u), 0, 0, 1 - _u)
	rueda_pinta(_son, rueda_vecina(_son, _a, _dir), _ini, _y + 126, 0.5 * _u, 0, 0, _u)
	// la que se va: si no va a quedarse de circulito, se encoge del todo
	var _queda = (rueda_vecina(_son, _a, -_dir) == _de)
	if (!_queda) rueda_pinta(_son, rueda_vecina(_son, _a, -_dir), _fin, _y + 126, 0.5 * _u, 0, 0, _u)
	rueda_pinta(_son, _de, lerp(_x + 192, _fin, _u), _y + 125 + _u, lerp(1, _queda ? 0.5 : 0, _u), 1 - _u, 0, 1)
	// la que viene
	rueda_pinta(_son, _a, lerp(_ini, _x + 192, _u), _y + 126 - _u, lerp(0.5, 1, _u), _u, _c, 1)
	// las flechitas no se mueven
	if (_son || _a > 0) draw_sprite(spr_next_before, 0, _x + 51, _y + 111)
	if (_son || _a < 13) draw_sprite(spr_next_before, 1, _x + 304, _y + 111)
}
// Un botón de arriba con ancho _w (22 = redondo, 121 = la barra elegida)
function cab_pinta(_barra, _boton, _i, _x, _y, _w)
{
	_x = round(_x)
	_w = round(_w)
	if (_w <= 22)
	{
		if (global.hd) draw_sprite_ext(_boton, _i, _x, _y + 2, 1, 1, 0, c_black, 0.22)
		draw_sprite(_boton, _i, _x, _y)
		exit
	}
	if (global.hd)
	{
		draw_sprite_part_ext(_barra, _i, 60, 0, 1, 22, _x + 10, _y + 2, _w - 20, 1, c_black, 0.22)
		draw_sprite_part_ext(_barra, _i, 0, 0, 10, 22, _x, _y + 2, 1, 1, c_black, 0.22)
		draw_sprite_part_ext(_barra, _i, 111, 0, 10, 22, _x + _w - 10, _y + 2, 1, 1, c_black, 0.22)
	}
	draw_sprite_part_ext(_barra, _i, 60, 0, 1, 22, _x + 10, _y, _w - 20, 1, c_white, 1)
	draw_sprite_part(_barra, _i, 0, 0, 10, 22, _x, _y)
	draw_sprite_part(_barra, _i, 111, 0, 10, 22, _x + _w - 10, _y)
	draw_sprite_part(_boton, _i, 4, 4, 14, 14, _x + round(lerp(4, 10, (_w - 22) / 99)), _y + 4)
}
// Los botones de arriba al cambiar de sección: la barra se hace redonda y luego crece la nueva
function cab_anima(_barra, _boton, _n, _t, _de, _a, _x, _y, _nde, _na)
{
	var _u1 = rueda_suave(_t / 0.45), _u2 = rueda_suave((_t - 0.4) / 0.6)
	var _bx = _x + lerp(cab_x(0, _de), cab_x(0, _a), rueda_suave(_t))
	draw_set_font(global.font_google)
	draw_set_color(tex_col("PanelCircleColor", make_colour_rgb(89, 15, 16)))
	draw_set_halign(fa_center)
	draw_set_valign(fa_top)
	for (var _i = 0; _i < _n; _i++)
	{
		var _w = 22
		if (_i == _de) _w = lerp(121, 22, _u1)
		if (_i == _a) _w = lerp(22, 121, _u2)
		cab_pinta(_barra, _boton, _i, _bx, _y, _w)
		if (_i == _de && _t < 0.2)
		{
			draw_set_alpha(1 - _t / 0.2)
			draw_text(round(_bx + _w / 2), _y + 4, _nde)
		}
		if (_i == _a && _t > 0.75)
		{
			draw_set_alpha((_t - 0.75) / 0.25)
			draw_text(round(_bx + _w / 2), _y + 4, _na)
		}
		draw_set_alpha(1)
		_bx += _w + 6
	}
	draw_set_halign(fa_left)
	draw_set_color(c_white)
}
