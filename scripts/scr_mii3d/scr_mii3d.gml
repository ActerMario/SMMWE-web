// ---------- El Mii en 3D de verdad ----------
// El cuerpo, sus animaciones (60 por segundo) y los gorros son los de Super Mario Maker 2; la cabeza, el pelo, la nariz,
// las gafas y los rasgos, los modelos de los Mii de Nintendo. Todo va en datafiles/mii3d.dat (hecho con mii3/juego.py):
// no se pide nada a internet, así que los cambios salen al momento.
// La luz y las medidas están sacadas comparando con los dibujos oficiales de Mii Studio.
#macro M3_CAB 19

function m3_ini()
{
	if (variable_global_exists("m3")) exit
	global.m3 = { ok: false, pedido: false, dat: -1, base: 0, idx: undefined, vb: ds_map_create(), an: ds_map_create(), f: -1, caras: ds_map_create(), ord: [], sf: ds_map_create(),
		op: -1, opk: "", opf: array_create(12, -1), opt: 0, celda: -1, tmp: -1, ropa: array_create(6, -1), rani: ds_map_create(), mesa: -1 }
	global.m3_pose = array_create(240, 0)
	global.m3_firme = undefined                 // de pie, para enseñar la ropa
	global.m3_mesa = false                      // el próximo Mii grande, en su peana
	global.m3_ant = array_create(240, 0)
	global.m3_quieto = array_create(240, 0)     // solo la cabeza, sin cuerpo
	global.m3_quieto[M3_CAB * 12] = 1; global.m3_quieto[M3_CAB * 12 + 5] = 1; global.m3_quieto[M3_CAB * 12 + 10] = 1
	global.m3_nom = "animWaitNintendo"
	global.m3_t0 = 0            // cuándo empezó la animación
	global.m3_fin = 0           // cuándo acaba (0 = la de estar quieto)
	global.m3_otra = 0          // cuándo hará algo
	global.m3_mez = 0           // cuándo se cambió de animación (se mezclan)
	global.m3_cuadro = -1
	global.m3_zonas = []
	global.m3_giro = { yaw: 0, pit: 0, vy: 0, vp: 0, cogido: false, mx: 0, my: 0, mov: 0, vista: 0, zoom: 1, zq: 1, dos: -1 }
	global.m3_zoom = false   // (el siguiente Mii grande se puede acercar: el del editor)
	global.m3_ojo_g = [3,4,4,4,3,4,4,4,3,4,4,4,4,3,3,4,4,4,3,3,4,3,4,3,3,4,3,4,4,3,4,4,4,3,3,3,4,4,3,3,3,4,4,3,3,3,3,3,3,3,3,3,4,4,4,4,3,4,4,3]
	global.m3_ceja_g = [6,6,5,7,6,7,6,7,4,7,6,8,5,5,6,6,7,7,6,6,5,6,7,5]
	global.m3_gor = [[1, 4.08, 0.411], [1, 4.15, 0.382], [3, 1.62, 1.23], [2, 3.24, 0.584], [2, 2.98, 0.689], [3, 1.13, 1.429], [2, 2.77, 0.771], [2, 3.55, 0.506], [1, 4.13, 0.289], [2, 2.96, 0.704], [2, 3.4, 0.65], [1, 4.21, 0.195], [0, 4.47, 0.092], [2, 2.75, 0.785], [2, 2.9, 0.726], [1, 3.75, 0.379], [1, 4.34, 0.194], [0, 9.59, -0.036], [0, 9.59, -0.036], [1, 4.07, 0.336], [2, 3.24, 0.584], [2, 2.93, 0.707], [2, 3.17, 0.611], [2, 3.24, 0.584], [2, 3.24, 0.584], [1, 4.0, 0.408], [1, 4.15, 0.382], [0, 7.34, 0.105], [2, 3.19, 0.603], [2, 3.19, 0.603], [0, 9.59, -0.036], [2, 2.49, 0.885]]
	global.m3_cen = [[0.2351, 0.0074, 0.182, 0.2433], [0.2412, 0.0094, 0.1932, 0.2458], [0.2353, -0.0025, 0.1864, 0.2418], [0.2432, -0.0113, 0.2068, 0.2453], [0.2415, -0.0032, 0.2121, 0.2448], [0.2435, 0.0152, 0.2264, 0.2457], [0.238, 0.0085, 0.2098, 0.2431], [0.2363, -0.0025, 0.189, 0.2421], [0.2343, -0.0025, 0.1947, 0.2418], [0.2419, 0.0115, 0.1969, 0.2458], [0.2352, 0.0009, 0.1935, 0.242], [0.2374, -0.0125, 0.2136, 0.2423]]
	if (IS_WEB) web_bin_pide("mii3d.dat")
	global.m3.ojos = sprite_add("mii3_ojos.png", 60, false, false, 0, 0)
	global.m3.cejas = sprite_add("mii3_cejas.png", 30, false, false, 0, 0)
	global.m3.bocas = sprite_add("mii3_bocas.png", 36, false, false, 0, 0)
	global.m3.capas = sprite_add("mii3_capas.png", 24, false, false, 0, 0)
	global.m3.nariz = sprite_add("mii3_nariz.png", 18, false, false, 0, 0)
	global.m3.gor0 = sprite_add("mii3_gorros0.png", 16, false, false, 0, 0)
	global.m3.gor1 = sprite_add("mii3_gorros1.png", 16, false, false, 0, 0)
}
function m3_esta(_s, _w) { return sprite_exists(_s) && sprite_get_width(_s) >= _w }
// ¿Está todo cargado? (en la web los dibujos llegan un poco después)
function m3_listo()
{
	if (global.m3.ok) return true
	var _m = global.m3
	if (!m3_esta(_m.ojos, 64) || !m3_esta(_m.cejas, 64) || !m3_esta(_m.bocas, 64) || !m3_esta(_m.capas, 128) || !m3_esta(_m.nariz, 128)) return false
	if (_m.dat == -1)
	{
		if (IS_WEB) { if (web_bin_listo("mii3d.dat") == 0) return false }
		_m.dat = buffer_load("mii3d.dat")
		if (_m.dat < 0) { _m.dat = -1; return false }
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
		_m.u = {}
		var _u = ["h", "e", "g", "v", "t", "p", "c", "m", "uv"]
		for (var i = 0; i < 9; i++) variable_struct_set(_m.u, _u[i], shader_get_uniform(sh_mii, "u_" + _u[i]))
		_m.ur = shader_get_uniform(sh_mii_rasgo, "u_r")
		_m.ug = shader_get_uniform(sh_mii_rasgo, "u_g")
		_m.ub = shader_get_uniform(sh_mii_rasgo, "u_b")
		_m.un = shader_get_uniform(sh_mii_rasgo, "u_n")
		mii_editor_ini()
	}
	_m.ok = true
	return true
}
function m3_hay(_k) { return variable_struct_exists(global.m3.idx, _k) }
// Un trozo del archivo, ya descomprimido
function m3_trozo(_k)
{
	var _d = variable_struct_get(global.m3.idx, _k), _t = buffer_create(_d[1], buffer_fixed, 1)
	buffer_copy(global.m3.dat, global.m3.base + _d[0], _d[1], _t, 0)
	var _r = buffer_decompress(_t)
	buffer_delete(_t)
	return _r
}
function m3_pieza(_k)
{
	if (ds_map_exists(global.m3.vb, _k)) return ds_map_find_value(global.m3.vb, _k)
	var _b = m3_trozo(_k), _v = vertex_create_buffer_from_buffer(_b, global.m3.f)
	buffer_delete(_b)
	vertex_freeze(_v)
	ds_map_add(global.m3.vb, _k, _v)
	return _v
}
function m3_anim(_n)
{
	if (ds_map_exists(global.m3.an, _n)) return ds_map_find_value(global.m3.an, _n)
	var _b = m3_trozo("a_" + _n)
	ds_map_add(global.m3.an, _n, _b)
	return _b
}
// ---- La ropa y la peana de Super Mario Maker 2 (hechas con mii3/ropa.py; la lista va en el índice de mii3d.dat) ----
function m3_prenda(_q, _v)
{
	var _r = global.m3.idx._ropa, _l   // (en HTML5, un índice detrás de una condición entre paréntesis no va)
	if (_q == MII_CAMISA) _l = _r.Tops
	else if (_q == MII_PANTALON) _l = _r.Bottoms
	else _l = _r.All
	return _l[_v - 1];
}
// Dibujo de una tela: [sprite, cuadro], o undefined si aún se está cargando. _i = celda (-1: la animada _an)
function m3_tela(_i, _an)
{
	var _m = global.m3, _s
	if (_i < 0)
	{
		var _a = variable_struct_get(_m.idx._ropa_an, _an), _n = _a[0], _c = _a[2], _f = 0, _t = (current_time * 0.06) mod _a[1]
		if (!ds_map_exists(_m.rani, _an)) ds_map_add(_m.rani, _an, sprite_add("mii3_an_" + _an + ".png", _n, false, false, 0, 0))
		_s = ds_map_find_value(_m.rani, _an)
		if (!m3_esta(_s, 64)) return undefined
		for (var j = 0; j < array_length(_c); j += 2) { if (_c[j] > _t) break; _f = _c[j + 1] }
		return [_s, _f]
	}
	var _h = _i div 16
	if (_m.ropa[_h] == -1) _m.ropa[_h] = sprite_add("mii3_ropa" + string(_h) + ".png", 16, false, false, 0, 0)
	_s = _m.ropa[_h]
	if (!m3_esta(_s, 256)) return undefined
	return [_s, _i mod 16]
}
function m3_prenda_lista(_q, _v)
{
	if (_v <= 0) return true
	var _p = m3_prenda(_q, _v), _l = _p[2], _ok = true
	for (var i = 0; i < array_length(_l); i++) if (is_undefined(m3_tela(_l[i][1], _p[1]))) _ok = false
	return _ok
}
// _piel: el color que se ve donde la tela no tapa
function m3_pon_tela(_k, _t, _mu, _mv, _piel, _esc = 1, _del = 0)
{
	m3_pon(_k, _piel, 4, 4, _esc, 0, 0, sprite_get_texture(_t[0], _t[1]), sprite_get_uvs(_t[0], _t[1]), _del, 1, 0, [_mu, _mv, 0])
}
function m3_vestir(_q, _v, _piel)
{
	// la camiseta, una pizca por delante: si no, la cintura del pantalón asoma en puntitos al moverse
	var _p = m3_prenda(_q, _v), _l = _p[2], _del = (_q == MII_CAMISA) ? 0.2 : 0
	for (var i = 0; i < array_length(_l); i++) m3_pon_tela(_l[i][0], m3_tela(_l[i][1], _p[1]), _l[i][2], _l[i][3], _piel, 1, _del)
}
#macro M3_CELDA_MESA 84             // la siguiente (85) es la misma sin el texto «Mii»
// La peana, con el sombreador ya puesto. _esc = su tamaño; deja puesta la postura de solo la cabeza
function m3_mesa_pon(_esc, _celda = M3_CELDA_MESA)
{
	var _t = m3_tela(_celda, "")
	if (is_undefined(_t)) return false
	shader_set_uniform_f_array(global.m3.u.h, global.m3_quieto)
	shader_set_uniform_f(global.m3.u.e, 1, 1, 1)
	m3_pon_tela("mesa", _t, 0, 0, c_white, _esc)
	m3_pon_tela("mesa_gira", _t, 0, 0, c_white, _esc)
	m3_pon("mesa_bajo", make_colour_rgb(184, 153, 120), 0, 3, _esc)   // la parte de abajo, lisa
	m3_pon("mesa_som", c_black, 0, 3, _esc, 0, 0, -1, undefined, 0, 0.2)
	return true
}
// La peana sola, para los personajes que no son un Mii: (_x, _y) = entre los pies, _alto lo que mediría el Mii
function m3_mesa_sola(_x, _y, _alto)
{
	m3_ini()
	if (!m3_listo()) exit
	var _a = global.m3, _d = global.hd ? 2 : 1, _t = ceil(_alto * 0.7) * _d
	if (_a.mesa != -1) { if (surface_exists(_a.mesa)) { if (surface_get_width(_a.mesa) != _t) { surface_free(_a.mesa); _a.mesa = -1 } } }
	if (_a.mesa == -1 || !surface_exists(_a.mesa))
	{
		if (is_undefined(m3_tela(M3_CELDA_MESA, ""))) exit
		_a.mesa = surface_create(_t, _t)
		surface_set_target(_a.mesa)
		draw_clear_alpha(c_black, 0)
		m3_abre(_t / 2, _t / 2, _alto * _d / 13.4, 0, 0, 14)
		m3_mesa_pon(0.685, M3_CELDA_MESA + 1)
		m3_cierra()
		surface_reset_target()
	}
	draw_surface_ext(_a.mesa, _x - _t / _d / 2, _y - _t / _d / 2, 1 / _d, 1 / _d, 0, c_white, 1)
}
function m3_abre(_x, _y, _e, _alt, _yaw, _pit)
{
	var _u = global.m3.u
	gpu_set_ztestenable(true)
	gpu_set_zwriteenable(true)
	gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha)
	shader_set(sh_mii)
	shader_set_uniform_f(_u.g, dcos(_yaw), dsin(_yaw), dcos(_pit), dsin(_pit))
	shader_set_uniform_f(_u.v, _x, _y, _e, _alt)
}
function m3_cierra()
{
	shader_reset()
	gpu_set_blendmode(bm_normal)
	gpu_set_ztestenable(false)
	gpu_set_zwriteenable(false)
}
// Cambia de animación. _n = "" → una al azar de las suyas
function m3_haz(_n)
{
	if (_n == "") _n = choose("animHandWaveL", "animHandWaveL", "animWaitHandUpDown", "animActionCoolPose", "animHandUpBodybuilder", "animHandUpFaceUp", "animActionPunchRush", "animHandUpSignaturePoseR")
	if (_n == global.m3_nom) exit
	array_copy(global.m3_ant, 0, global.m3_pose, 0, 240)
	global.m3_nom = _n
	global.m3_t0 = current_time
	global.m3_mez = current_time
	global.m3_fin = 0
	if (_n != "animWaitNintendo")
	{
		var _l = buffer_get_size(m3_anim(_n)) / 960 - 1
		global.m3_fin = current_time + ceil(96 / _l) * _l * 1000 / 60
	}
}
// La postura de este momento (una para todos los que salgan)
function m3_postura()
{
	if (global.m3_cuadro == current_time) exit
	global.m3_cuadro = current_time
	if (global.m3_fin > 0 && current_time >= global.m3_fin)
	{
		m3_haz("animWaitNintendo")
		global.m3_otra = current_time + 5000 + irandom(5000)
	}
	else if (global.m3_fin == 0)
	{
		if (global.m3_otra == 0) global.m3_otra = current_time + 3000
		if (current_time >= global.m3_otra) m3_haz("")
	}
	var _b = m3_anim(global.m3_nom), _l = buffer_get_size(_b) / 960 - 1
	var _t = ((current_time - global.m3_t0) * 0.06) mod _l, _f = floor(_t), _p = global.m3_pose, _w = _t - _f, _o = _f * 960
	var _k = min(1, (current_time - global.m3_mez) / 200)
	_k = _k * _k * (3 - 2 * _k)
	for (var i = 0; i < 240; i++)
	{
		var _a = buffer_peek(_b, _o + i * 4, buffer_f32)
		_a += (buffer_peek(_b, _o + 960 + i * 4, buffer_f32) - _a) * _w
		_p[@ i] = (_k < 1) ? lerp(global.m3_ant[i], _a, _k) : _a
	}
}

