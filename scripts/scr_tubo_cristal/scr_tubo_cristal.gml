// Tubo transparente de 3D World (el Clear Pipe de Super Mario Maker 2).
//   obj_tubot_res: el del editor. ruta = un paso de 16 por letra (R, U, L, D) de una boca a la otra; x, y = esquina de la primera boca
//   obj_tubot: el de jugar (la parte de detrás y los que viajan); obj_tubot_luz: el cristal de delante; obj_tubot_sol: lo macizo
// Como en SMM2: dos bloques de ancho, curvas de 2x2, hasta 36 tramos, se viaja a 3 píxeles por fotograma, cada
// curva dura 9 fotogramas, se sale 8 píxeles más allá de la boca, y con la salida tapada se da la vuelta.

#macro TUBOT_TRAMOS 36
#macro TUBOT_PASOS 240
#macro TUBOT_VEL 3
#macro TUBOT_CURVA 27

function tubot_dir(_c) { return string_pos(_c, "RULD") - 1 }
function tubot_dx(_d) { if (_d == 0) return 1; if (_d == 2) return -1; return 0 }
function tubot_dy(_d) { if (_d == 3) return 1; if (_d == 1) return -1; return 0 }
function tubot_paso_en(_r, _i) { return tubot_dir(string_char_at(_r, _i + 1)) }
// Centro de la primera boca (en el borde) según la esquina, y al revés
function tubot_boca(_x, _y, _d) {
	if (_d == 3) return [_x + 16, _y]
	if (_d == 1) return [_x + 16, _y + 16]
	if (_d == 0) return [_x, _y + 16]
	return [_x + 16, _y + 16]
}
function tubot_esquina(_px, _py, _d) {
	if (_d == 3) return [_px - 16, _py]
	if (_d == 1) return [_px - 16, _py - 16]
	if (_d == 0) return [_px, _py - 16]
	return [_px - 16, _py - 16]
}
// Las piezas del camino: [cuadro, centro x, centro y, izquierda, arriba, ancho, alto]
function tubot_piezas(_px, _py, _ruta) {
	var _l = [], _n = string_length(_ruta), _x = _px, _y = _py, _i = 0
	while (_i < _n)
	{
		var _d = tubot_paso_en(_ruta, _i), _dx = tubot_dx(_d), _dy = tubot_dy(_d), _e = (_i + 1 < _n) ? tubot_paso_en(_ruta, _i + 1) : _d
		if (_e != _d)
		{
			// Curva: une el lado por el que llega y el lado por el que sale
			var _cx = _x + 16 * _dx, _cy = _y + 16 * _dy, _a = (_d + 2) mod 4, _k = 0
			if ((_a == 0 && _e == 1) || (_a == 1 && _e == 0)) _k = 6
			else if ((_a == 1 && _e == 2) || (_a == 2 && _e == 1)) _k = 7
			else if ((_a == 2 && _e == 3) || (_a == 3 && _e == 2)) _k = 8
			else _k = 9
			array_push(_l, [_k, _cx, _cy, _cx - 16, _cy - 16, 32, 32])
			_x = _cx + 16 * tubot_dx(_e)
			_y = _cy + 16 * tubot_dy(_e)
			_i += 2
			continue
		}
		var _mx = _x + 8 * _dx, _my = _y + 8 * _dy, _hor = (_dx != 0), _w = _hor ? 16 : 32, _h = _hor ? 32 : 16, _q = _hor ? 1 : 0
		if (_i == 0) _q = 2 + (_d + 2) mod 4
		else if (_i == _n - 1) _q = 2 + _d
		array_push(_l, [_q, _mx, _my, _mx - _w / 2, _my - _h / 2, _w, _h])
		_x += 16 * _dx
		_y += 16 * _dy
		_i++
	}
	return _l
}
function tubot_final(_px, _py, _ruta) {
	for (var _i = 0; _i < string_length(_ruta); _i++)
	{
		var _d = tubot_paso_en(_ruta, _i)
		_px += 16 * tubot_dx(_d)
		_py += 16 * tubot_dy(_d)
	}
	return [_px, _py]
}
function tubot_reves(_ruta) {
	var _r = ""
	for (var _i = string_length(_ruta) - 1; _i >= 0; _i--) _r += string_char_at("RULD", (tubot_paso_en(_ruta, _i) + 2) mod 4 + 1)
	return _r
}
function tubot_tramos(_ruta) {
	var _n = 1
	for (var _i = 1; _i < string_length(_ruta); _i++) if (string_char_at(_ruta, _i) != string_char_at(_ruta, _i + 1)) _n++
	return _n
}
// Un camino que se pueda dibujar: bocas rectas, curvas separadas y letras buenas (los niveles vienen de fuera)
function tubot_ruta_vale(_r) {
	if (!is_string(_r)) return false
	var _n = string_length(_r), _u = 0
	if (_n < 3 || _n > TUBOT_PASOS) return false
	for (var _i = 0; _i < _n; _i++)
	{
		var _d = tubot_paso_en(_r, _i)
		if (_d < 0) return false
		if (_i == 0) continue
		var _a = tubot_paso_en(_r, _i - 1)
		if (_a == _d) continue
		if ((_a + 2) mod 4 == _d || _i - _u < 2 || _i > _n - 2) return false
		_u = _i
	}
	return true
}

