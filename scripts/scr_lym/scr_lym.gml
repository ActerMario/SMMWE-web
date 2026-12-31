// ---------- Menús de SMM2 tal cual ----------
// Piezas y curvas de sus menús (casas de Toad, marcador del mapa, botones de entorno), en datafiles/lym.dat y el sprite
// spr_lym (hechos con lym.py). Medidas en sus unidades: 1280x720 con el centro en 0,0 y la Y hacia arriba; _k las pasa a las nuestras (0.3).
// Pieza: 0 nombre, 1 tipo (0 grupo, 1 dibujo, 2 texto, 3 marco), 2 padre, 3 x, 4 y, 5 giro, 6 escala x, 7 escala y, 8 ancho, 9 alto, 10 visible,
// 11 alfa, 12 si su alfa pasa a los hijos, 13 ancla, 14 textura, 15 recorte, 16 color, 17 textura (x, y, giro, escalas), 18 repetición, 19 alto de letra

function lym_ini()
{
	if (variable_global_exists("lym")) exit
	global.lym = { ok: false, d: undefined }
	if (IS_WEB) web_bin_pide("lym.dat")
}
function lym_listo()
{
	lym_ini()
	if (global.lym.ok) return true
	if (IS_WEB) { if (web_bin_listo("lym.dat") == 0) return false }
	var _b = buffer_load("lym.dat")
	if (_b < 0) return false
	var _n = buffer_get_size(_b), _t = buffer_create(_n + 1, buffer_fixed, 1)
	buffer_copy(_b, 0, _n, _t, 0)
	buffer_poke(_t, _n, buffer_u8, 0)
	buffer_seek(_t, buffer_seek_start, 0)
	global.lym.d = json_parse(buffer_read(_t, buffer_string))
	buffer_delete(_t)
	buffer_delete(_b)
	global.lym.ok = true
	return true
}
function lym_nuevo(_n)
{
	if (!lym_listo()) return undefined
	var _l = variable_struct_get(global.lym.d.l, _n), _q = array_length(_l.p), _in = {}
	for (var _i = 0; _i < _q; _i++) variable_struct_set(_in, _l.p[_i][0], _i)
	return { l: _l, in: _in, an: [], ov: {}, tx: {}, izq: false, col: c_white, v: array_create(_q), w: array_create(_q) }
}
function lym_quita(_s, _n)
{
	for (var _i = array_length(_s.an) - 1; _i >= 0; _i--) if (_s.an[_i].n == _n) array_delete(_s.an, _i, 1)
}
function lym_pon(_s, _n, _f, _vel)   // pone en marcha una animación (_vel 0: se queda en ese fotograma)
{
	lym_quita(_s, _n)
	array_push(_s.an, { n: _n, f: _f, v: _vel, a: variable_struct_get(_s.l.a, _n) })
}
function lym_paso(_s)
{
	for (var _i = 0; _i < array_length(_s.an); _i++)
	{
		var _e = _s.an[_i]
		_e.f += _e.v
		if (_e.a[1] == 1) { if (_e.f >= _e.a[0]) _e.f -= _e.a[0] }
		else _e.f = min(_e.f, _e.a[0])
	}
}
function lym_en(_s, _n)   // fotograma por el que va (-1: no está)
{
	for (var _i = 0; _i < array_length(_s.an); _i++) if (_s.an[_i].n == _n) return _s.an[_i].f
	return -1
}
function lym_acaba(_s, _n)
{
	for (var _i = 0; _i < array_length(_s.an); _i++) if (_s.an[_i].n == _n) return (_s.an[_i].f >= _s.an[_i].a[0])
	return true
}
// Cambio hecho por el juego: _cod 0 x, 1 y, 2 giro, 3 escala x, 4 escala y, 7 visible, 8 alfa, 13 textura
function lym_cambia(_s, _pieza, _cod, _v)
{
	variable_struct_set(_s.ov, _pieza + ":" + string(_cod), [variable_struct_get(_s.in, _pieza), _cod, _v])
}
function lym_curva(_k, _f, _cod)
{
	var _n = array_length(_k)
	if (_n <= 3 || _f <= _k[0]) return _k[1]
	if (_cod == 7 || _cod == 13)
	{
		var _r = _k[1]
		for (var _i = 0; _i < _n; _i += 3) { if (_k[_i] > _f) break; _r = _k[_i + 1] }
		return _r
	}
	if (_f >= _k[_n - 3]) return _k[_n - 2]
	var _j = 3
	while (_k[_j] <= _f) _j += 3
	var _t0 = _k[_j - 3], _d = _k[_j] - _t0
	if (_d <= 0) return _k[_j + 1]
	var _p = (_f - _t0) / _d, _p2 = _p * _p, _p3 = _p2 * _p
	return _k[_j - 2] * (2 * _p3 - 3 * _p2 + 1) + _k[_j + 1] * (3 * _p2 - 2 * _p3) + (_k[_j - 1] * (_p3 - 2 * _p2 + _p) + _k[_j + 2] * (_p3 - _p2)) * _d
}
// Calcula dónde cae cada pieza: w = [x, y, giro, escala x, escala y, alfa, visible]
function lym_calcula(_s)
{
	var _p = _s.l.p, _q = array_length(_p)
	for (var _i = 0; _i < _q; _i++)
	{
		var _b = _p[_i], _u = _b[17]
		_s.v[_i] = [_b[3], _b[4], _b[5], _b[6], _b[7], _b[8], _b[9], _b[10], _b[11], _u[0], _u[1], _u[3], _u[4], _b[14]]
	}
	for (var _a = 0; _a < array_length(_s.an); _a++)
	{
		var _e = _s.an[_a], _t = _e.a[2]
		for (var _i = 0; _i < array_length(_t); _i++)
		{
			var _c = _t[_i], _fila = _s.v[_c[0]]
			_fila[@ _c[1]] = lym_curva(_c[2], _e.f, _c[1])
		}
	}
	var _o = variable_struct_get_names(_s.ov)
	for (var _i = 0; _i < array_length(_o); _i++)
	{
		var _c = variable_struct_get(_s.ov, _o[_i]), _fila = _s.v[_c[0]]
		_fila[@ _c[1]] = _c[2]
	}
	for (var _i = 0; _i < _q; _i++)
	{
		var _v = _s.v[_i], _pa = _p[_i][2], _al = clamp(_v[8], 0, 255) / 255
		if (_pa < 0) { _s.w[_i] = [_v[0], _v[1], _v[2], _v[3], _v[4], _al, _v[7], _al]; continue }
		var _w = _s.w[_pa], _an = _p[_i][13], _vx = _v[0], _vy = _v[1]
		if (_an >= 16)   // colocada desde un borde del padre (la puerta de la casa de las bolas)
		{
			var _pv = _s.v[_pa], _po = _p[_pa][13], _bx = (_an div 16) mod 4, _by = (_an div 64) mod 4, _ox = _po mod 4, _oy = (_po div 4) mod 4
			if (_bx > 0) _vx += _pv[5] * (((_bx == 1) ? -0.5 : 0.5) + ((_ox == 1) ? 0.5 : ((_ox == 2) ? -0.5 : 0)))
			if (_by > 0) _vy += _pv[6] * (((_by == 1) ? 0.5 : -0.5) + ((_oy == 1) ? -0.5 : ((_oy == 2) ? 0.5 : 0)))
		}
		var _x = _vx * _w[3], _y = _vy * _w[4], _co = dcos(_w[2]), _se = dsin(_w[2]), _sg = (_w[3] * _w[4] < 0) ? -1 : 1
		_s.w[_i] = [_w[0] + _x * _co - _y * _se, _w[1] + _x * _se + _y * _co, _w[2] + _sg * _v[2], _w[3] * _v[3], _w[4] * _v[4], _al * _w[7], _v[7] * _w[6], (_p[_i][12] == 1) ? _al * _w[7] : _w[7]]
	}
}
function lym_es_hijo(_p, _i, _r)
{
	while (_i >= 0) { if (_i == _r) return true; _i = _p[_i][2] }
	return false
}
// Un dibujo con su textura, que puede ir corrida, repetida o en espejo
function lym_pieza(_t, _x, _y, _an, _al, _ex, _ey, _g, _uv, _wr, _col, _a, _rec)
{
	// _x,_y: esquina de arriba a la izquierda en pantalla. _ex,_ey: tamaño (con signo) en pantalla. _rec: [x0,y0,x1,y1] o undefined
	var _u0 = _uv[0], _v0 = _uv[1], _u1 = _uv[2], _v1 = _uv[3], _co = dcos(_g), _se = dsin(_g)
	if (_u1 == _u0 || _v1 == _v0) exit
	var _nu = 1, _ini = floor(min(_u0, _u1) + 0.0005), _fin = ceil(max(_u0, _u1) - 0.0005)
	var _inv = floor(min(_v0, _v1) + 0.0005), _fiv = ceil(max(_v0, _v1) - 0.0005)
	if (_wr[0] == 0) { _ini = max(_ini, 0); _fin = min(_fin, 1) }
	if (_wr[1] == 0) { _inv = max(_inv, 0); _fiv = min(_fiv, 1) }
	for (var _i = _ini; _i < _fin; _i++)
	for (var _j = _inv; _j < _fiv; _j++)
	{
		var _a0 = clamp(_i, min(_u0, _u1), max(_u0, _u1)), _a1 = clamp(_i + 1, min(_u0, _u1), max(_u0, _u1))
		var _b0 = clamp(_j, min(_v0, _v1), max(_v0, _v1)), _b1 = clamp(_j + 1, min(_v0, _v1), max(_v0, _v1))
		if (_a1 - _a0 < 0.0005 || _b1 - _b0 < 0.0005) continue
		var _fx = (_u1 < _u0), _fy = (_v1 < _v0)
		var _p0 = (_a0 - _u0) / (_u1 - _u0), _p1 = (_a1 - _u0) / (_u1 - _u0), _q0 = (_b0 - _v0) / (_v1 - _v0), _q1 = (_b1 - _v0) / (_v1 - _v0)
		var _s0 = _a0 - _i, _s1 = _a1 - _i, _t0 = _b0 - _j, _t1 = _b1 - _j, _c = 0
		if (_wr[0] == 2 && (_i & 1) != 0) { _c = _s0; _s0 = 1 - _s1; _s1 = 1 - _c; _c = _p0; _p0 = _p1; _p1 = _c }
		if (_wr[1] == 2 && (_j & 1) != 0) { _c = _t0; _t0 = 1 - _t1; _t1 = 1 - _c; _c = _q0; _q0 = _q1; _q1 = _c }
		if (is_array(_rec))   // recortado (solo sin girar)
		{
			var _xa = _x + _p0 * _ex, _xb = _x + _p1 * _ex, _ya = _y + _q0 * _ey, _yb = _y + _q1 * _ey
			var _ka = clamp(_xa, _rec[0], _rec[2]), _kb = clamp(_xb, _rec[0], _rec[2]), _la = clamp(_ya, _rec[1], _rec[3]), _lb = clamp(_yb, _rec[1], _rec[3])
			if (abs(_kb - _ka) < 0.01 || abs(_lb - _la) < 0.01) continue
			var _ds = (_s1 - _s0) / (_xb - _xa), _dt = (_t1 - _t0) / (_yb - _ya)
			_s1 = _s0 + (_kb - _xa) * _ds; _s0 += (_ka - _xa) * _ds
			_t1 = _t0 + (_lb - _ya) * _dt; _t0 += (_la - _ya) * _dt
			_p0 = (_ka - _x) / _ex; _p1 = (_kb - _x) / _ex; _q0 = (_la - _y) / _ey; _q1 = (_lb - _y) / _ey
		}
		var _ox = _p0 * _ex, _oy = _q0 * _ey, _sw = (_s1 - _s0) * _t[3], _sh = (_t1 - _t0) * _t[4]
		draw_sprite_general(spr_lym, _t[0], _t[1] + _s0 * _t[3], _t[2] + _t0 * _t[4], _sw, _sh, _x + _ox * _co + _oy * _se, _y - _ox * _se + _oy * _co,
			(_p1 - _p0) * _ex / _sw, (_q1 - _q0) * _ey / _sh, _g, _col, _col, _col, _col, _a)
	}
}
// Lo pinta con el centro en _x0,_y0. _raiz: solo lo que cuelga de esa pieza ("" = todo)
function lym_dibuja(_s, _x0, _y0, _k, _alfa, _raiz)
{
	lym_calcula(_s)
	var _p = _s.l.p, _q = array_length(_p), _tt = global.lym.d.t, _r = (_raiz == "") ? -1 : variable_struct_get(_s.in, _raiz)
	var _tij = variable_struct_exists(_s.in, "N_Scissor_00") ? _s.in.N_Scissor_00 : -1, _rec = undefined
	if (_tij >= 0)
	{
		var _w = _s.w[_tij], _bx = _p[_tij][8] * _w[3] * _k / 2, _by = _p[_tij][9] * _w[4] * _k / 2
		_rec = [_x0 + _w[0] * _k - _bx, _y0 - _w[1] * _k - _by, _x0 + _w[0] * _k + _bx, _y0 - _w[1] * _k + _by]
		if (variable_struct_exists(_s.in, "W_Frame_00"))   // las tiras no pasan nunca del marco (al ganar se encoge)
		{
			var _m = _s.in.W_Frame_00, _wm = _s.w[_m], _mx = abs(_s.v[_m][5] * _wm[3]) * _k / 2 - 1, _my = abs(_s.v[_m][6] * _wm[4]) * _k / 2 - 1
			_rec = [max(_rec[0], _x0 + _wm[0] * _k - _mx), max(_rec[1], _y0 - _wm[1] * _k - _my), min(_rec[2], _x0 + _wm[0] * _k + _mx), min(_rec[3], _y0 - _wm[1] * _k + _my)]
		}
	}
	for (var _i = 0; _i < _q; _i++)
	{
		var _b = _p[_i], _w = _s.w[_i], _a = _w[5] * _alfa
		if (_b[1] == 0 || _w[6] <= 0 || _a <= 0.004) continue
		if (_r >= 0) { if (!lym_es_hijo(_p, _i, _r)) continue }
		var _v = _s.v[_i], _an = _v[5] * _w[3] * _k, _al = _v[6] * _w[4] * _k, _o = _b[13], _x = _x0 + _w[0] * _k, _y = _y0 - _w[1] * _k
		if (_b[1] == 1)
		{
			var _c = _b[16], _co = make_colour_rgb(_c[0], _c[1], _c[2])
			_a *= _c[3] / 255
			var _ox = ((_o mod 4) == 0) ? -0.5 : (((_o mod 4) == 1) ? 0 : -1), _oy = (((_o div 4) mod 4) == 0) ? -0.5 : ((((_o div 4) mod 4) == 1) ? 0 : -1)
			var _r2 = (_tij >= 0) ? (lym_es_hijo(_p, _i, _tij) ? _rec : undefined) : undefined
			if (_v[13] < 0)   // de un color liso
			{
				if (_c[0] + _c[1] + _c[2] == 0) _a = 1 - power(1 - min(_a, 0.999), 1 / 2.2)   // SMM2 mezcla el negro con la luz lineal
				draw_set_colour(_co); draw_set_alpha(_a)
				var _xa = _x + _ox * _an, _ya = _y + _oy * _al
				if (_an >= 380) { _xa = vista_x() - 1; _an = vista_w() + 2; if (_al >= 200) { _ya = vista_y() - 1; _al = vista_h() + 2 } }
				if (string_pos("Base_00", _b[0]) > 0) px_roundrect(_xa, _ya, _xa + _an, _ya + _al, 4, 4, false)
				else draw_rectangle(_xa, _ya, _xa + _an, _ya + _al, false)
				draw_set_alpha(1)
				continue
			}
			var _dx = _ox * _an, _dy = _oy * _al, _cs = dcos(_w[2]), _sn = dsin(_w[2]), _uv = _b[15]
			var _m = [(_uv[0] - 0.5) * _v[11] + 0.5 + _v[9], (_uv[1] - 0.5) * _v[12] + 0.5 + _v[10], (_uv[2] - 0.5) * _v[11] + 0.5 + _v[9], (_uv[3] - 0.5) * _v[12] + 0.5 + _v[10]]
			lym_pieza(_tt[_v[13]], _x + _dx * _cs + _dy * _sn, _y - _dx * _sn + _dy * _cs, 0, 0, _an, _al, _w[2], _m, _b[18], _co, _a, _r2)
		}
		else if (_b[1] == 2)
		{
			var _t = variable_struct_get(_s.tx, _b[0])
			if (is_undefined(_t) || _t == "") continue
			var _e = _b[19] * _w[4] * _k / 10.8, _e2 = min(_e, abs(_an) / max(1, string_width(_t)))
			var _ty = _y + texto_dy() * _e
			if (_b[0] == "T_Guide_00") { _x += 8.8 * _k / 0.3; _ty = _y + (global.hd ? -0.5 : 0.5) * _e }   // va a la derecha de su botón A, los dos centrados
			draw_set_alpha(_a); draw_set_valign(fa_middle)
			draw_set_colour((_b[16][0] == 0 || string_pos("Sh_", _b[0]) > 0) ? c_black : ((string_pos("T_Rule", _b[0]) > 0) ? make_colour_rgb(96, 24, 8) : c_white))
			if (string_pos("Sh_", _b[0]) > 0) draw_set_alpha(_a * 0.45)
			if (_s.izq) { draw_set_halign(fa_left); draw_text_transformed(_x + ((((_o mod 4) == 0) ? -0.5 : (((_o mod 4) == 1) ? 0 : -1)) * abs(_an)), _y + texto_dy() * _e, _t, _e2, _e, 0) }
			else { draw_set_halign(fa_center); draw_text_transformed(_x, _ty, _t, _e2, _e, 0) }
			draw_set_alpha(1); draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
		}
		else if (_b[0] == "W_Frame_00" && _tij >= 0)   // el marco de la ruleta: naranja y negro
		{
			var _xa = _x - _an / 2, _ya = _y - _al / 2, _gn = 15 * _w[3] / 3 * _k, _gm = 9 * _w[3] / 3 * _k
			draw_set_alpha(_a)
			draw_set_colour(make_colour_rgb(231, 184, 72))
			draw_rectangle(_xa, _ya, _xa + _an, _ya + _gn, false); draw_rectangle(_xa, _ya + _al - _gn, _xa + _an, _ya + _al, false)
			draw_rectangle(_xa, _ya + _gn, _xa + _gn, _ya + _al - _gn, false); draw_rectangle(_xa + _an - _gn, _ya + _gn, _xa + _an, _ya + _al - _gn, false)
			draw_set_colour(c_black)
			_xa += _gn; _ya += _gn; _an -= _gn * 2; _al -= _gn * 2
			draw_rectangle(_xa, _ya, _xa + _an, _ya + _gm, false); draw_rectangle(_xa, _ya + _al - _gm, _xa + _an, _ya + _al, false)
			draw_rectangle(_xa, _ya + _gm, _xa + _gm, _ya + _al - _gm, false); draw_rectangle(_xa + _an - _gm, _ya + _gm, _xa + _an, _ya + _al - _gm, false)
			draw_set_alpha(1); draw_set_colour(c_white)
		}
	}
}
// Botón A con su texto, como los de SMM2 (aquí también se toca)
function lym_guia(_s, _x0, _y0, _k)
{
	if (!variable_struct_exists(_s.in, "L_ABtn_00")) exit
	var _w = _s.w[_s.in.L_ABtn_00]
	if (_w[5] <= 0.01 || _w[6] <= 0) exit
	var _r = 27 * _k * abs(_w[3]) / 0.7, _g = _s.in.T_Guide_00, _wg = _s.w[_g], _b = _s.l.p[_g], _t = string(_s.tx.T_Guide_00)
	var _an = min(string_width(_t) * _b[19] * _wg[4] * _k / 10.8, abs(_s.v[_g][5] * _wg[3] * _k))   // lo que ocupa el texto
	var _x = _x0 + _wg[0] * _k + 8.8 * _k / 0.3 - _an / 2 - 3 - _r * 0.9, _y = _y0 - _wg[1] * _k
	draw_set_alpha(_w[5]); draw_set_colour(make_colour_rgb(255, 214, 72)); draw_circle(_x, _y, _r * 0.9, false)
	draw_set_colour(c_white); draw_circle(_x, _y, _r * 0.78, false)
	draw_set_colour(make_colour_rgb(70, 24, 16)); draw_set_halign(fa_center); draw_set_valign(fa_middle)
	draw_text_transformed(_x + (global.hd ? 0.95 : 0.5), _y + (global.hd ? -0.6 : 0.5), "A", 0.9, 0.9, 0)
	draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_alpha(1); draw_set_colour(c_white)
}