// ---- La cara: una superficie de 256 (4 puntos por cada uno de los 64 del original) ----
function m3_col(_u, _c, _k) { shader_set_uniform_f(_u, colour_get_red(_c) / 255 * _k, colour_get_green(_c) / 255 * _k, colour_get_blue(_c) / 255 * _k) }
// Un rasgo de _w x _h (en unidades del original): _l = -1 izquierdo (pegado por dentro a _x), 1 derecho (el espejo), 0 centrado. _g = grados
function m3_rasgo(_s, _i, _l, _x, _y, _w, _h, _g)
{
	var _ex = _w * 4 / 64, _ey = _h * 4 / 64, _r = degtorad(_g), _ox = (_l == 0) ? -_w * 2 : -_w * 4, _oy = -_h * 2
	// la esquina de arriba a la izquierda, girada alrededor del punto de apoyo (para el espejo, todo al revés)
	var _dx = _ox * cos(_r) - _oy * sin(_r), _dy = _ox * sin(_r) + _oy * cos(_r)
	if (_l == 1) draw_sprite_ext(_s, _i, _x * 4 - _dx, _y * 4 + _dy, -_ex, _ey, _g, c_white, 1)
	else draw_sprite_ext(_s, _i, _x * 4 + _dx, _y * 4 + _dy, _ex, _ey, -_g, c_white, 1)
}
function m3_cara(_sf, _m, _cerrados)
{
	if (_sf == -1 || !surface_exists(_sf)) _sf = surface_create(256, 256)
	var _a = global.m3, _tf = gpu_get_texfilter(), _s, _b, _c
	surface_set_target(_sf)
	draw_clear_alpha(c_black, 0)
	gpu_set_texfilter(true)
	gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
	shader_set(sh_mii_rasgo)
	shader_set_uniform_f(_a.un, 1)
	if (_m[MII_MAQUI] > 0) draw_sprite_ext(_a.capas, 10 + _m[MII_MAQUI], 0, 0, 2, 2, 0, c_white, 1)
	if (_m[MII_ARRUGA] > 0) draw_sprite_ext(_a.capas, _m[MII_ARRUGA] - 1, 0, 0, 2, 2, 0, c_white, 1)
	if (_m[MII_BARBA] > 3) draw_sprite_ext(_a.capas, 18 + _m[MII_BARBA], 0, 0, 2, 2, 0, mii_color(MII_BARBA_C, _m[MII_BARBA_C]), 1)
	shader_set_uniform_f(_a.un, 0)
	if (_m[MII_BIGOTE] > 0)
	{
		m3_col(_a.ur, mii_color(MII_BARBA_C, _m[MII_BARBA_C]), 1)
		_s = _m[MII_BIGOTE_TAM] * 0.4 + 1
		m3_rasgo(_a.cejas, 23 + _m[MII_BIGOTE], 0, 32, 33.2 + 1.076 * _m[MII_BIGOTE_Y], 7.8 * _s, 8.3 * _s, 0)
	}
	_c = mii_color(MII_BOCA_C, _m[MII_BOCA_C])
	m3_col(_a.ur, _c, 1); m3_col(_a.ug, _c, 0.55); m3_col(_a.ub, c_white, 1)
	_s = _m[MII_BOCA_TAM] * 0.4 + 1; _b = _m[MII_BOCA_ASP] * 0.12 + 0.64
	m3_rasgo(_a.bocas, _m[MII_BOCA], 0, 32, 30.1 + 1.0761 * _m[MII_BOCA_Y], 5.4 * _s, 3.85 * _s * _b, 0)
	m3_col(_a.ur, c_black, 1); m3_col(_a.ug, c_white, 1); m3_col(_a.ub, mii_color(MII_OJO_C, _m[MII_OJO_C]), 1)
	_s = _m[MII_OJO_TAM] * 0.4 + 1; _b = _m[MII_OJO_ASP] * 0.12 + 0.64
	var _oj = _cerrados ? 26 : _m[MII_OJO], _g = _cerrados ? 0 : (_m[MII_OJO_GIRO] - global.m3_ojo_g[_m[MII_OJO]]) * 11.25
	for (var l = -1; l < 2; l += 2) m3_rasgo(_a.ojos, _oj, l, 32 + l * 0.8896 * _m[MII_OJO_X], 20.25 + 1.0761 * _m[MII_OJO_Y], 4.66 * _s, 3.98 * _s * _b, _g)
	m3_col(_a.ur, mii_color(MII_CEJA_C, _m[MII_CEJA_C]), 1)
	_s = _m[MII_CEJA_TAM] * 0.4 + 1; _b = _m[MII_CEJA_ASP] * 0.12 + 0.64
	_g = (_m[MII_CEJA_GIRO] - global.m3_ceja_g[_m[MII_CEJA]]) * 11.25
	for (var l = -1; l < 2; l += 2) m3_rasgo(_a.cejas, _m[MII_CEJA], l, 32 + l * 0.8896 * _m[MII_CEJA_X], 18.5 + 1.0761 * _m[MII_CEJA_Y], 4.3 * _s, 4.05 * _s * _b, _g)
	if (_m[MII_LUNAR] > 0)
	{
		m3_col(_a.ur, make_colour_rgb(26, 26, 26), 1)
		_s = 0.79 * (_m[MII_LUNAR_TAM] * 0.4 + 1)
		m3_rasgo(_a.cejas, 29, 0, 18.06 + 1.74 * _m[MII_LUNAR_X], 20.1 + 1.005 * _m[MII_LUNAR_Y], _s, _s, 0)
	}
	shader_reset()
	gpu_set_blendmode(bm_normal)
	gpu_set_texfilter(_tf)
	surface_reset_target()
	return _sf
}
// La cara de un Mii (con los ojos abiertos o cerrados), guardada para no hacerla en cada fotograma
function m3_cara_de(_m, _cod, _cerrados)
{
	var _k = _cod + (_cerrados ? "x" : ""), _c = global.m3.caras
	var _s = ds_map_exists(_c, _k) ? ds_map_find_value(_c, _k) : -1
	if (_s != -1 && surface_exists(_s)) return _s
	if (_s == -1)
	{
		array_push(global.m3.ord, _k)
		if (array_length(global.m3.ord) > 16)
		{
			var _v = global.m3.ord[0], _sv = ds_map_find_value(_c, _v)
			array_delete(global.m3.ord, 0, 1)
			ds_map_delete(_c, _v)
			if (surface_exists(_sv)) surface_free(_sv)
		}
	}
	_s = m3_cara(-1, _m, _cerrados)
	ds_map_replace(_c, _k, _s)
	return _s
}