// ---------- En el editor ----------

// (self = obj_tubot_res) piezas donde está ahora
function tubot_rehacer() {
	if (!tubot_ruta_vale(ruta)) ruta = "DDD"
	if (cl_x == x && cl_y == y && cl_r == ruta) exit
	cl_x = x; cl_y = y; cl_r = ruta
	var _b = tubot_boca(x, y, tubot_paso_en(ruta, 0))
	pz = tubot_piezas(_b[0], _b[1], ruta)
	fin = tubot_final(_b[0], _b[1], ruta)
	image_xscale = pz[0][5] / 16
	image_yscale = pz[0][6] / 16
}
// Lo más alto que llega (self = cualquier cosa puesta): si pasa de la primera pantalla, la cámara puede subir
function tubot_alto() {
	if (object_index != obj_tubot_res) return y
	var _m = y
	for (var _i = 0; _i < array_length(pz); _i++) _m = min(_m, pz[_i][4])
	return _m
}
// ¿Toca este rectángulo alguna pieza de un tubo? (_no = ese tubo no cuenta)
function tubot_toca(_x1, _y1, _x2, _y2, _no) {
	if (!instance_exists(obj_tubot_res)) return noone
	var _r = noone
	with (obj_tubot_res)
	{
		if (id == _no || _r != noone) continue
		for (var _i = 0; _i < array_length(pz); _i++)
		{
			var _p = pz[_i]
			if (_x2 >= _p[3] && _x1 < _p[3] + _p[5] && _y2 >= _p[4] && _y1 < _p[4] + _p[6]) { _r = id; break }
		}
	}
	return _r
}
// (self = un objeto del editor que se está moviendo) ¿caería encima de un tubo?
function tubot_tropieza() {
	if (object_index == obj_tubot_res) return !tubot_cabe(pz)
	if (!instance_exists(obj_tubot_res) || object_is_ancestor(object_index, obj_parent_sounds)) return false
	return tubot_toca(bbox_left + 1, bbox_top + 1, bbox_right - 1, bbox_bottom - 1, noone) != noone
}
// (self = obj_tubot_res) ¿caben estas piezas? Ni encima de otra cosa, ni de sí mismo, ni fuera del nivel
function tubot_cabe(_l) {
	var _n = array_length(_l), _ok = true, _oc = ds_map_create(), _ls = ds_list_create()
	for (var _i = 0; _i < _n && _ok; _i++)
	{
		var _p = _l[_i], _x1 = _p[3], _y1 = _p[4], _x2 = _x1 + _p[5], _y2 = _y1 + _p[6]
		if (_x1 < 0 || _y1 < 0 || _x2 > room_width || _y2 > room_height) { _ok = false; break }
		for (var _a = _x1; _a < _x2; _a += 16)
			for (var _b = _y1; _b < _y2; _b += 16)
			{
				var _c = (_a div 16) * 1000 + (_b div 16)
				if (ds_map_exists(_oc, _c)) _ok = false
				ds_map_set(_oc, _c, 1)
			}
		if (!_ok) break
		if (collision_rectangle(_x1 + 1, _y1 + 1, _x2 - 2, _y2 - 2, obj_groundparent, true, true) || collision_rectangle(_x1 + 1, _y1 + 1, _x2 - 2, _y2 - 2, obj_mario_editor, true, true)
			|| collision_rectangle(_x1 + 1, _y1 + 1, _x2 - 2, _y2 - 2, obj_arrow_lock, true, true) || tubot_toca(_x1 + 1, _y1 + 1, _x2 - 2, _y2 - 2, id) != noone) { _ok = false; break }
		ds_list_clear(_ls)
		var _m = collision_rectangle_list(_x1 + 1, _y1 + 1, _x2 - 2, _y2 - 2, obj_parent_resource, true, true, _ls, false)
		for (var _j = 0; _j < _m; _j++)
		{
			var _q = _ls[| _j]
			if (_q.object_index != obj_tubot_res && !object_is_ancestor(_q.object_index, obj_parent_sounds)) { _ok = false; break }
		}
	}
	ds_map_destroy(_oc)
	ds_list_destroy(_ls)
	return _ok
}
// Recién puesto: tres casillas de alto donde se ha tocado, o donde quepa más cerca
function tubot_acomoda() {
	var _x = x, _y = y, _dx = [0, -16, 0, -16, 0, -16], _dy = [-32, -32, -16, -16, 0, 0]
	for (var _i = 0; _i < 6; _i++)
	{
		x = _x + _dx[_i]
		y = _y + _dy[_i]
		if (!tubot_cabe(tubot_piezas(x + 16, y, "DDD"))) continue
		x_draw = x; y_draw = y; x_start = x; y_start = y
		return true
	}
	return false
}
// Un paso más hacia (_tx, _ty) desde la punta de la ruta. Devuelve la ruta nueva, o "" si no se puede seguir
function tubot_estira(_px, _py, _r, _tx, _ty) {
	var _f = tubot_final(_px, _py, _r), _n = string_length(_r), _d = tubot_paso_en(_r, _n - 1)
	var _ax = round((_tx - _f[0]) / 16), _ay = round((_ty - _f[1]) / 16)
	var _al = _ax * tubot_dx(_d) + _ay * tubot_dy(_d), _s = ""
	if (_al > 0 && _n < TUBOT_PASOS)
	{
		_s = _r + string_char_at("RULD", _d + 1)
		if (tubot_cabe(tubot_piezas(_px, _py, _s))) return _s
	}
	if (_al < 0 && _n > 3)
	{
		var _k = 1
		while (_k < _n && tubot_paso_en(_r, _n - 1 - _k) == _d) _k++
		_s = string_copy(_r, 1, _n - ((_k == 2 && _k < _n) ? 2 : 1))
		if (string_length(_s) >= 3) return _s
	}
	var _e = -1
	if (tubot_dx(_d) != 0) { if (_ay >= 2) _e = 3; if (_ay <= -2) _e = 1 }
	else { if (_ax >= 2) _e = 0; if (_ax <= -2) _e = 2 }
	if (_e < 0 || _n > TUBOT_PASOS - 2 || tubot_tramos(_r) >= TUBOT_TRAMOS) return ""
	_s = _r + string_repeat(string_char_at("RULD", _e + 1), 2)
	return tubot_cabe(tubot_piezas(_px, _py, _s)) ? _s : ""
}
// ¿Qué hay bajo el ratón? 0 nada, 1 la primera boca, 2 la última, 3 el cuerpo
function tubot_raton() {
	var _r = 0, _n = array_length(pz)
	for (var _i = 0; _i < _n; _i++)
	{
		var _p = pz[_i]
		if (mouse_x >= _p[3] && mouse_x < _p[3] + _p[5] && mouse_y >= _p[4] && mouse_y < _p[4] + _p[6]) _r = (_i == 0) ? 1 : ((_i == _n - 1) ? 2 : 3)
	}
	return _r
}
// Al pulsar (obj_cursor): true si el clic es para un tubo y no para poner otra cosa
function tubot_clic(_pulsa) {
	if (!instance_exists(obj_tubot_res) || !instance_exists(obj_levelmanager) || obj_levelmanager.editor != 1) return false
	var _t = noone, _q = 0
	with (obj_tubot_res)
	{
		if (poder_girar != 0 || drag == 1) { _t = id; _q = 0; break }
		if (_t != noone) continue
		_q = tubot_raton()
		if (_q != 0) _t = id
	}
	if (_t == noone) return false
	if (_q == 0 || obj_levelmanager.editor_sonidos != 0) return _q == 0
	if (!_pulsa || !tirador_puede()) return true
	with (_t)
	{
		if (_q == 3) event_perform_object(obj_parent_resource, ev_mouse, ev_left_press)
		else
		{
			poder_girar = _q
			obj_cursor.move_tuberia = 1
			snd3dw_play(snd_ground_bomb, 0, false)
		}
	}
	return true
}
// (Step_2 de obj_tubot_res)
function tubot_ed_paso() {
	if (nuevo && drag == 0)
	{
		nuevo = false
		if (!tubot_acomoda()) { snd3dw_play(snd_wrong, 0, false); instance_destroy(); exit }
	}
	tubot_rehacer()
	if (drag == 1 && !mouse_check_button(mb_left)) event_perform_object(obj_parent_resource, ev_mouse, ev_left_release)
	if (poder_girar == 0)
	{
		anim = 0
		sobre = (drag == 0 && tirador_puede()) ? tubot_raton() : 0
		// La goma vale en todo el tubo, no solo en su primera boca
		if (instance_exists(obj_cursor) && global.cursor == 2 && mouse_check_button(mb_left) && tubot_raton() != 0) event_perform_object(obj_parent_resource, ev_mouse, ev_left_button)
		else if (instance_exists(obj_cursor) && mouse_check_button(mb_right) && tubot_raton() != 0) event_perform_object(obj_parent_resource, ev_mouse, ev_right_button)
		exit
	}
	anim += 0.06
	if (!mouse_check_button(mb_left) || obj_levelmanager.editor == 0)
	{
		poder_girar = 0
		obj_cursor.move_tuberia = 0
		snd3dw_play(snd_colocar_objectos, 0, false)
		exit
	}
	// Se tira de una boca: se trabaja siempre desde la otra
	var _b = tubot_boca(x, y, tubot_paso_en(ruta, 0)), _r = ruta, _px = _b[0], _py = _b[1]
	if (poder_girar == 1) { _px = fin[0]; _py = fin[1]; _r = tubot_reves(ruta) }
	var _r0 = _r
	for (var _i = 0; _i < 12; _i++)
	{
		var _s = tubot_estira(_px, _py, _r, mouse_x, mouse_y)
		if (_s == "") break
		_r = _s
	}
	if (_r == _r0) exit
	if (poder_girar == 1)
	{
		var _f = tubot_final(_px, _py, _r)
		_r = tubot_reves(_r)
		var _e = tubot_esquina(_f[0], _f[1], tubot_paso_en(_r, 0))
		x = _e[0]; y = _e[1]
		x_draw = x; y_draw = y; x_start = x; y_start = y; prev_x = x; prev_y = y
	}
	ruta = _r
	tubot_rehacer()
	snd3dw_stop(snd_rieles)
	snd3dw_play(snd_rieles, 0, false)
}
function tubot_pinta(_s, _l, _x, _y, _c, _a) {
	var _vx = vista_x() - 24, _vy = vista_y() - 24, _vx2 = _vx + vista_w() + 48, _vy2 = _vy + vista_h() + 48
	for (var _i = 0; _i < array_length(_l); _i++)
	{
		// (+0.02: si la junta de dos piezas cae justo en el centro de un píxel de la pantalla, sale una raya)
		var _p = _l[_i], _px = _p[1] + _x + 0.02, _py = _p[2] + _y + 0.02
		if (_px > _vx && _px < _vx2 && _py > _vy && _py < _vy2) draw_sprite_ext(_s, _p[0], _px, _py, 1, 1, 0, _c, _a)
	}
}
function tubot_ed_dibujar() {
	if (!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0) exit
	var _dx = x_draw - x, _dy = y_draw - y
	if (drag == 1)
		for (var _i = 0; _i < array_length(pz); _i++)
			rejilla_pinta(spr_grid_selected_16x16, drop_lock, pz[_i][3], pz[_i][4], pz[_i][5] / 16, pz[_i][6] / 16, 0, c_white, 1)
	tubot_pinta(spr_3dw_tubot, pz, _dx, _dy, c_white, m_alpha)
	tubot_pinta(spr_3dw_tubot_luz, pz, _dx, _dy, c_white, m_alpha)
	if (drag == 0 && global.cursor != 2 && (sobre != 0 || poder_girar != 0))
	{
		var _k = array_length(pz) - 1
		if (poder_girar != 2) draw_sprite(spr_move_semisolid, (poder_girar == 1) ? floor(anim) : 0, pz[0][1] - 8, pz[0][2] - 8)
		if (poder_girar != 1) draw_sprite(spr_move_semisolid, (poder_girar == 2) ? floor(anim) : 0, pz[_k][1] - 8, pz[_k][2] - 8)
	}
}

