// Comentarios de los niveles de Niveles Mundiales, como en SMM2 (4.0.0). La ventana es obj_comentarios (verlos desde
// la ficha y ponerlos desde la pausa) y los globos de dentro del nivel, obj_com_nivel. Servidor: comentarios.js
// Un comentario: { id, type (0 texto, 1 dibujo, 2 sello), body, emotion (0-5), x, y, zone, author... }
// Un dibujo (lienzo de 320 x 180) va en letras: "!" empieza un trazo, luego color, grosor, el primer punto (4 letras)
// y los demás como distancia al anterior (2 letras)
#macro COM_GOMA 17

function com_colores() {
	static _c = [c_black, make_colour_rgb(112, 112, 112), make_colour_rgb(190, 190, 190), c_white, make_colour_rgb(232, 32, 32), make_colour_rgb(255, 120, 32),
		make_colour_rgb(255, 208, 0), make_colour_rgb(255, 240, 150), make_colour_rgb(144, 216, 32), make_colour_rgb(16, 144, 56), make_colour_rgb(48, 208, 200),
		make_colour_rgb(80, 184, 255), make_colour_rgb(24, 72, 216), make_colour_rgb(128, 56, 192), make_colour_rgb(255, 128, 192), make_colour_rgb(255, 208, 168), make_colour_rgb(136, 72, 24)]
	return _c
}
function com_grosores() { static _g = [1.5, 3, 5.5, 10, 5, 10, 18]; return _g }   // radios: cuatro lápices y tres gomas

function com_punto(_x, _y, _r) { draw_circle(_x, _y, _r, false) }
function com_trazo(_x1, _y1, _x2, _y2, _r) {
	var _n = max(1, ceil(point_distance(_x1, _y1, _x2, _y2) / max(1, _r * 0.5)))
	for (var i = 0; i <= _n; i++) com_punto(lerp(_x1, _x2, i / _n), lerp(_y1, _y2, i / _n), _r)
}
// Pinta un dibujo en la superficie que esté puesta (320 x 180)
function com_dibujo_pinta(_t) {
	draw_clear(c_white)
	var _n = string_byte_length(_t), _b = buffer_create(_n + 1, buffer_fixed, 1), _col = com_colores(), _gr = com_grosores()
	buffer_write(_b, buffer_text, _t)
	draw_set_alpha(1)
	var i = 0
	while (i < _n)
	{
		if (buffer_peek(_b, i, buffer_u8) != 33 || i + 7 > _n) { i++; continue }
		var _c = buffer_peek(_b, i + 1, buffer_u8) - 35, _g = clamp(buffer_peek(_b, i + 2, buffer_u8) - 35, 0, 6), _r = _gr[_g]
		draw_set_colour((_c >= 0 && _c < COM_GOMA) ? _col[_c] : c_white)
		var _x = (buffer_peek(_b, i + 3, buffer_u8) - 35) * 92 + buffer_peek(_b, i + 4, buffer_u8) - 35
		var _y = (buffer_peek(_b, i + 5, buffer_u8) - 35) * 92 + buffer_peek(_b, i + 6, buffer_u8) - 35
		com_punto(_x, _y, _r)
		i += 7
		while (i + 1 < _n)
		{
			var _p = buffer_peek(_b, i, buffer_u8), _q = buffer_peek(_b, i + 1, buffer_u8)
			if (_p == 33 || _q == 33) break
			var _nx = _x + _p - 80, _ny = _y + _q - 80
			com_trazo(_x, _y, _nx, _ny, _r)
			_x = _nx
			_y = _ny
			i += 2
		}
	}
	buffer_delete(_b)
	draw_set_colour(c_white)
}
function com_letra2(_v) { return chr(35 + (_v div 92)) + chr(35 + (_v mod 92)) }
// Los trazos ([color, grosor, x, y, x, y...]) en letras
function com_dibujo_texto(_trazos) {
	var _s = ""
	for (var i = 0; i < array_length(_trazos); i++)
	{
		var _t = _trazos[i], _x = _t[2], _y = _t[3]
		_s += "!" + chr(35 + _t[0]) + chr(35 + _t[1]) + com_letra2(_x) + com_letra2(_y)
		for (var k = 4; k + 1 < array_length(_t); k += 2)
		{
			while (_x != _t[k] || _y != _t[k + 1])
			{
				var _dx = clamp(_t[k] - _x, -45, 45), _dy = clamp(_t[k + 1] - _y, -45, 45)
				_s += chr(80 + _dx) + chr(80 + _dy)
				_x += _dx
				_y += _dy
			}
		}
	}
	return _s
}
// Los dibujos ya hechos se guardan (por número de comentario); com_olvida los suelta
function com_dibujo_spr(_c) {
	if (!variable_global_exists("com_dib")) global.com_dib = {}
	var _k = "d" + string(_c.id), _s = global.com_dib[$ _k]
	if (is_undefined(_s) || !sprite_exists(_s))
	{
		var _su = surface_create(320, 180)
		surface_set_target(_su)
		com_dibujo_pinta(string(_c.body))
		surface_reset_target()
		camera_apply(view_camera[0])
		_s = sprite_create_from_surface(_su, 0, 0, 320, 180, false, false, 0, 0)
		surface_free(_su)
		global.com_dib[$ _k] = _s
	}
	return _s
}
function com_olvida() {
	if (!variable_global_exists("com_dib")) exit
	var _n = variable_struct_get_names(global.com_dib)
	for (var i = 0; i < array_length(_n); i++)
	{
		var _s = global.com_dib[$ _n[i]]
		if (sprite_exists(_s)) sprite_delete(_s)
	}
	global.com_dib = {}
}
function com_sello(_n) { return clamp(_n, 0, 11) + ((global.idioma == 0) ? 0 : 12) }
// Lo que dice: caja de 96 x 54 con la esquina en (_x, _y)
function com_contenido(_c, _x, _y, _k) {
	if (_c.type == 1) draw_sprite_ext(com_dibujo_spr(_c), 0, _x, _y, 0.3 * _k, 0.3 * _k, 0, c_white, draw_get_alpha())
	else if (_c.type == 2) draw_sprite_ext(spr_com_sellos, com_sello(real(_c.body)), _x, _y, 0.3 * _k, 0.3 * _k, 0, c_white, draw_get_alpha())
	else
	{
		draw_set_colour(c_white)
		px_caja(_x, _y, 96 * _k, 54 * _k)
		if (_k < 0.95) exit   // (creciendo)
		draw_set_font(global.font_google)
		draw_set_halign(fa_center); draw_set_valign(fa_middle)
		draw_set_colour(make_colour_rgb(60, 40, 40))
		texto_en_caja(_x + 48, _y + 28, string_hash_to_newline(string(_c.body)), 11, 90, 50)
		draw_set_halign(fa_left); draw_set_valign(fa_top)
	}
}
function com_cara(_e, _x, _y, _k) {
	static _f = [make_colour_rgb(150, 150, 160), make_colour_rgb(255, 170, 30), make_colour_rgb(240, 90, 130), make_colour_rgb(70, 170, 230), make_colour_rgb(130, 110, 200), make_colour_rgb(220, 60, 50)]
	_e = clamp(_e, 0, 5)
	draw_set_colour(c_white); px_circulo(_x, _y, 8 * _k, false)
	draw_set_colour(_f[_e]); px_circulo(_x, _y, 7 * _k, false)
	draw_sprite_ext(spr_com_caras, _e, _x, _y, 0.2 * _k, 0.2 * _k, 0, c_white, draw_get_alpha())
}
function com_hace(_t, _ahora) {
	var _m = max(0, (_ahora - _t) div 60)
	if (_m < 60) return tr("Hace " + string(_m) + " min", string(_m) + " min ago", "Há " + string(_m) + " min", string(_m) + " min fa", string(_m) + "分钟前")
	var _h = _m div 60
	if (_h < 24) return tr("Hace " + string(_h) + " h", string(_h) + " h ago", "Há " + string(_h) + " h", string(_h) + " h fa", string(_h) + "小时前")
	var _d = _h div 24
	if (_d == 1) return tr("Hace 1 día", "1 day ago", "Há 1 dia", "1 giorno fa", "1天前")
	if (_d < 366) return tr("Hace " + string(_d) + " días", string(_d) + " days ago", "Há " + string(_d) + " dias", string(_d) + " giorni fa", string(_d) + "天前")
	return tr("Hace más de un año", "Over a year ago", "Há mais de um ano", "Più di un anno fa", "一年多前")
}