// ---- Dibujar el modelo ----
// Una pieza. _c color, _modo 0 color / 1 cara / 2 dibujo / 3 línea, _luz 0 piel / 1 pelo / 2 ropa / 3 sin luz, _d hacia delante
function m3_pon(_k, _c, _modo, _luz, _esc = 1, _y = 0, _z = 0, _tex = -1, _uv = undefined, _d = 0, _al = 1, _enc = 0, _cor = undefined)
{
	if (!m3_hay(_k)) exit
	var _u = global.m3.u
	shader_set_uniform_f(_u.c, colour_get_red(_c) / 255, colour_get_green(_c) / 255, colour_get_blue(_c) / 255, _al)
	if (is_undefined(_cor)) shader_set_uniform_f(_u.m, _modo, 0, 0, 0)
	else shader_set_uniform_f(_u.m, _modo, _cor[0], _cor[1], _cor[2])
	shader_set_uniform_f(_u.t, 0, _y * 10, _z * 10, _enc)
	shader_set_uniform_f(_u.p, _esc, _d, _luz, 0)
	if (is_undefined(_uv)) shader_set_uniform_f(_u.uv, 0, 0, 1, 1)
	else shader_set_uniform_f(_u.uv, _uv[0], _uv[1], _uv[2] - _uv[0], _uv[3] - _uv[1])
	vertex_submit(m3_pieza(_k), pr_trianglelist, _tex)
}
// El Mii entero (_cuerpo 1), sin la cabeza (2) o solo la cabeza (0) en la superficie abierta: (_x, _y) = dónde cae la altura _alt; _e = píxeles por unidad
// (la cabeza mide 6,7; de pie, uno normal, 13)
function m3_modelo(_m, _cara, _x, _y, _e, _alt, _yaw, _pit, _cuerpo, _mesa = 0)
{
	var _a = global.m3, _u = _a.u, _h = _m[MII_ALTO], _sy = 1, _sx = 1
	var _piel = mii_color(MII_PIEL, _m[MII_PIEL]), _pelo = mii_color(MII_PELO_C, _m[MII_PELO_C]), _ropa = mii_color(MII_COLOR, _m[MII_COLOR])
	var _g = _m[MII_GORRO] - 1, _gor = (_g >= 0) ? global.m3_gor[_g] : undefined, _cen = global.m3_cen[_m[MII_CARA]]
	if (_g >= 0) { if (!m3_esta((_g < 16) ? _a.gor0 : _a.gor1, 256)) { _g = -1; _gor = undefined } }
	if (_cuerpo > 0)
	{
		_sy = (_h * 0.77 / 128 + 0.5) * 0.685
		_sx = (_m[MII_PESO] * (_h * 0.47 / 128 + 0.4) / 128 + _h * 0.23 / 128 + 0.4) * 0.685
	}
	m3_abre(_x, _y, _e, _alt, _yaw, _pit)
	var _calvo = (_m[MII_PELO] == 30 && _g < 0), _filtro = gpu_get_texfilter()
	gpu_set_texfilter(true)
	if (_mesa > 0) m3_mesa_pon(_mesa)
	shader_set_uniform_f_array(_u.h, (_cuerpo == 0) ? global.m3_quieto : ((_cuerpo == 2) ? global.m3_firme : global.m3_pose))
	shader_set_uniform_f(_u.e, _sx, _sy, _sx)
	if (_cuerpo > 0)
	{
		// mientras llega el dibujo de una prenda, la ropa de siempre
		var _tj = _m[MII_TRAJE], _ca = _m[MII_CAMISA], _pa = _m[MII_PANTALON]
		if (_tj > 0) { if (!m3_prenda_lista(MII_TRAJE, _tj)) _tj = 0; else { _ca = 0; _pa = 0 } }
		if (_ca > 0) { if (!m3_prenda_lista(MII_CAMISA, _ca)) _ca = 0 }
		if (_pa > 0) { if (!m3_prenda_lista(MII_PANTALON, _pa)) _pa = 0 }
		if (_tj > 0) m3_vestir(MII_TRAJE, _tj, _piel)
		else
		{
			if (_ca > 0) m3_vestir(MII_CAMISA, _ca, _piel)
			else m3_pon((_m[MII_GENERO] == 1 && _pa == 0) ? "c_chica_ropa" : "c_chico_ropa", _ropa, 0, 2)
			if (_pa > 0)
			{
				if (_ca == 0) m3_pon("c_talle", _ropa, 0, 2, 1, 0, 0, -1, undefined, -0.2)   // la camiseta lisa acaba más arriba
				m3_vestir(MII_PANTALON, _pa, _piel)
			}
			else m3_pon("c_chico_piernas", mii_color(MII_PANTALON_C, _m[MII_PANTALON_C]), 0, 2)
		}
		if (_cuerpo == 2)
		{
			gpu_set_texfilter(_filtro)
			m3_cierra()
			exit
		}
	}
	m3_pon("cab" + string(_m[MII_CARA]), _piel, 1, 0, 1, 0, 0, surface_get_texture(_cara), undefined, 0, 1, _calvo ? 0 : 0.28)
	var _n = _m[MII_NARIZ], _s = (_m[MII_NARIZ_TAM] * 0.175 + 0.4) * 0.87, _ny = 0.334 - 0.0141 * _m[MII_NARIZ_Y]
	m3_pon("nar" + string(_n), _piel, 0, 0, _s, _ny, _cen[0] + 0.04)
	m3_pon("nal" + string(_n), c_black, 3, 3, _s, _ny, _cen[0], sprite_get_texture(_a.nariz, _n), sprite_get_uvs(_a.nariz, _n), 1.1)
	if (_g >= 0)
	{
		var _sg = (_g < 16) ? _a.gor0 : _a.gor1
		m3_pon("g" + string(_g), c_white, 2, 2, 1, 0, 0, sprite_get_texture(_sg, _g mod 16), sprite_get_uvs(_sg, _g mod 16))
	}
	var _hp = _m[MII_PELO], _ver = true
	if (_g >= 0) _ver = (_gor[0] < 3)
	if (_ver)
	{
		var _f = (_m[MII_PELO_GIRO] == 1) ? "f" : "", _hs = string(_hp)
		if (_hp == 34 || _hp == 57) { if (_g < 0) m3_pon("gw" + _hs, _ropa, 0, 2) }
		else
		{
			m3_pon(m3_hay("pel" + _hs + _f) ? "pel" + _hs + _f : "pel" + _hs, _pelo, 0, 1, 1, 0, 0, -1, undefined, 0, 1, 0, _gor)
			m3_pon(m3_hay("laz" + _hs + _f) ? "laz" + _hs + _f : "laz" + _hs, _ropa, 0, 2, 1, 0, 0, -1, undefined, 0, 1, 0, _gor)
		}
	}
	var _bb = _m[MII_BARBA]
	if (_bb > 0 && _bb < 4) m3_pon("bar" + string(_bb), mii_color(MII_BARBA_C, _m[MII_BARBA_C]), 0, 1, 1, _cen[1] - global.m3_cen[0][1], _cen[2] - global.m3_cen[0][2])
	var _ga = _m[MII_GAFAS]
	if (_ga > 0)
	{
		var _gc = mii_color(MII_GAFAS_C, _m[MII_GAFAS_C]), _ge = (_m[MII_GAFAS_TAM] * 0.15 + 0.4) * 1.02, _gy = 0.413 - 0.0141 * _m[MII_GAFAS_Y]
		m3_pon("gaf" + string(_ga), _gc, 0, 2, _ge, _gy, _cen[3] + 0.055)
		if (_ga > 5) m3_pon("cri" + string(_ga), _gc, 0, 2, _ge, _gy, _cen[3] + 0.055, -1, undefined, 0, (_ga == 7) ? 0.9 : 0.5)
	}
	gpu_set_texfilter(_filtro)
	m3_cierra()
}

