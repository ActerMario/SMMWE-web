/// Efectos de los fondos de Super Mario Maker 2 (sus emisores de partículas, sus texturas y sus sitios), para NSMBU y
/// 3D World: burbujas, nieve, chispas, luciérnagas, polvo, arena, lluvia, antorchas y rayos de luz.
/// Los de la cámara (p, partículas) solo salen jugando; los del fondo (f, antorchas, y r, rayos) también en el editor,
/// quietos. En modo ligero no hay. (tablas hechas con las medidas del juego: no tocar a mano)
///   p: n vivas a la vez, vida en pasos, velocidad, lo que varía (vr, lr), cur curva, k profundidad, caja w x h
///   f, r: [x, y, profundidad, dibujo] con la cámara al principio del nivel y abajo
function efx_datos() {
	if (global.apariencia != 3 || global.ligero || !is_struct(scr_bg_oficial())) return -1
	if (!variable_global_exists("efx_tema")) { global.efx_tema = ""; global.efx_d = -1 }
	if (global.efx_tema == global.bgo_tema) return global.efx_d
	var _d = -1
	switch (global.bgo_tema)
	{
		case "3w_underground":
			_d = { p: [],
				f: [{ sp: bgo_efx_ant_sub, h: 0, hs: -1, l: [[316.47, 68.83, 0.2368, 0, 0.23, 876]] }],
				r: [{ sp: bgo_efx_rayo_sub, az: 0, l: [[250.17, -90, 0.2909, 0], [552.01, -90, 0.3131, 1], [1162.47, -90, 0.3131, 2], [1239.08, -90, 0.2909, 3]] }] }
			break
		case "3w_forest":
			_d = { p: [{ sp: bgo_efx_luciernaga, n: 45, vida: 360, vx: 0, vy: 0, vr: 0.66, lr: 0, cur: 1, bl: 1, k: 1, w: 784, h: 720, y: 0, forma: 1, dif: 0.12 }],
				f: [],
				r: [{ sp: bgo_efx_rayo_bosque, az: 0, l: [[429.21, -90, 0.1694, 0], [232.37, -90, 0.0577, 1], [491.89, -90, 0.0577, 2], [1022.23, -90, 0.1694, 3], [269.5, -90, 0.0277, 4], [243.2, -90, 0.0277, 5], [201.69, -90, 0.0277, 6], [114.5, -90, 0.0277, 7], [86.83, -90, 0.0277, 8], [49.46, -90, 0.0277, 9], [421.72, -90, 0.0277, 10], [399.58, -90, 0.0277, 11], [358.06, -90, 0.0277, 12]] }] }
			break
		case "3w_underwater":
			_d = { p: [{ sp: bgo_efx_burbuja, n: 960, vida: 240, vx: 0, vy: -0.5, vr: 0.66, lr: 0.5, cur: 0, bl: 1, k: 1, w: 784, h: 720, y: 0, forma: 1, dif: 0 }],
				f: [],
				r: [{ sp: bgo_efx_rayo_agua, az: 0, l: [[257.43, -90, 0.1091, 0], [301.05, -90, 0.1091, 1], [420.81, -90, 0.1525, 2], [486.44, -90, 0.1091, 3], [622.76, -90, 0.1091, 4], [815.68, -90, 0.1327, 5]] }] }
			break
		case "3w_ghost":
			_d = { p: [{ sp: bgo_efx_polvo, n: 480, vida: 240, vx: 0, vy: 0.12, vr: 0.5, lr: 0, cur: 2, bl: 1, k: 1, w: 784, h: 720, y: 0, forma: 1, dif: 0 }],
				f: [{ sp: bgo_efx_vela, h: 14, hs: bgo_efx_vela_h, l: [[210.17, 70.2, 0.3801, 4, 0.41, 992], [289.35, 66.72, 0.3801, 4, 0.41, 992], [289.35, -186.74, 0.3801, 4, 0.41, 992], [482.26, -74.34, 0.3801, 1, 0.37, 992], [693.12, 61.87, 0.3801, 2, 0.38, 992], [880.17, 90.04, 0.3801, 0, 0.34, 992], [1084.15, 67.86, 0.3801, 3, 0.4, 992], [1225.59, 46.38, 0.3801, 2, 0.38, 992]] }],
				r: [] }
			break
		case "3w_desert":
			_d = { p: [{ sp: bgo_efx_arena, n: 960, vida: 240, vx: -2, vy: 0, vr: 0.75, lr: 0, cur: 3, bl: 1, k: 1, w: 784, h: 720, y: 0, forma: 1, dif: 0 },
				{ sp: bgo_efx_humo_arena, n: 60, vida: 240, vx: -0.5, vy: 0, vr: 0.4, lr: 0, cur: 4, bl: 0, k: 1, w: 784, h: 720, y: 0, forma: 0, dif: 0 }],
				f: [],
				r: [] }
			break
		case "3w_castle":
			_d = { p: [{ sp: bgo_efx_chispa, n: 360, vida: 180, vx: 0, vy: -1, vr: 0.9, lr: 0.5, cur: 0, bl: 1, k: 1, w: 784, h: 720, y: 0, forma: 4, dif: 0 }],
				f: [{ sp: bgo_efx_ant_cas, h: 14, hs: bgo_efx_ant_cas_h, l: [[205.2, 11.02, 0.2227, 2, 0.71, 820], [325.27, 25.41, 0.2227, 1, 0.61, 820], [464.87, 32.61, 0.2227, 0, 0.56, 820], [765.04, 32.61, 0.2227, 0, 0.56, 820], [905.02, 25.41, 0.2227, 1, 0.61, 820], [1025.02, 11.02, 0.2227, 2, 0.71, 820]] },
				{ sp: bgo_efx_ant_cas2, h: 14, hs: bgo_efx_ant_cas2_h, l: [[328.28, 74.05, 0.0835, 0, 0.23, 654], [373.28, 74.05, 0.0835, 0, 0.23, 654]] }],
				r: [] }
			break
		case "3w_snow":
			_d = { p: [{ sp: bgo_efx_nieve, n: 360, vida: 480, vx: 0, vy: 0.4, vr: 0.5, lr: 0, cur: 1, bl: 0, k: 1, w: 784, h: 720, y: 0, forma: 1, dif: 0 },
				{ sp: bgo_efx_copo, n: 36, vida: 360, vx: 0, vy: 0.3, vr: 0.25, lr: 0, cur: 1, bl: 0, k: 1, w: 784, h: 720, y: 0, forma: 1, dif: 0 },
				{ sp: bgo_efx_estrella, n: 75, vida: 240, vx: 0, vy: 0, vr: 0, lr: 0, cur: 3, bl: 1, k: 0.0754, w: 906, h: 121, y: -70, forma: 4, dif: 0 }],
				f: [],
				r: [] }
			break
		case "3w_ground":
			_d = { p: [{ sp: bgo_efx_destello, n: 84, vida: 60, vx: 0, vy: 0, vr: 0, lr: 0, cur: 3, bl: 1, k: 0.032, w: 1184, h: 300, y: -150, forma: 4, dif: 0 }],
				f: [],
				r: [] }
			break
		case "3w_airship":
			_d = { p: [{ sp: bgo_efx_humo_nave, n: 126, vida: 360, vx: -0.066, vy: 0, vr: 0.5, lr: 0, cur: 4, bl: 0, k: 0.3797, w: 2916, h: 137, y: 0, forma: 0, dif: 0 }],
				f: [],
				r: [] }
			break
		case "wu_underwater":
			_d = { p: [{ sp: bgo_efx_burbuja, n: 480, vida: 240, vx: 0, vy: -0.5, vr: 0.66, lr: 0.5, cur: 0, bl: 1, k: 1, w: 784, h: 720, y: 0, forma: 1, dif: 0 }],
				f: [],
				r: [{ sp: bgo_efx_rayo_agua_wu, az: 1, l: [[0, -90, 0.7537, 0], [0, -90, 0.7537, 1], [0, -90, 0.7537, 2], [0, -90, 0.7537, 0]] }] }
			break
		case "wu_underwater_n":
			_d = { p: [{ sp: bgo_efx_burbuja, n: 480, vida: 240, vx: 0, vy: -0.5, vr: 0.66, lr: 0.5, cur: 0, bl: 1, k: 1, w: 784, h: 720, y: 0, forma: 1, dif: 0 }],
				f: [],
				r: [] }
			break
		case "wu_snow":
			_d = { p: [{ sp: bgo_efx_nieve, n: 360, vida: 480, vx: 0, vy: 0.4, vr: 0.5, lr: 0, cur: 1, bl: 0, k: 1, w: 784, h: 720, y: 0, forma: 1, dif: 0 },
				{ sp: bgo_efx_copo, n: 36, vida: 360, vx: 0, vy: 0.3, vr: 0.25, lr: 0, cur: 1, bl: 0, k: 1, w: 784, h: 720, y: 0, forma: 1, dif: 0 }],
				f: [],
				r: [] }
			break
		case "wu_airship_n":
			_d = { p: [{ sp: bgo_efx_lluvia, n: 240, vida: 240, vx: -2.236, vy: 4.472, vr: 0.1, lr: 0, cur: 1, bl: 1, k: 1, w: 784, h: 720, y: 0, forma: 0, dif: 0 }],
				f: [],
				r: [] }
			break
		case "wu_castle":
			_d = { p: [{ sp: bgo_efx_chispa, n: 360, vida: 180, vx: 0, vy: -1, vr: 0.9, lr: 0.5, cur: 0, bl: 1, k: 1, w: 784, h: 720, y: 0, forma: 4, dif: 0 }],
				f: [{ sp: bgo_efx_ant_wu, h: 14, hs: bgo_efx_ant_wu_h, l: [[115, 42.7, 0.7708, 0, 1.17, 1000]] }],
				r: [] }
			break
		case "wu_ghost":
			_d = { p: [],
				f: [{ sp: bgo_efx_ant_fan, h: 8, hs: bgo_efx_ant_fan_h, l: [[161.5, 27.09, 0.8872, 0, 0.46, 876], [509, 27.09, 0.8872, 0, 0.46, 876]] }],
				r: [] }
			break
	}
	global.efx_tema = global.bgo_tema
	global.efx_d = _d
	return _d
}