// ¿Se puede comentar este nivel? (uno de Niveles Mundiales, jugando solo)
function com_hay() { return global.nm_play == 1 && is_string(global.level_id) && string_length(global.level_id) == 11 && !global.mj_activo }
// Comentarios sí / no (los globos de dentro del nivel): se recuerda
function com_ver_archivo() { return working_directory + "comentarios_ver.dat" }
function com_ver_leer() {
	if (variable_global_exists("com_ver")) return global.com_ver
	global.com_ver = 1
	if (file_exists(com_ver_archivo()))
	{
		var _f = file_text_open_read(com_ver_archivo())
		if (file_text_read_string(_f) == "0") global.com_ver = 0
		file_text_close(_f)
	}
	return global.com_ver
}
function com_ver_poner(_v) {
	global.com_ver = _v
	var _f = file_text_open_write(com_ver_archivo())
	file_text_write_string(_f, string(_v))
	file_text_close(_f)
}
// Abrir la lista (desde la ficha) o la pantalla de poner uno (desde la pausa)
function com_abre(_n) {
	if (instance_exists(obj_comentarios)) exit
	with (instance_create_depth(0, 0, depth - 120, obj_comentarios))
	{
		codigo = _n.code
		com_pide(0)
	}
}
function com_abre_poner(_foto, _x, _y, _z) {
	if (instance_exists(obj_comentarios)) exit
	with (instance_create_depth(0, 0, depth - 50, obj_comentarios))
	{
		codigo = global.level_id
		modo = "poner"
		foto = _foto
		px = _x
		py = _y
		pz = _z
	}
}
// Los del nivel que se está jugando se piden una vez (al morir se vuelve a empezar la sala, pero la lista ya está)
function com_nivel_empieza() {
	if (room != rm_guardabot_play || !com_hay() || instance_exists(obj_com_nivel)) exit
	instance_create_depth(0, 0, -14, obj_com_nivel)
}

// ---- Estadísticas de la ficha: intentos, vidas perdidas y partidas en red. Se juntan y se mandan al volver a Niveles Mundiales ----
function est_suma(_k) {
	if (!variable_global_exists("est")) global.est = { tries: 0, deaths: 0, vs_plays: 0, vs_wins: 0, co_plays: 0, co_clears: 0 }
	global.est[$ _k] += 1
}
function est_envia() {
	if (!variable_global_exists("est") || !online_logged_in()) exit
	var _e = global.est
	if (_e.tries + _e.deaths + _e.vs_plays + _e.co_plays == 0) exit
	online_request("POST", "/api/me/stats", _e)
	global.est = { tries: 0, deaths: 0, vs_plays: 0, vs_wins: 0, co_plays: 0, co_clears: 0 }
}