// ---------- Al jugar y al volver ----------

function tubot_jugar() {
	with (obj_tubot_res)
	{
		visible = false
		tubot_rehacer()
		var _b = tubot_boca(x, y, tubot_paso_en(ruta, 0)), _t = instance_create_depth(x, y, 6, obj_tubot)
		_t.pz = pz
		_t.ruta = ruta
		_t.ini = _b
		_t.fin = fin
		_t.f_ini = (tubot_paso_en(ruta, 0) + 2) mod 4      // hacia dónde mira cada boca
		_t.f_fin = tubot_paso_en(ruta, string_length(ruta) - 1)
		with (_t) tubot_trayecto()
		with (instance_create_depth(x, y, -11, obj_tubot_luz)) pz = other.pz
		for (var _i = 0; _i < array_length(pz); _i++)
			with (instance_create_depth(pz[_i][3], pz[_i][4], 0, obj_tubot_sol))
			{
				image_xscale = other.pz[_i][5] / 16
				image_yscale = other.pz[_i][6] / 16
			}
	}
}
function tubot_borrar() {
	with (obj_tubot) instance_destroy()
	with (obj_tubot_luz) instance_destroy()
	with (obj_tubot_sol) instance_destroy()
	snd3dw_stop(snd_g3_tubo_mov)
}
// (obj_tubot) El recorrido, píxel a píxel: tx, ty y el ángulo ta. Una curva cuenta 27 (9 fotogramas a 3)
function tubot_trayecto() {
	tx = []; ty = []; ta = []
	var _n = string_length(ruta), _x = ini[0], _y = ini[1], _i = 0, _k = 0, _q = 0
	while (_i < _n)
	{
		var _d = tubot_paso_en(ruta, _i), _dx = tubot_dx(_d), _dy = tubot_dy(_d), _e = (_i + 1 < _n) ? tubot_paso_en(ruta, _i + 1) : _d
		if (_e != _d)
		{
			var _ex = tubot_dx(_e), _ey = tubot_dy(_e), _g = angle_difference(_e * 90, _d * 90)
			for (_k = 0; _k < TUBOT_CURVA; _k++)
			{
				_q = 90 * _k / TUBOT_CURVA
				array_push(tx, _x + 16 * dsin(_q) * _dx + 16 * (1 - dcos(_q)) * _ex)
				array_push(ty, _y + 16 * dsin(_q) * _dy + 16 * (1 - dcos(_q)) * _ey)
				array_push(ta, _d * 90 + _g * _k / TUBOT_CURVA)
			}
			_x += 16 * (_dx + _ex)
			_y += 16 * (_dy + _ey)
			_i += 2
			continue
		}
		for (_k = 0; _k < 16; _k++) { array_push(tx, _x + _k * _dx); array_push(ty, _y + _k * _dy); array_push(ta, _d * 90) }
		_x += 16 * _dx
		_y += 16 * _dy
		_i++
	}
	array_push(tx, _x); array_push(ty, _y); array_push(ta, tubot_paso_en(ruta, _n - 1) * 90)
	largo_t = array_length(tx) - 1
}