/// Una vez por sala: se dibuja justo antes de cada capa del fondo (y lo de delante, en una capa propia)
function efx_capas() {
	if (layer_get_id("efx_frente") != -1) exit
	layer_script_begin(layer_create(8990, "efx_frente"), efx_99)
	var _f = [efx_1, efx_2, efx_3, efx_4, efx_5, efx_6, efx_7, efx_8, efx_9]
	for (var _i = 1; _i <= 9; _i++)
	{
		var _l = layer_get_id("bg" + string(_i))
		if (_l != -1) layer_script_begin(_l, _f[_i - 1])
	}
}
function efx_1() { efx_pinta(1) }
function efx_2() { efx_pinta(2) }
function efx_3() { efx_pinta(3) }
function efx_4() { efx_pinta(4) }
function efx_5() { efx_pinta(5) }
function efx_6() { efx_pinta(6) }
function efx_7() { efx_pinta(7) }
function efx_8() { efx_pinta(8) }
function efx_9() { efx_pinta(9) }
function efx_99() { efx_pinta(99) }

/// Lo que toca antes de la capa _c: lo que está más lejos que ella y más cerca que la anterior
function efx_pinta(_c) {
	if (event_type != ev_draw || event_number != 0) exit
	var _d = efx_datos()
	if (!is_struct(_d)) exit
	if (instance_exists(obj_editormanager) && obj_editormanager.zoom != 0) exit
	var _ks = scr_bg_oficial().k, _nk = array_length(_ks), _k0, _k1 = 999
	if (_c == 99) _k0 = _ks[_nk - 1]
	else
	{
		if (_c >= _nk) exit
		_k0 = (_c == 1) ? -1 : _ks[_c - 1]
		_k1 = _ks[_c]
	}
	if (!variable_global_exists("efx_r"))
	{
		// Números al azar siempre iguales (sin tocar los del juego: el multijugador en red los comparte)
		global.efx_r = []
		for (var _i = 0; _i < 1021; _i++) global.efx_r[_i] = frac(abs(sin(_i * 12.9898 + 4.1) * 43758.5453))
	}
	var _cam = view_camera[view_current], _cx = camera_get_view_x(_cam), _dv = fondo_vertical(_cam)
	var _cy = camera_get_view_y(_cam) + global.vly, _sube = 216 - (_cy - _dv)
	var _t = global.bg_spd * 10, _iz = -global.vdx, _de = 384 + global.vdx
	gpu_set_blendmode(bm_add)
	// Rayos: cuatro segundos cada uno, apareciendo y yéndose
	for (var _i = 0; _i < array_length(_d.r); _i++)
	{
		var _q = _d.r[_i], _w = sprite_get_width(_q.sp) / 2
		for (var _j = 0; _j < array_length(_q.l); _j++)
		{
			var _e = _q.l[_j], _k = _e[2]
			if (_k < _k0 || _k >= _k1) continue
			var _p = _t / 240 + _q.az * _j / 4, _v = floor(_p), _f = _p - _v, _x = _e[0] - _cx * _k
			if (_q.az == 1) _x = efx_vuelta(global.efx_r[(_v * 131 + _j * 257) mod 1021] * 1100 - _cx * _k, 1100) - 358
			if (_x + _w < _iz || _x - _w > _de) continue
			draw_sprite_ext(_q.sp, _e[3], _cx + _x, _cy + _e[1] + _k * _sube, 1, 1, 0, c_white, min(1, _f / 0.15, (1 - _f) / 0.15))
		}
	}
	// Antorchas y velas
	for (var _i = 0; _i < array_length(_d.f); _i++)
	{
		var _q = _d.f[_i], _w = sprite_get_width(_q.sp) / 2
		if (_q.h != 0) _w = max(_w, sprite_get_width(_q.hs) / 2)
		for (var _j = 0; _j < array_length(_q.l); _j++)
		{
			var _e = _q.l[_j], _k = _e[2]
			if (_k < _k0 || _k >= _k1) continue
			var _x = efx_vuelta(_e[0] - _cx * _k + _w - _iz, _e[5]) - _w + _iz   // (el fondo se repite cada _e[5])
			if (_x - _w > _de) continue
			var _y = _cy + _e[1] + _k * _sube
			if (_q.h != 0) draw_sprite_ext(_q.hs, _e[3], _cx + _x, _y - _q.h * _e[4], 1, 1, 0, c_white, 0.85 + 0.15 * sin(_t * 2 * pi / 60 + _j))
			draw_sprite_ext(_q.sp, _e[3] * 30 + floor(_t / 2 + _j * 7) mod 30, _cx + _x, _y, 1, 1, 0, c_white, 1)
		}
	}
	// Partículas
	var _juega = instance_exists(obj_levelmanager)
	if (_juega) _juega = (obj_levelmanager.editor == 0)
	if (_juega)
		for (var _i = 0; _i < array_length(_d.p); _i++)
		{
			var _q = _d.p[_i]
			if (_q.k == 1) { if (_c != 99) continue }
			else if (_q.k < _k0 || _q.k >= _k1) continue
			efx_particulas(_q, _t, _cx, _cy, _sube, _iz - 24, _de + 24)
		}
	gpu_set_blendmode(bm_normal)
}
function efx_vuelta(_a, _b) { return _a - _b * floor(_a / _b) }

