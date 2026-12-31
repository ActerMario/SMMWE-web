// ---------- Los personajes del Modo Historia, en 3D ----------
// Modelos, animaciones y luz de Super Mario Maker 2 (datafiles/hist3d.dat y hist3d_t0-2.png, hechos con hist/h3d.py)

function h3_ini()
{
	if (variable_global_exists("h3")) exit
	global.h3 = { ok: false, dat: -1, base: 0, idx: undefined, f: -1, u: undefined, vb: ds_map_create(), an: ds_map_create(), act: ds_map_create(), lista: [], tex: [], s4: -1, s2: -1, foto: -1, ult: -1, ulte: 1 }
	if (IS_WEB) web_bin_pide("hist3d.dat")
	// 41 telas en tres tiras de 14: muchos móviles no pueden con una imagen de más de 4096 y la pintan negra
	for (var _i = 0; _i < 3; _i++) array_push(global.h3.tex, sprite_add("hist3d_t" + string(_i) + ".png", (_i == 2) ? 13 : 14, false, false, 0, 0))
}
function h3_listo()
{
	h3_ini()
	var _m = global.h3
	if (_m.ok) return true
	for (var _i = 0; _i < 3; _i++)
	{
		if (!sprite_exists(_m.tex[_i])) return false
		if (sprite_get_width(_m.tex[_i]) < 128) return false
	}
	if (IS_WEB) { if (web_bin_listo("hist3d.dat") == 0) return false }
	_m.dat = buffer_load("hist3d.dat")
	if (_m.dat < 0) return false
	var _n = buffer_peek(_m.dat, 0, buffer_u32), _t = buffer_create(_n + 1, buffer_fixed, 1)
	buffer_copy(_m.dat, 4, _n, _t, 0)
	buffer_poke(_t, _n, buffer_u8, 0)
	buffer_seek(_t, buffer_seek_start, 0)
	_m.idx = json_parse(buffer_read(_t, buffer_string))
	buffer_delete(_t)
	_m.base = 4 + _n
	vertex_format_begin()
	vertex_format_add_position_3d()
	vertex_format_add_texcoord()
	vertex_format_add_texcoord()
	vertex_format_add_texcoord()
	_m.f = vertex_format_end()
	_m.u = { h: shader_get_uniform(sh_hist, "u_h"), g: shader_get_uniform(sh_hist, "u_g"), v: shader_get_uniform(sh_hist, "u_v"), c: shader_get_uniform(sh_hist, "u_c"), r: shader_get_uniform(sh_hist, "u_r"), s: shader_get_uniform(sh_hist, "u_s"), uv: shader_get_uniform(sh_hist, "u_uv"), m: shader_get_uniform(sh_hist, "u_m"), d: shader_get_uniform(sh_hist, "u_d") }
	_m.ok = true
	return true
}
function h3_trozo(_k)
{
	var _d = variable_struct_get(global.h3.idx, _k), _t = buffer_create(_d[1], buffer_fixed, 1)
	buffer_copy(global.h3.dat, global.h3.base + _d[0], _d[1], _t, 0)
	var _r = buffer_decompress(_t)
	buffer_delete(_t)
	return _r
}
function h3_pieza(_k)
{
	var _vb = global.h3.vb
	if (ds_map_exists(_vb, _k)) return ds_map_find_value(_vb, _k)
	var _b = h3_trozo(_k), _v = vertex_create_buffer_from_buffer(_b, global.h3.f)
	buffer_delete(_b)
	vertex_freeze(_v)
	ds_map_add(_vb, _k, _v)
	return _v
}
function h3_anim(_k)
{
	var _an = global.h3.an
	if (ds_map_exists(_an, _k)) return ds_map_find_value(_an, _k)
	var _b = h3_trozo(_k)
	ds_map_add(_an, _k, _b)
	return _b
}
// Coloca un personaje para este fotograma. _id: su nombre (para que gire y cambie de postura poco a poco); _q: el muñeco; _n: la animación
// _t: fotograma (60 por segundo); _bucle; _x, _y, _z: los pies, en el mundo; _yaw: hacia dónde mira (0 a la cámara, 90 a la derecha)
// _alto: lo que está por encima del suelo (la sombra se queda abajo)
function h3_pon(_id, _q, _n, _t, _bucle, _x, _y, _z, _yaw, _alto = 0)
{
	if (!h3_listo()) exit
	var _m = global.h3, _i = variable_struct_get(_m.idx._i, _q), _nf = variable_struct_get(_i.a, _n), _c = _i.h * 12, _a
	if (ds_map_exists(_m.act, _id)) _a = ds_map_find_value(_m.act, _id)
	else { _a = { q: "", n: "", pose: [], ant: [], mez: 1, yaw: _yaw }; ds_map_add(_m.act, _id, _a) }
	if (_a.q != _q) { _a.q = _q; _a.n = _n; _a.mez = 1; _a.pose = array_create(360, 0); _a.ant = array_create(360, 0) }
	else if (_a.n != _n) { _a.n = _n; _a.mez = 0; array_copy(_a.ant, 0, _a.pose, 0, 360) }
	_a.mez = min(1, _a.mez + 0.125)
	_a.yaw += angle_difference(_yaw, _a.yaw) * 0.22
	var _b = h3_anim(_q + "." + _n), _f = _t / 2
	if (_bucle) _f = _f mod _nf
	else _f = clamp(_f, 0, _nf - 0.01)
	var _e = floor(_f), _w = _f - _e, _o = _e * _c * 4, _o2 = _o + _c * 4, _p = _a.pose, _k = _a.mez * _a.mez * (3 - 2 * _a.mez), _v
	for (var i = 0; i < _c; i++)
	{
		_v = buffer_peek(_b, _o + i * 4, buffer_f32)
		_v += (buffer_peek(_b, _o2 + i * 4, buffer_f32) - _v) * _w
		if (_k < 1) _v = lerp(_a.ant[i], _v, _k)
		_p[@ i] = _v
	}
	array_push(_m.lista, [_i, _q, _p, _x, _y, _z, _a.yaw, _alto, h3_ve(variable_struct_get(_i.v, _n), _f * 2), 0, 0, _id])
}
// Qué piezas se ven en ese fotograma (la cara, los ojos y las manos cambian de forma): _l es [[desde, [piezas]], ...]
function h3_ve(_l, _t)
{
	var _r = _l[0][1]
	for (var i = 1; i < array_length(_l); i++) { if (_l[i][0] > _t) break; _r = _l[i][1] }
	return _r
}
// Cada Toad lleva su casco y su chaleco, como en Super Mario Maker 2: el de los encargos de gris y los demás cada uno de un color
function h3_uniforme(_id)
{
	switch (string_replace(_id, "op_", ""))
	{
		case "qc": case "tareas": return 6;
		case "k1": case "t1": return 1;
		case "k2": case "t2": return 2;
		case "k3": case "t3": return 3;
		case "k5": case "duerme": return 5;
	}
	if (string_copy(_id, 1, 6) == "obrero") return 1 + real(string_digits(_id)) mod 5;
	return 0;
}
function h3_pinta(_som, _c)
{
	var _m = global.h3, _u = _m.u, _l = _m.lista, _d, _i, _p, _uv
	shader_set(sh_hist)
	shader_set_uniform_f(_u.s, _som)
	shader_set_uniform_f(_u.c, _c[0], _c[1], _c[2], _c[3])
	shader_set_uniform_f(_u.r, _c[4], _c[5], _c[6], _c[7])
	for (var i = 0; i < array_length(_l); i++)
	{
		_d = _l[i]; _i = _d[0]
		shader_set_uniform_f_array(_u.h, _d[2])
		shader_set_uniform_f(_u.g, dcos(_d[6]), dsin(_d[6]))
		shader_set_uniform_f(_u.v, _d[3], _d[4], _d[5], _d[7])
		if (_som == 1 && _d[1] == "bandera") continue
		var _ve = _d[8], _un = 0
		if (_d[1] == "toad" || _d[1] == "obrero") _un = h3_uniforme(_d[11])
		for (var _k = 0; _k < array_length(_ve); _k++)
		{
			var j = _ve[_k]
			_p = _i.p[j]
			var _te = _p[0]
			if (_un > 0)
			{
				if (_te == _m.idx._v[0][0]) _te = _m.idx._v[_un][0]
				else if (_te == _m.idx._v[0][1]) _te = _m.idx._v[_un][1]
			}
			var _ts = _m.tex[_te div 14]
			_te = _te mod 14
			_uv = sprite_get_uvs(_ts, _te)
			if (array_length(_p) > 3) shader_set_uniform_f(_u.d, _d[9], _d[10])   // las pupilas de Mario
			else shader_set_uniform_f(_u.d, 0, 0)
			shader_set_uniform_f(_u.uv, _uv[0], _uv[1], _uv[2] - _uv[0], _uv[3] - _uv[1])
			shader_set_uniform_f(_u.m, _p[1], _p[2], _som)
			vertex_submit(h3_pieza(_d[1] + "_" + string(j)), pr_trianglelist, sprite_get_texture(_ts, _te))
		}
	}
	shader_reset()
}
function h3_sf(_s, _w, _h)
{
	if (_s != -1) { if (surface_exists(_s)) { if (surface_get_width(_s) == _w && surface_get_height(_s) == _h) return _s; surface_free(_s) } }
	return surface_create(_w, _h)
}
// ---------- La escena: el castillo, el campo y el cielo (datafiles/hist3e.*, hechos con hist/h3e.py) ----------
function h3e_ini()
{
	if (variable_global_exists("h3e")) exit
	global.h3e = { ok: false, dat: -1, base: 0, idx: undefined, vb: ds_map_create(), ta: -1, tl: -1, u: undefined, luz: 0 }
	if (IS_WEB) web_bin_pide("hist3e.dat")
	global.h3e.ta = sprite_add("hist3e_a.png", 1, false, false, 0, 0)
	global.h3e.tl = sprite_add("hist3e_l.png", 1, false, false, 0, 0)
}
function h3e_listo()
{
	h3e_ini()
	var _m = global.h3e
	if (_m.ok) return true
	if (!h3_listo() || !sprite_exists(_m.ta) || !sprite_exists(_m.tl)) return false
	if (sprite_get_width(_m.ta) < 2048 || sprite_get_width(_m.tl) < 2048) return false
	if (IS_WEB) { if (web_bin_listo("hist3e.dat") == 0) return false }
	_m.dat = buffer_load("hist3e.dat")
	if (_m.dat < 0) return false
	var _n = buffer_peek(_m.dat, 0, buffer_u32), _t = buffer_create(_n + 1, buffer_fixed, 1)
	buffer_copy(_m.dat, 4, _n, _t, 0)
	buffer_poke(_t, _n, buffer_u8, 0)
	buffer_seek(_t, buffer_seek_start, 0)
	_m.idx = json_parse(buffer_read(_t, buffer_string))
	buffer_delete(_t)
	_m.base = 4 + _n
	_m.u = { c: shader_get_uniform(sh_hist_e, "u_c"), r: shader_get_uniform(sh_hist_e, "u_r"), a: shader_get_uniform(sh_hist_e, "u_a"), ta: shader_get_uniform(sh_hist_e, "u_ta"), tl: shader_get_uniform(sh_hist_e, "u_tl"), m: shader_get_uniform(sh_hist_e, "u_m"), s: shader_get_sampler_index(sh_hist_e, "s_luz") }
	_m.ok = true
	return true
}
// Una pieza en (_x, _y, _z) a tamaño _e; si no existe (hay piezas sin parte transparente) no hace nada
function h3e_pieza(_k, _x = 0, _y = 0, _z = 0, _e = 1)
{
	var _m = global.h3e, _v
	if (!variable_struct_exists(_m.idx, _k)) exit
	if (ds_map_exists(_m.vb, _k)) _v = ds_map_find_value(_m.vb, _k)
	else
	{
		var _d = variable_struct_get(_m.idx, _k), _t = buffer_create(_d[1], buffer_fixed, 1)
		buffer_copy(_m.dat, _m.base + _d[0], _d[1], _t, 0)
		var _b = buffer_decompress(_t)
		buffer_delete(_t)
		_v = vertex_create_buffer_from_buffer(_b, global.h3.f)
		buffer_delete(_b)
		vertex_freeze(_v)
		ds_map_add(_m.vb, _k, _v)
	}
	shader_set_uniform_f(_m.u.a, _x, _y, _z, _e)
	vertex_submit(_v, pr_trianglelist, sprite_get_texture(_m.ta, 0))
}
// Dónde cae en la vista (384 x 216) un punto del mundo: [x, y, distancia]. _c: { x, y, z, p (inclinación), f (distancia focal en píxeles) }
function h3_sitio(_c, _x, _y, _z)
{
	var _co = cos(_c.p), _se = sin(_c.p), _yy = _y - _c.y, _zz = _z - _c.z, _d = max(1, _yy * _se - _zz * _co)
	return [192 + (_x - _c.x) * _c.f / _d, 108 - (_yy * _co + _zz * _se) * _c.f / _d, _d];
}
// Todo: _est[i] es [cómo está la parte (0, 1, 2), tamaño]; _luz de 0 (campo vacío) a 1 (castillo entero). (_x, _y): esquina de la pantalla
function h3_escena(_c, _est, _luz, _flores, _x, _y, _w, _h, _demo = false)   // _demo: el castillo de la presentación, que es otro
{
	var _m = global.h3, _e = global.h3e, _u = _e.u
	var _i, _q
	// Banderas: donde acaba cada tejado
	// (las tres primeras son también las del castillo de la presentación)
	var _ba = [[1, 169.6, 281.4, -552], [4, -102.5, 392.8, -461.8], [8, -0.2, 445.8, -478], [9, -370, 273, -350], [10, 368, 273, -350]]
	for (_i = 0; _i < 5; _i++) { _q = _ba[_i]; if (_demo ? (_i < 3) : (_est[_q[0]][0] == 2 && _est[_q[0]][1] > 0.9)) h3_pon("ban" + string(_i), "bandera", "Wait", current_time * 0.06 + _i * 70, true, _q[1], _q[2], _q[3], 0) }
	var _d = global.hd ? 2 : 1, _k = (global.ligero || global.rendimiento ? 1 : 2) * _d, _tf = gpu_get_texfilter(), _uv
	_w = ceil(_w); _h = ceil(_h)
	_m.s4 = h3_sf(_m.s4, _w * _k, _h * _k)
	var _cam = [_c.x, _c.y, _c.z, _c.f * _k, cos(_c.p), sin(_c.p), _w * _k / 2, _h * _k / 2]
	if (variable_struct_exists(_c, "w")) _cam[6] += tan(_c.w) * _cam[3]   // giro a los lados (solo en la presentación, y poquito)
	surface_set_target(_m.s4)
	draw_clear_alpha(c_black, 1)
	gpu_set_ztestenable(true)
	gpu_set_zwriteenable(true)
	gpu_set_blendenable(false)
	gpu_set_texfilter(true)
	shader_set(sh_hist_e)
	shader_set_uniform_f(_u.c, _cam[0], _cam[1], _cam[2], _cam[3])
	shader_set_uniform_f(_u.r, _cam[4], _cam[5], _cam[6], _cam[7])
	_uv = sprite_get_uvs(_e.ta, 0)
	shader_set_uniform_f(_u.ta, _uv[0], _uv[1], _uv[2] - _uv[0], _uv[3] - _uv[1])
	_uv = sprite_get_uvs(_e.tl, 0)
	shader_set_uniform_f(_u.tl, _uv[0], _uv[1], _uv[2] - _uv[0], _uv[3] - _uv[1])
	shader_set_uniform_f(_u.m, _luz)
	texture_set_stage(_u.s, sprite_get_texture(_e.tl, 0))
	gpu_set_texfilter_ext(_u.s, true)
	var _px = [0, 0, -369, 369, 0, 0, -369, 369, 0, -369, 369, 0], _pz = [-330, -330, -340, -340, -420, -440, -350, -350, -470, -350, -350, -180], _py = [0, 0, 0, 0, 128, 240, 128, 128, 330, 230, 230, 90]
	for (var _v = 0; _v < 2; _v++)
	{
		var _t = _v ? "_t" : ""
		if (_v) { gpu_set_blendenable(true); gpu_set_zwriteenable(false); gpu_set_colorwriteenable(true, true, true, false) }
		h3e_pieza("cielo" + _t); h3e_pieza("suelo" + _t); h3e_pieza("fijo" + _t); h3e_pieza("monte" + _t)
		h3e_pieza((_flores ? "flor" : "planta") + _t)
		if (_demo) h3e_pieza("demo" + _t)
		if (_est[0][0] == 0) h3e_pieza("antes" + _t)
		if (_est[6][0] != 2) h3e_pieza("hueco6" + _t)   // la hierba donde irán los escalones de cada torre
		if (_est[7][0] != 2) h3e_pieza("hueco7" + _t)
		for (_i = 0; _i < array_length(_est); _i++)
		{
			_q = _est[_i]
			if (_q[0] == 0) continue
			h3e_pieza((_q[0] == 2 ? "c" : "b") + string(_i) + _t, _px[_i] * (1 - _q[1]), _py[_i] * (1 - _q[1]), _pz[_i] * (1 - _q[1]), _q[1])
		}
	}
	gpu_set_blendenable(false); gpu_set_zwriteenable(true)
	shader_reset()
	draw_set_colour(c_white)
	draw_set_alpha(1)
	if (array_length(_m.lista) > 0)
	{
		// Las sombras se apuntan en la opacidad del lienzo (así no se suman unas con otras) y luego lo oscurecen
		gpu_set_colorwriteenable(false, false, false, true)
		gpu_set_zwriteenable(false)
		h3_pinta(1, _cam)
		gpu_set_ztestenable(false)
		gpu_set_colorwriteenable(true, true, true, false)
		gpu_set_blendenable(true)
		gpu_set_blendmode_ext(bm_zero, bm_dest_alpha)
		draw_rectangle(-2, -2, _w * _k + 2, _h * _k + 2, false)
		gpu_set_blendmode(bm_normal)
		gpu_set_blendenable(false)
		gpu_set_colorwriteenable(true, true, true, true)
		gpu_set_ztestenable(true)
		gpu_set_zwriteenable(true)
		h3_pinta(0, _cam)
		gpu_set_ztestenable(false)
		gpu_set_colorwriteenable(false, false, false, true)
		draw_rectangle(-2, -2, _w * _k + 2, _h * _k + 2, false)
	}
	gpu_set_colorwriteenable(true, true, true, true)
	gpu_set_ztestenable(false)
	gpu_set_zwriteenable(false)
	surface_reset_target()
	var _s = _m.s4
	if (_k > _d)
	{
		_m.s2 = h3_sf(_m.s2, _w * _d, _h * _d)
		surface_set_target(_m.s2)
		draw_surface_ext(_m.s4, 0, 0, _d / _k, _d / _k, 0, c_white, 1)
		surface_reset_target()
		_s = _m.s2
	}
	_m.ult = _s
	_m.ulte = _d
	gpu_set_texfilter(false)
	camera_apply(view_camera[0])
	draw_surface_ext(_s, _x, _y, 1 / _d, 1 / _d, 0, c_white, 1)
	gpu_set_blendenable(true)
	gpu_set_blendmode(bm_normal)
	gpu_set_texfilter(_tf)
	_m.lista = []
}
// Se guarda lo que se ve ahora mismo (para el cohete que lo borra todo)
function h3_foto()
{
	var _m = global.h3
	if (_m.ult == -1) exit
	if (!surface_exists(_m.ult)) exit
	_m.foto = h3_sf(_m.foto, surface_get_width(_m.ult), surface_get_height(_m.ult))
	surface_copy(_m.foto, 0, 0, _m.ult)
	_m.fotoe = _m.ulte
}
function h3_libera()
{
	if (!variable_global_exists("h3")) exit
	var _m = global.h3
	if (_m.s4 != -1) { if (surface_exists(_m.s4)) surface_free(_m.s4) }
	if (_m.s2 != -1) { if (surface_exists(_m.s2)) surface_free(_m.s2) }
	if (_m.foto != -1) { if (surface_exists(_m.foto)) surface_free(_m.foto) }
	_m.foto = -1
	_m.ult = -1
	_m.s4 = -1
	_m.s2 = -1
	ds_map_clear(_m.act)
	_m.lista = []
}