// ---------- Los que viajan ----------
// Un viaje: { t: tubo, s: por dónde va, d: 1 o -1 (hacia el final o hacia el principio), vueltas, px, py, an }

function tubot_viaje(_t, _final) {
	var _v = { t: _t, s: 0, d: 1, vueltas: 0, espera: 0, px: 0, py: 0, an: 0, f: 0 }
	if (_final) { _v.s = _t.largo_t; _v.d = -1 }
	tubot_sitio(_v)
	return _v
}
function tubot_sitio(_v) {
	var _t = _v.t, _k = clamp(floor(_v.s), 0, _t.largo_t), _de = 0
	_v.an = _t.ta[_k] + ((_v.d < 0) ? 180 : 0)
	if (_v.s > _t.largo_t) _de = _v.s - _t.largo_t
	if (_v.s < 0) _de = -_v.s
	_v.px = _t.tx[_k] + lengthdir_x(_de, _v.an)
	_v.py = _t.ty[_k] + lengthdir_y(_de, _v.an)
}
// Avanza un fotograma. 0 sigue, 1 ha salido (v.f = hacia dónde mira la boca), 2 atrapado (las dos bocas tapadas)
function tubot_avanza(_v) {
	var _t = _v.t
	if (!instance_exists(_t)) return 1
	_v.s += TUBOT_VEL * _v.d
	if (_v.espera > 0) _v.espera--
	var _fin = (_v.d > 0), _fuera = _fin ? (_v.s - _t.largo_t) : -_v.s
	if (_fuera < 0) { tubot_sitio(_v); return 0 }
	var _b = _fin ? _t.fin : _t.ini, _f = _fin ? _t.f_fin : _t.f_ini, _o = noone, _of = false
	_v.f = _f
	// Dos bocas pegadas: se pasa al otro tubo sin salir
	with (obj_tubot)
	{
		if (id == _t || _o != noone) continue
		if (point_distance(ini[0], ini[1], _b[0], _b[1]) < 2 && f_ini == (_f + 2) mod 4) { _o = id; _of = false }
		else if (point_distance(fin[0], fin[1], _b[0], _b[1]) < 2 && f_fin == (_f + 2) mod 4) { _o = id; _of = true }
	}
	if (_o != noone)
	{
		_v.t = _o
		_v.d = _of ? -1 : 1
		_v.s = _of ? (_o.largo_t - _fuera) : _fuera
		tubot_sitio(_v)
		return 0
	}
	if (_v.espera == 0 && tubot_tapada(_b, _f))
	{
		_v.d = -_v.d
		_v.s = _fin ? _t.largo_t : 0
		_v.espera = 3
		_v.vueltas++
		tubot_sitio(_v)
		return (_v.vueltas >= 2) ? 2 : 0
	}
	tubot_sitio(_v)
	return (_fuera >= 8) ? 1 : 0
}
// ¿Hay algo macizo en los 16 píxeles de delante de la boca, o se sale del nivel?
function tubot_tapada(_b, _f) {
	var _x = _b[0] + 8 * tubot_dx(_f), _y = _b[1] + 8 * tubot_dy(_f), _hx = (_f mod 2 == 0) ? 6 : 5, _hy = (_f mod 2 == 0) ? 5 : 6
	if (_x < 0 || _x > room_width || _y > room_height) return true
	return collision_rectangle(_x - _hx, _y - _hy, _x + _hx, _y + _hy, obj_solid, true, true) != noone
}