/// Cada partícula sale de su número y de la vuelta por la que va: no hay que guardar nada
function efx_particulas(_q, _t, _cx, _cy, _sube, _iz, _de) {
	var _r = global.efx_r, _n = _q.n, _w = _q.w, _h = _q.h, _k = _q.k, _sp = _q.sp, _cur = _q.cur, _forma = _q.forma
	var _num = sprite_get_number(_sp), _mw = (_w - 384) / 2, _mh = (_h - 216) / 2, _px = _cx * _k, _py = -_sube * _k
	var _al = 1
	if (_cur == 2) _al = 0.6
	else if (_cur == 3) _al = 0.5
	gpu_set_blendmode((_q.bl == 1) ? bm_add : bm_normal)
	for (var _i = 0; _i < _n; _i++)
	{
		var _p = _t / _q.vida + _i / _n, _v = floor(_p), _f = _p - _v, _b = (_i * 7 + _v * 131) mod 1021
		var _r1 = _r[_b], _r2 = _r[(_b + 257) mod 1021], _r3 = _r[(_b + 509) mod 1021], _r4 = _r[(_b + 761) mod 1021]
		_f *= 1 + _q.lr * _r4   // (las que viven menos)
		if (_f >= 1) continue
		var _ed = _f * _q.vida, _vel = 1 - _q.vr * _r3
		var _x = _r1 * _w + (_q.vx * _vel + _q.dif * (_r3 - 0.5) * 2) * _ed - _px, _y
		_x = _x - _w * floor(_x / _w) - _mw
		if (_x < _iz || _x > _de) continue
		if (_q.y != 0) _y = 108 + _q.y + (_r2 - 0.5) * _h - _py
		else
		{
			_y = _r2 * _h + (_q.vy * _vel + _q.dif * (_r4 - 0.5) * 2) * _ed - _py
			_y = _y - _h * floor(_y / _h) - _mh
		}
		if (_y < -160 || _y > 376) continue
		var _a = 1, _s = 1 - 0.5 * _r4
		if (_cur == 0 || _cur == 2) _a = 1 - abs(_f * 2 - 1)
		else _a = min(1, _f * 4, (1 - _f) * 4)
		if (_cur == 0) _s *= min(1, _f * 4, (1 - _f) * 4)
		var _im = 0
		if (_forma == 0) _im = floor(_r3 * _num)
		else
		{
			_im = clamp(ceil(_s * 4) - 1, 0, 3)
			if (_num == 16) _im += 4 * floor(_r3 * 3.99)
		}
		draw_sprite_ext(_sp, _im, _cx + _x, _cy + _y, 1, 1, 0, c_white, _a * _al)
	}
	gpu_set_blendmode(bm_add)
}