// Disco tumbado que gira con el Mii (la peana y la sombra): _yc es el centro de giro, _baja lo que hay de ahí a los pies y _gr
// el grosor. Visto por debajo tapa al Mii: por eso se llama antes de dibujarlo (_delante false) y después (true)
function m3_disco(_x, _yc, _baja, _r, _gr, _pit, _arriba, _canto, _debajo, _delante)
{
	var _s = dsin(_pit) + 0.2 * dcos(_pit), _c = dcos(_pit)   // siempre se ve un poco desde arriba
	if (_delante != (_s < 0)) exit
	var _p = global.hd ? 0.5 : 1, _h = max(_p, _r * min(1, abs(_s))), _t = _yc + _baja * _c, _b = _t + _gr * _c
	for (var _k = (_gr > 0) ? 0 : 1; _k < 2; _k++)
	{
		var _y1 = min(_t, _b), _y2 = max(_t, _b)   // primero todo el bulto con el color del canto y luego la cara que se ve
		if (_k == 1) { _y1 = (_s < 0) ? _b : _t; _y2 = _y1 }
		draw_set_colour((_k == 0) ? _canto : ((_s < 0) ? _debajo : _arriba))
		for (var _y = floor((_y1 - _h) / _p) * _p; _y < _y2 + _h; _y += _p)
		{
			var _m = _y + _p / 2, _d = ((_m < _y1) ? _y1 - _m : ((_m > _y2) ? _m - _y2 : 0)) / _h
			if (_d >= 1) continue
			var _w = round(_r * sqrt(1 - _d * _d) / _p) * _p
			px_caja(_x - _w, _y, _w * 2, _p)
		}
	}
}

