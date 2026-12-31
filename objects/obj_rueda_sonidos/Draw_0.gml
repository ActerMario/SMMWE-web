if (cerrando > 0) exit
var _x = camera_get_view_x(view_get_camera(0)), _y = camera_get_view_y(view_get_camera(0))
draw_sprite_ext(sprite_index, 0, vista_x(), vista_y(), vista_w() / 16, vista_h() / 16, 0, c_white, 1)
// Ruedecitas de las secciones de al lado
var _izq = (pag + 7) mod 8, _der = (pag + 1) mod 8
if (rt < 1) rueda_anima(true, rt, rde, pag, rdir, _x, _y)
else
{
	rueda_pinta(true, _izq, _x + 65, _y + 126, 0.5 * esc, 0, 0, 1)
	rueda_pinta(true, _der, _x + 319, _y + 126, 0.5 * esc, 0, 0, 1)
	var _d5 = 14.5 * (1 - esc)
	draw_sprite_ext(spr_next_before, 0, _x + 51 + _d5, _y + 111 + _d5, esc, esc, 0, c_white, 1)
	draw_sprite_ext(spr_next_before, 1, _x + 304 + _d5, _y + 111 + _d5, esc, esc, 0, c_white, 1)
}
// Rueda
if (rt >= 1)
{
if (esc < 1) rueda_pinta(true, pag, _x + 192, _y + 125, esc, 1, 1, 1)   // abriéndose, ya con sus sonidos
else
{
	draw_sprite_ext(spr_rueda_sonidos, dib[pag], _x + 192, _y + 125, 1, 1, 0, c_white, 1)
	var _c = cartas[pag], _s = sitios[pag]
	if (porcion >= 0 && objs[_c[porcion]] != -1)
		draw_sprite(spr_rueda_sonidos_porcion, primera[pag] + porcion, _x + 192, _y + 125)
	for (var _i = 0; _i < array_length(_c); _i++)
	{
		var _p = _s[_i]
		draw_sprite(spr_cards_sounds, _c[_i], _x + _p[0], _y + _p[1] - 6)
		if (objs[_c[_i]] == -1) draw_sprite(spr_card_circle_disabled, 0, _x + _p[0], _y + _p[1])
	}
	draw_sprite(spr_cards_sounds, elegida, _x + 181, _y + 107)
}
}
// Cabecera (pegada arriba también en ventanas altas)
_y -= global.vdy
if (rt < 1 && pag_sec[rde] != sec)
	cab_anima(spr_rueda_sonidos_cabecera, spr_rueda_sonidos_boton, 5, rt, pag_sec[rde], sec, _x, _y + 13, nombres[pag_sec[rde]], nombres[sec])
else
{
for (var _i = 0; _i < 5; _i++)
{
	if (_i == sec) continue
	var _bx = _x + boton_x(_i)
	if (global.hd) draw_sprite_ext(spr_rueda_sonidos_boton, _i, _bx, _y + 15, 1, 1, 0, c_black, 0.22)   // sombra de la 5.0.0
	draw_sprite(spr_rueda_sonidos_boton, _i, _bx, _y + 13)
	if (encima == "boton" && encima_v == _i) carro_esquinas(_bx, _y + 13, 22, 20)
}
if (global.hd) draw_sprite_ext(spr_rueda_sonidos_cabecera, sec, _x + 133, _y + 15, 1, 1, 0, c_black, 0.22)
draw_sprite(spr_rueda_sonidos_cabecera, sec, _x + 133, _y + 13)
draw_set_font(global.font_google)
draw_set_color(make_colour_rgb(89, 15, 16))
draw_set_halign(fa_center)
draw_set_valign(fa_top)
draw_text(_x + 133 + 60, _y + 17, nombres[sec])
}
draw_set_halign(fa_left)
// Puntitos: en qué página de la sección estás
var _cols = [make_colour_rgb(255, 194, 1), make_colour_rgb(247, 87, 45), make_colour_rgb(143, 204, 0), make_colour_rgb(206, 115, 214), make_colour_rgb(79, 107, 209)]
var _col = _cols[sec], _num = 0
for (var _i = 0; _i < 8; _i++) { if (pag_sec[_i] == sec) _num++ }
if (_num > 1)
{
	for (var _i = 0; _i < _num; _i++)
	{
		var _es = (pag_ini[sec] + _i == pag), _r = _es ? 2 : 1
		if (global.hd)
		{
			var _hx = _x + 133 + 60 - (_num - 1) * 6 + _i * 12
			draw_sprite_ext(spr_punto_rueda, 0, _hx, _y + 41, 1, 1, 0, c_black, _es ? 0.22 : 0.1)
			draw_sprite_ext(spr_punto_rueda, 0, _hx, _y + 40, 1, 1, 0, _col, _es ? 1 : 0.45)
			continue
		}
		var _cx = _x + 133 + 60 - (_num - 1) * 4 + _i * 8, _cy = _y + 40
		draw_set_color(_es ? _col : merge_colour(_col, c_black, 0.35))
		draw_rectangle(_cx - _r, _cy - 1, _cx + _r, _cy + 1, false)
		draw_rectangle(_cx - _r + 1, _cy - _r, _cx + _r - 1, _cy + _r, false)
	}
}
draw_set_color(c_white)
draw_sprite(spr_button_close, 0, _x + cerrar_x(), _y + global.vdy + cerrar_y())
