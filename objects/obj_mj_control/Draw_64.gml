if (instance_exists(obj_settings_panel) || (global.mp_red && global.mp_pausa > 0)) exit   // los ajustes (desde la pausa en red) van por encima
var _gw = display_get_gui_width(), _gh = display_get_gui_height()
// En red: cuenta atrás 3, 2, 1, ¡ADELANTE! en el centro de la pantalla
if (global.mp_red && global.mp_cuenta >= 0)
{
	var _t = web_mp_frame() - global.mp_cuenta
	if (_t >= 0 && _t < MP_CUENTA + 60)
	{
		var _txt = (_t < MP_CUENTA) ? string(3 - (_t div 60)) : tr("¡ADELANTE!", "GO!", "VAI!", "VIA!", "出发！")
		var _fase = (_t < MP_CUENTA) ? (_t mod 60) : (_t - MP_CUENTA)
		var _s = (pantalla_gk()) * ((_t < MP_CUENTA) ? 4 : 3) * (1 + max(0, 6 - _fase) * 0.08)
		draw_set_font(global.font_google)
		draw_set_halign(fa_center); draw_set_valign(fa_middle)
		draw_set_colour(c_black)
		for (var _o = 0; _o < 8; _o++)
			draw_text_transformed(_gw / 2 + lengthdir_x(_s * 1.2, _o * 45), _gh / 2 + lengthdir_y(_s * 1.2, _o * 45), _txt, _s, _s, 0)
		draw_set_colour(make_colour_rgb(255, 214, 0))
		draw_text_transformed(_gw / 2, _gh / 2, _txt, _s, _s, 0)
		// Competitivo: aviso arriba mientras dura la cuenta atrás
		if (!is_undefined(global.mp_sala) && global.mp_sala.modo == "comp" && _t < MP_CUENTA)
		{
			var _k = pantalla_gk(), _av = tr("¡Gana quien llegue primero a la meta!", "First to the goal wins!", "Ganha quem chegar primeiro à meta!", "Vince chi arriva prima al traguardo!", "先到终点者获胜！")
			draw_set_alpha(0.8); draw_set_colour(make_colour_rgb(40, 48, 60))
			draw_roundrect_ext(_gw / 2 - 120 * _k, 6 * _k, _gw / 2 + 120 * _k, 26 * _k, 8 * _k, 8 * _k, false)
			draw_set_alpha(1); draw_set_colour(c_white)
			draw_text_transformed(_gw / 2, 16 * _k, _av, _k, _k, 0)
		}
		draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
	}
}
// Rayas negras entre las vistas de la pantalla dividida
// En red: los jugadores que no salen en tu pantalla, en el borde con un círculo blanco con el borde de
// su color, su cara y una flechita hacia donde están
if (global.mp_red && !instance_exists(obj_mariostart))
{
	var _k = pantalla_gk(), _c0 = view_get_camera(0)
	var _vx = vista_dib_x, _vy = vista_dib_y, _vw = camera_get_view_width(_c0), _vh = camera_get_view_height(_c0)
	var _cols = [make_colour_rgb(228, 32, 32), make_colour_rgb(20, 176, 30), make_colour_rgb(24, 84, 222), make_colour_rgb(238, 84, 160)]
	with (obj_mario)
	{
		if (!visible || !variable_instance_exists(id, "mj_j") || global.mj_jug[mj_j].pad == MJ_RED_LOCAL) continue
		var _px = x, _py = (bbox_top + bbox_bottom) / 2
		if (_px >= _vx && _px <= _vx + _vw && _py >= _vy && _py <= _vy + _vh) continue
		var _ix = clamp(_px, _vx + 18, _vx + _vw - 18), _iy = clamp(_py, _vy + 18, _vy + _vh - 18)
		var _gx = round((_ix - _vx + global.pant_dx) * _k), _gy = round((_iy - _vy + global.pant_dy) * _k)
		var _dir = point_direction(_ix, _iy, _px, _py)
		var _pj = clamp(global.mj_jug[mj_j].pj, 0, 3), _col = _cols[_pj]
		// Flechita del color del personaje, por fuera del círculo
		// (la base va por dentro del borde, así la flecha sale pegada al círculo)
		var _r = 11 * _k
		draw_set_colour(_col)
		draw_triangle(_gx + lengthdir_x(19 * _k, _dir), _gy + lengthdir_y(19 * _k, _dir),
			_gx + lengthdir_x(_r, _dir + 38), _gy + lengthdir_y(_r, _dir + 38),
			_gx + lengthdir_x(_r, _dir - 38), _gy + lengthdir_y(_r, _dir - 38), false)
		// Círculo: borde de color y blanco dentro

		draw_circle(_gx, _gy, 12 * _k, false)
		draw_set_colour(c_white)
		draw_circle(_gx, _gy, 10 * _k, false)
		// La cara no ocupa toda la imagen (20x20): se centra por lo que se ve de cada personaje
		var _cc = [[10, 10.5], [10, 10.5], [10, 10], [10, 10]][_pj], _fs = 0.8 * _k
		draw_sprite_ext(spr_nm_player, _pj, round(_gx - _cc[0] * _fs), round(_gy - _cc[1] * _fs), _fs, _fs, 0, c_white, 1)
	}
	draw_set_colour(c_white)
}
// Chat (en red): los últimos mensajes abajo a la izquierda; cada uno se va a los 10 segundos
if (global.mp_red && array_length(global.mp_chat) > 0)
{
	var _k = pantalla_gk(), _ahora = get_timer() / 1000, _ly = _gh - 8 * _k
	if (!is_undefined(chat_txt)) _ly -= 14 * _k
	var _ccol = [make_colour_rgb(255, 90, 90), make_colour_rgb(80, 220, 90), make_colour_rgb(110, 160, 255), make_colour_rgb(255, 130, 200)]
	draw_set_font(global.font_google)
	draw_set_halign(fa_left); draw_set_valign(fa_bottom)
	for (var i = array_length(global.mp_chat) - 1; i >= 0; i--)
	{
		var _m = global.mp_chat[i], _edad = _ahora - _m.t
		if (_edad > 10000) continue
		var _al = clamp((10000 - _edad) / 1000, 0, 1)
		var _nom = _m.n + ": ", _wn = string_width(_nom) * _k * 0.75, _wt = string_width(_m.txt) * _k * 0.75
		draw_set_alpha(0.55 * _al); draw_set_colour(c_black)
		draw_rectangle(4 * _k, _ly - 10 * _k, 8 * _k + _wn + _wt, _ly + 1 * _k, false)
		draw_set_alpha(_al)
		draw_set_colour(_ccol[_m.pj])
		draw_text_transformed(6 * _k, _ly, _nom, _k * 0.75, _k * 0.75, 0)
		draw_set_colour(c_white)
		draw_text_transformed(6 * _k + _wn, _ly, _m.txt, _k * 0.75, _k * 0.75, 0)
		_ly -= 12 * _k
	}
	draw_set_alpha(1); draw_set_colour(c_white); draw_set_valign(fa_top)
}
// Lo que estás escribiendo en el chat (PC y Android)
if (global.mp_red && !is_undefined(chat_txt))
{
	var _k = pantalla_gk(), _ly = _gh - 6 * _k
	var _tx = (chat_txt == "") ? tr("Escribe y pulsa Enter", "Type and press Enter", "Escreva e pressione Enter", "Scrivi e premi Invio", "输入后按回车") : chat_txt + ((((get_timer() div 400000) mod 2) == 0) ? "|" : "")
	draw_set_font(global.font_google)
	draw_set_halign(fa_left); draw_set_valign(fa_bottom)
	draw_set_alpha(0.75); draw_set_colour(c_black)
	draw_rectangle(4 * _k, _ly - 11 * _k, max(120 * _k, 8 * _k + string_width(_tx) * _k * 0.75), _ly + 1 * _k, false)
	draw_set_alpha((chat_txt == "") ? 0.6 : 1); draw_set_colour(c_white)
	draw_text_transformed(6 * _k, _ly, _tx, _k * 0.75, _k * 0.75, 0)
	draw_set_alpha(1); draw_set_valign(fa_top)
}
if (!split) exit
draw_set_colour(c_black)
draw_rectangle(_gw / 2 - 1, 0, _gw / 2 + 1, _gh, false)
if (array_length(global.mj_jug) > 2) draw_rectangle(0, _gh / 2 - 1, _gw, _gh / 2 + 1, false)
draw_set_colour(c_white)