// ---- Girarlo con el ratón o el dedo ----
// Cada paso: si se pulsa encima, sigue al dedo; al soltarlo, sigue un poco. Un toque sin arrastrar: hace algo
function m3_girar_paso(_puede)
{
	m3_ini()
	var _g = global.m3_giro, _z = global.m3_zonas
	global.m3_zonas = []
	if (array_length(_z) == 0)
	{
		_g.vista += 1
		if (_g.vista > 3) { _g.yaw = 0; _g.pit = 0; _g.vy = 0; _g.vp = 0; _g.cogido = false; _g.zoom = 1; _g.zq = 1; _g.dos = -1 }
		exit
	}
	_g.vista = 0
	var _x = mouse_x, _y = mouse_y
	// Acercarlo: con la rueda del ratón encima o separando dos dedos
	var _zi = -1
	for (var i = 0; i < array_length(_z); i++) if (_z[i][4]) _zi = i
	if (_zi >= 0)
	{
		var _zr = _z[_zi]
		if (_puede && _x >= _zr[0] && _x < _zr[2] && _y >= _zr[1] && _y < _zr[3])
			_g.zq = clamp(_g.zq * power(1.18, mouse_wheel_up() - mouse_wheel_down()), 1, 3.2)
		if (device_mouse_check_button(0, mb_left) && device_mouse_check_button(1, mb_left))
		{
			var _ax = device_mouse_x(0), _ay = device_mouse_y(0), _d2 = point_distance(_ax, _ay, device_mouse_x(1), device_mouse_y(1))
			if (_g.dos > 0) _g.zq = clamp(_g.zq * max(_d2, 4) / _g.dos, 1, 3.2)
			else if (!_puede || !(_g.cogido || (_ax >= _zr[0] && _ax < _zr[2] && _ay >= _zr[1] && _ay < _zr[3]))) _d2 = -1
			_g.dos = (_d2 < 0) ? -1 : max(_d2, 4)
			if (_g.dos > 0) { _g.cogido = false; _g.vy = 0; _g.vp = 0 }
		}
		else _g.dos = -1
		_g.zoom = lerp(_g.zoom, _g.zq, 0.3)
		if (abs(_g.zoom - _g.zq) < 0.004) _g.zoom = _g.zq
	}
	if (_puede && !_g.cogido && mouse_check_button_pressed(mb_left))
	{
		for (var i = 0; i < array_length(_z); i++)
		{
			var _r = _z[i]
			if (_x >= _r[0] && _x < _r[2] && _y >= _r[1] && _y < _r[3]) { _g.cogido = true; _g.mx = _x; _g.my = _y; _g.mov = 0; _g.vy = 0; _g.vp = 0; break }
		}
	}
	if (_g.cogido)
	{
		if (mouse_check_button(mb_left))
		{
			var _dx = _x - _g.mx, _dy = _y - _g.my
			_g.mov += abs(_dx) + abs(_dy)
			_g.mx = _x; _g.my = _y
			// boca abajo, los lados van al revés
			var _s = (dcos(_g.pit) < 0) ? -1 : 1
			_g.yaw += _dx * 1.5 * _s
			_g.pit += _dy * 1.5
			_g.vy = lerp(_g.vy, _dx * 1.5 * _s, 0.4)
			_g.vp = lerp(_g.vp, _dy * 1.5, 0.4)
		}
		else
		{
			_g.cogido = false
			if (_g.mov < 3 && global.m3.ok) m3_haz("")
		}
		exit
	}
	_g.yaw += _g.vy
	_g.pit += _g.vp
	_g.vy *= 0.93
	_g.vp *= 0.93
	if (abs(_g.vy) < 0.02) _g.vy = 0
	if (abs(_g.vp) < 0.02) _g.vp = 0
}