// ¿Está este (self) entrando por una boca? _b centro, _f hacia dónde mira. _jug = es un jugador, que tiene que apretar hacia ella
function tubot_entra(_b, _f, _jug) {
	var _cx = (bbox_left + bbox_right + 1) / 2
	switch (_f)
	{
		case 1:
			if (abs(_cx - _b[0]) > (_jug ? 9 : 5) || abs(bbox_bottom + 1 - _b[1]) > 4 || vspeed < 0) return false
			// Con estar encima basta. Si acaba de salir por esta boca, antes tiene que apartarse de ella (o agacharse)
			if (!_jug) return true
			if (is_array(tub_boca)) { if (tub_boca[0] == _b[0] && tub_boca[1] == _b[1]) return mj_k(global.abajo) }
			return true
		case 3:
			// Saltando debajo se entra, sin mirar hacia arriba (y se mira un paso por delante, antes de darse con el borde)
			if (abs(_cx - _b[0]) > (_jug ? 12 : 9) || bbox_top - _b[1] < -5 || bbox_top - _b[1] > 5 + max(0, -vspeed)) return false
			return vspeed < 0 || (_jug && mj_k(global.arriba))
		case 2:
			if (abs(bbox_right + 1 - _b[0]) > 3 + abs(hspeed) || bbox_bottom > _b[1] + 18 || bbox_bottom < _b[1] - 4) return false
			return _jug ? mj_k(global.derecha) : (hspeed > 0)
		case 0:
			if (abs(bbox_left - _b[0]) > 3 + abs(hspeed) || bbox_bottom > _b[1] + 18 || bbox_bottom < _b[1] - 4) return false
			return _jug ? mj_k(global.izquierda) : (hspeed < 0)
	}
	return false
}