// ---- Las opciones del editor (12 por página), todas de una vez: solo se rehacen al cambiar algo ----
function m3_opcion(_mb, _q, _v, _w, _h, _d)
{
	var _m = [], _a = global.m3, _e = 2.7, _alt = 3.7, _yaw = 0, _cu = 0
	array_copy(_m, 0, _mb, 0, MII_T)
	_m[_q] = _v
	var _rasgo = !(_q == MII_PELO || _q == MII_GORRO || _q == MII_GENERO || _q >= MII_CAMISA)
	if (_q >= MII_CAMISA) { _m[MII_ALTO] = 64; _m[MII_PESO] = 64; _yaw = 15; _cu = 2; if (_q != MII_TRAJE) _m[MII_TRAJE] = 0 }
	if (_rasgo) { _m[MII_PELO] = 30; _m[MII_GORRO] = 0; if (_q != MII_GAFAS) _m[MII_GAFAS] = 0 }
	switch (_q)
	{
		case MII_CARA: _e = 3.6; _alt = 3.35; break
		case MII_ARRUGA: _e = 4.6; _alt = 2.6; break
		case MII_MAQUI: _e = 4.6; _alt = 2.6; break
		case MII_PELO: _yaw = 25; _alt = 3.5; _m[MII_GORRO] = 0; break
		case MII_GORRO: _yaw = 25; _alt = 4.2; break
		case MII_CEJA: _e = 6; _alt = (51.456 - 18.5 - 1.0761 * _m[MII_CEJA_Y]) / 6.4; break
		case MII_OJO: _e = 6; _alt = (51.456 - 20.25 - 1.0761 * _m[MII_OJO_Y]) / 6.4; break
		case MII_NARIZ: _e = 7; _alt = 3.34 - 0.141 * _m[MII_NARIZ_Y]; _yaw = 20; break
		case MII_BOCA: _e = 6; _alt = (51.456 - 30.1 - 1.0761 * _m[MII_BOCA_Y]) / 6.4; break
		case MII_GAFAS: _e = 4.6; _alt = 4.13 - 0.141 * _m[MII_GAFAS_Y]; break
		case MII_BIGOTE: _e = 6; _alt = (51.456 - 33.2 - 1.076 * _m[MII_BIGOTE_Y]) / 6.4; break
		case MII_BARBA: _e = 4; _alt = 1.9; break
		case MII_LUNAR: _e = 4; _alt = 3; break
		case MII_GENERO: _e = 1.7; _alt = 6.9; _cu = 1; break
		case MII_CAMISA: _e = 4.2; _alt = 4.7; _m[MII_PANTALON] = 0; break
		case MII_PANTALON: _e = 4.6; _alt = 2.3; break
		case MII_TRAJE: _e = 3.7; _alt = 3.35; break
	}
	_a.tmp = m3_cara(_a.tmp, _m, false)
	if (_a.celda != -1) { if (surface_exists(_a.celda)) { if (surface_get_width(_a.celda) != _w * _d) { surface_free(_a.celda); _a.celda = -1 } } }
	if (_a.celda == -1 || !surface_exists(_a.celda)) _a.celda = surface_create(_w * _d, _h * _d)
	surface_set_target(_a.celda)
	draw_clear_alpha(c_black, 0)
	m3_modelo(_m, _a.tmp, _w * _d / 2, _h * _d / 2, _e * _d, _alt, _yaw, 0, _cu)
	surface_reset_target()
	return _a.celda
}
// Dibuja la opción i en su hueco de la superficie de todas
function m3_opcion_pega(_m, _q, _v0, _i, _w, _h, _d)
{
	var _c = m3_opcion(_m, _q, _v0 + _i, _w, _h, _d)
	surface_set_target(global.m3.op)
	gpu_set_blendenable(false)
	draw_surface(_c, (_i mod 4) * _w * _d, (_i div 4) * _h * _d)
	gpu_set_blendenable(true)
	surface_reset_target()
}
// Fotograma de ahora de la prenda animada que se ve en una opción (-1 si no se mueve)
function m3_opcion_cuadro(_m, _q, _v)
{
	if (_q < MII_CAMISA) return -1
	var _pq = _q, _pv = _v
	if (_q == MII_PANTALON) { _pq = MII_CAMISA; _pv = _m[MII_CAMISA]; if (_v > 0) { _pq = _q; _pv = _v } }
	if (_pv <= 0) return -1
	var _p = m3_prenda(_pq, _pv)
	if (_p[1] == "") return -1
	var _t = m3_tela(-1, _p[1])
	if (is_undefined(_t)) return -1
	return _t[1]
}
// Las camisetas animadas también se mueven en la rejilla: solo se rehace la que cambia de fotograma (4 por paso como mucho)
function m3_opciones_mueve(_m, _q, _v0, _n, _w, _h, _d)
{
	var _a = global.m3, _k = 0
	for (var i = 0; i < _n && _k < 4; i++)
	{
		var _j = (i + _a.opt) mod _n, _f = m3_opcion_cuadro(_m, _q, _v0 + _j)
		if (_f == _a.opf[_j]) continue
		_a.opf[_j] = _f
		_k += 1
		m3_opcion_pega(_m, _q, _v0, _j, _w, _h, _d)
	}
	_a.opt = (_a.opt + 4) mod 12
}
// Superficie de 4 x 3 opciones de _w x _h con las _n que hay desde _v0 (o -1 si aún no está cargado)
function m3_opciones(_m, _q, _v0, _n, _w, _h)
{
	m3_ini()
	if (!m3_listo()) return -1
	var _d = global.hd ? 2 : 1, _a = global.m3
	if (_q == MII_GORRO) { if (!m3_esta(_a.gor0, 256) || !m3_esta(_a.gor1, 256)) return -1 }
	if (_q >= MII_CAMISA)
	{
		var _falta = false
		for (var i = 0; i < _n; i++) if (!m3_prenda_lista(_q, _v0 + i)) _falta = true
		if (_q == MII_PANTALON) { if (!m3_prenda_lista(MII_CAMISA, _m[MII_CAMISA])) _falta = true }
		if (_falta) return -1
	}
	var _k = mii_codigo(_m) + "_" + string(_q) + "_" + string(_v0) + "_" + string(_d)
	if (_k == _a.opk && surface_exists(_a.op))
	{
		if (_q >= MII_CAMISA) m3_opciones_mueve(_m, _q, _v0, _n, _w, _h, _d)
		return _a.op
	}
	if (_a.op != -1) { if (surface_exists(_a.op)) { if (surface_get_width(_a.op) != _w * 4 * _d) surface_free(_a.op) } }
	if (_a.op == -1 || !surface_exists(_a.op)) _a.op = surface_create(_w * 4 * _d, _h * 3 * _d)
	if (_q == MII_GENERO) m3_postura()
	if (is_undefined(global.m3_firme))
	{
		global.m3_firme = array_create(240, 0)
		var _b = m3_anim("animWaitNintendo")
		for (var i = 0; i < 240; i++) global.m3_firme[i] = buffer_peek(_b, i * 4, buffer_f32)
	}
	surface_set_target(_a.op)
	draw_clear_alpha(c_black, 0)
	surface_reset_target()
	for (var i = 0; i < _n; i++)
	{
		_a.opf[i] = m3_opcion_cuadro(_m, _q, _v0 + i)
		m3_opcion_pega(_m, _q, _v0, i, _w, _h, _d)
	}
	_a.opk = _k
	return _a.op
}