// ----- El jugador (obj_marioU) -----

function tubot_ini() {
	if (variable_instance_exists(id, "tub")) exit
	tub = undefined       // su viaje
	tub_k = 1             // tamaño con el que se dibuja (en SMM2 encoge hasta 0,7)
	tub_boca = undefined  // la boca de arriba por la que acaba de salir
	tub_no = 0            // recién salido: hasta que suelte la tecla no vuelve a entrar
	tub_lleva = []        // lo que llevaba en las manos
}
function tubot_dentro() { return variable_instance_exists(id, "tub") && !is_undefined(tub) }
// (al empezar el Step de obj_marioU) true = va por un tubo y el resto del Step no toca
function tubot_mario() {
	tubot_ini()
	if (is_undefined(tub))
	{
		if (tub_k < 1) tub_k = min(1, tub_k + 0.075)
		if (!instance_exists(obj_tubot)) return false
		// (y también vale posarse y saltar: al caer se vuelve a entrar)
		if (is_array(tub_boca))
		{
			if (bbox_bottom + 1 >= tub_boca[1] - 2 && vspeed >= 0) tub_boca[2] = 1
			else if (tub_boca[2] == 1 && vspeed < 0) tub_boca = undefined
		}
		if (is_array(tub_boca)) { if (abs((bbox_left + bbox_right + 1) / 2 - tub_boca[0]) > 14 || bbox_bottom > tub_boca[1] + 20) tub_boca = undefined }
		if (tub_no > 0)
		{
			if (!mj_k(global.abajo) && !mj_k(global.arriba) && !mj_k(global.izquierda) && !mj_k(global.derecha)) tub_no = 0
			else tub_no--
			return false
		}
		if (state == 3 || inclown != 0 || global.yoshi != 0 || global.pp != 0 || disablecontrols != 0 || global.powerup == -80 || global.powerup == -77 || global.powerup == -82) return false
		if (instance_exists(obj_mario_transform2) || instance_exists(obj_player_goal_parent)) return false
		var _t = noone, _fin = false, _yo = id
		with (obj_tubot)
		{
			if (_t != noone) continue
			var _e1 = false, _e2 = false, _i1 = ini, _f1 = f_ini, _i2 = fin, _f2 = f_fin
			with (_yo) { _e1 = tubot_entra(_i1, _f1, true); _e2 = !_e1 && tubot_entra(_i2, _f2, true) }
			if (_e1 || _e2) { _t = id; _fin = _e2 }
		}
		if (_t == noone) return false
		tub = tubot_viaje(_t, _fin)
		tub_dir = direct
		arbol_ini()
		arbol_giro = 0
		arbol_mov = "tubo"
		tub_lleva = []
		if (holding != 0)
		{
			// Lo que lleva entra con él: se guarda apartado y se dibuja a su lado
			with (obj_holdparent)
				if (held == 1 && (!global.mj_activo || mj_cual(true) == _yo))
				{
					array_push(_yo.tub_lleva, { q: id, s: sprite_index, i: image_index, ox: x - (bbox_left + bbox_right + 1) / 2, oy: y - (bbox_top + bbox_bottom + 1) / 2 })
					y = -600
					instance_deactivate_object(id)
				}
		}
		snd3dw_play(snd_g3_tubo_entra, 0, false)
		if (!snd3dw_playing(snd_g3_tubo_mov)) snd3dw_play(snd_g3_tubo_mov, 0, true)
	}
	hspeed = 0; vspeed = 0; gravity = 0
	state = 0; jumpnow = 0; isduck = 0
	tub_k = max((global.powerup == 0) ? 1 : 0.9, tub_k - 0.05)   // (SMM2 lo encoge a 0,7, pero aquí se veía demasiado pequeño)
	sprite_index = scr_NSMBU_crouch_idle()
	image_index = 0
	image_speed = 0
	var _r = tubot_avanza(tub), _mx = x - (bbox_left + bbox_right + 1) / 2, _my = y - (bbox_top + bbox_bottom + 1) / 2
	if (dcos(tub.an) > 0.5) tub_dir = 1
	else if (dcos(tub.an) < -0.5) tub_dir = -1
	direct = tub_dir
	x = tub.px + _mx
	y = tub.py + _my
	yview = y + 32
	if (_r == 0) return true
	// Fuera, o atrapado con las dos bocas tapadas (en SMM2 se pierde una vida)
	var _f = tub.f, _px = tub.px, _py = tub.py, _otro = false, _bo = tubot_boca_de(tub)
	tub = undefined
	arbol_mov = ""
	with (obj_marioU) if (tubot_dentro()) _otro = true
	if (!_otro) snd3dw_stop(snd_g3_tubo_mov)
	if (_r == 2)
	{
		tubot_suelta(_px, _py)
		instance_create(x, y, obj_deadmario)
		instance_destroy()
		return true
	}
	snd3dw_play(snd_g3_tubo_sale, 0, false)
	tub_no = 40
	var _hw = (bbox_right + 1 - bbox_left) / 2
	switch (_f)
	{
		case 1: tub_boca = [_bo[0], _bo[1], 0]; y += _bo[1] - 8 - (bbox_bottom + 1); vspeed = -TUBOT_VEL; state = 2; jumpnow = 2; break
		case 3: y += _bo[1] + 1 - bbox_top; vspeed = TUBOT_VEL; state = 2; jumpnow = 2; break
		default:
			x = _bo[0] + tubot_dx(_f) * max(8, _hw + 1) + _mx
			y += _bo[1] + 16 - (bbox_bottom + 1)
			hspeed = 2 * tubot_dx(_f)
			direct = tubot_dx(_f)
			state = 1
	}
	tubot_suelta(x, y + 16)
	return true
}
function tubot_boca_de(_v) { return (_v.d > 0) ? _v.t.fin : _v.t.ini }
// Vuelve a sus manos lo que llevaba
function tubot_suelta(_x, _y) {
	for (var _i = 0; _i < array_length(tub_lleva); _i++) instance_activate_object(tub_lleva[_i].q)
	for (var _i = 0; _i < array_length(tub_lleva); _i++) if (instance_exists(tub_lleva[_i].q)) { tub_lleva[_i].q.x = _x + tub_lleva[_i].ox; tub_lleva[_i].q.y = _y + tub_lleva[_i].oy }
	tub_lleva = []
}
// (Draw de obj_marioU) true = lo ha dibujado aquí: tumbado, volando por el tubo y más pequeño
function tubot_mario_dibuja(_sombra = false) {
	if (!variable_instance_exists(id, "tub") || is_undefined(tub)) return false
	var _k = tub_k, _g = (tub_dir > 0) ? tub.an : tub.an - 180, _spr = mario_spr(), _px = tub.px, _py = tub.py
	// El centro del dibujo respecto al origen del personaje (medido en las páginas de la animación oficial)
	var _ox = ((global.powerup == 0) ? -8 : -3) * tub_dir * _k, _oy = 32 * _k
	var _x = _px - lengthdir_x(_ox, _g) - lengthdir_x(_oy, _g - 90), _y = _py - lengthdir_y(_ox, _g) - lengthdir_y(_oy, _g - 90)
	if (_sombra)   // girada como él (obj_sombras)
	{
		if (!a3_dibuja(_spr, image_index, _x + 3, _y + 4, tub_dir * _k, _k, _g, c_black, 0.4 * image_alpha, jug_num()))
			draw_sprite_ext(_spr, image_index, _x + 3, _y + 4, tub_dir * _k, _k, _g, c_black, 0.4 * image_alpha)
		return true
	}
	for (var _i = 0; _i < array_length(tub_lleva); _i++)
	{
		var _q = tub_lleva[_i]
		draw_sprite_ext(_q.s, _q.i, _px + lengthdir_x(9, tub.an) + _q.ox * _k, _py + lengthdir_y(9, tub.an) + 3 + _q.oy * _k, _k, _k, 0, c_white, image_alpha)
	}
	skin_dibujar(_spr, image_index, _x, _y, tub_dir * _k, _k, _g, c_white, image_alpha)
	return true
}

// ----- Enemigos, objetos y bolas de fuego (los lleva obj_tubot) -----

function tubot_paso() {
	var _t = id
	// Los que salen: ya están despiertos y se ponen en su sitio
	for (var _i = array_length(van) - 1; _i >= 0; _i--)
	{
		var _v = van[_i]
		if (_v.sale)
		{
			if (instance_exists(_v.q)) { tubot_pon_fuera(_v); array_delete(van, _i, 1) }
			else if (++_v.sale_t > 4) array_delete(van, _i, 1)
			else instance_activate_object(_v.q)
			continue
		}
		var _r = tubot_avanza(_v.v)
		_v.k = max(0.7, _v.k - 0.075)
		_v.img += _v.vel
		if (_r == 1)
		{
			_v.sale = true
			_v.sale_t = 0
			instance_activate_object(_v.q)
		}
	}
	// Los que entran
	var _i1 = ini, _f1 = f_ini, _i2 = fin, _f2 = f_fin
	var _x1 = min(_i1[0], _i2[0]) - 40, _x2 = max(_i1[0], _i2[0]) + 40
	with (obj_physicsparent)
	{
		if (x < _x1 || x > _x2 || (hspeed == 0 && vspeed == 0 && !object_is_ancestor(object_index, obj_powerupparent) && object_index != obj_fireball)) continue
		if (!visible || !tubot_admite()) continue
		var _e1 = tubot_entra(_i1, _f1, false), _e2 = !_e1 && tubot_entra(_i2, _f2, false)
		if (!_e1 && !_e2) continue
		if (variable_instance_exists(id, "tub_sale") && current_time - tub_sale < 500) continue
		var _dir = variable_instance_exists(id, "direct") ? direct : image_xscale
		var _ob = { q: id, v: tubot_viaje(_t, _e2), s: sprite_index, img: image_index, vel: max(image_speed, 0.1), k: 1, sale: false, sale_t: 0, hs: abs(hspeed),
			ox: x - (bbox_left + bbox_right + 1) / 2, oy: y - (bbox_top + bbox_bottom + 1) / 2, mira: (hspeed == 0 || sign(_dir) == sign(hspeed)) ? 1 : -1, xs: (_dir < 0) ? -1 : 1 }
		array_push(_t.van, _ob)
		y = -600
		instance_deactivate_object(id)
	}
}
// (self) ¿es de los que caben? Ni jefes, ni lo que lleva alguien, ni lo grande, ni lo que no anda suelto
function tubot_admite() {
	if (object_is_ancestor(object_index, obj_bossparent) || object_index == obj_thwomp || object_is_ancestor(object_index, obj_thwomp) || object_index == obj_grinder) return false
	if (variable_instance_exists(id, "held") && held == 1) return false
	return (bbox_right - bbox_left) < 28 && (bbox_bottom - bbox_top) < 32
}
function tubot_pon_fuera(_v) {
	var _b = tubot_boca_de(_v.v), _f = _v.v.f
	with (_v.q)
	{
		x = _b[0] + _v.ox
		y = _b[1] + _v.oy
		var _hw = (bbox_right + 1 - bbox_left) / 2
		tub_sale = current_time
		switch (_f)
		{
			case 1: y += _b[1] - 4 - (bbox_bottom + 1); vspeed = -TUBOT_VEL; hspeed = _v.hs * _v.xs * _v.mira; break
			case 3: y += _b[1] + 1 - bbox_top; vspeed = TUBOT_VEL; hspeed = _v.hs * _v.xs * _v.mira; break
			default:
				x = _b[0] + tubot_dx(_f) * (_hw + 2) + _v.ox
				y += _b[1] + 16 - (bbox_bottom + 1)
				hspeed = max(_v.hs, 0.5) * tubot_dx(_f)
				vspeed = 0
		}
		if (hspeed != 0 && variable_instance_exists(id, "direct")) direct = sign(hspeed) * _v.mira
	}
}
function tubot_dibujar() {
	tubot_pinta(spr_3dw_tubot, pz, 0, 0, c_white, 1)
	for (var _i = 0; _i < array_length(van); _i++)
	{
		var _v = van[_i], _q = _v.v
		if (_v.sale) continue
		if (dcos(_q.an) > 0.5) _v.xs = _v.mira
		else if (dcos(_q.an) < -0.5) _v.xs = -_v.mira
		draw_sprite_ext(_v.s, _v.img, _q.px + _v.ox * _v.k, _q.py + _v.oy * _v.k, _v.xs * _v.k, _v.k, 0, c_white, 1)
	}
}
