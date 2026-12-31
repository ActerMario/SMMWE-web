// Los sonidos de la lupa que tiene Super Mario Maker 2 y no la 3.6.0. Los sonidos son los oficiales, y los efectos
// copian los del juego: dibujos sacados de él (spr_sfx_*), con sus mismos números de partículas y cambios de color.
// El número (tipo) es el de la carta en la rueda (obj_rueda_sonidos).

function sfx_es_musica(_t) { return _t == 21 || _t == 42 || _t == 43 || _t == 44 || _t == 19 || _t == 23 || _t == 45 || _t == 46 || _t == 47 }
// La canción que se queda puesta en el nivel
function sfx_musica(_t) {
	switch (_t)
	{
		case 19: return snd_sfx_19_mus
		case 45: return snd_sfx_45_mus
		case 46: return snd_sfx_46_mus
		case 47: return snd_sfx_47_mus   // la cucaracha (escondida: cinco toques en el centro de la rueda de Música)
		case 23:   // la del jefe es distinta en cada apariencia
			if (global.apariencia == 0) return snd_sfx_23_mus_0
			if (global.apariencia == 1) return snd_sfx_23_mus_1
			if (global.apariencia == 2 && !newer_es()) return snd_sfx_23_mus_2
			if (global.apariencia == 3 && global.estilo_3dw == 1) return snd_sfx_23_mus_4
			return snd_sfx_23_mus_3
		case 21: return snd_sfx_21_mus
		case 42: return snd_sfx_42_mus
		case 43: return snd_sfx_43_mus
	}
	return snd_sfx_44_mus
}
// Por dónde vuelve a empezar cada canción al terminar (la entrada solo suena la primera vez)
function sfx_bucle(_s) {
	switch (_s)
	{
		case snd_sfx_19_mus: return 9.518
		case snd_hi_quiz: return 18.7075   // (la del Modo Historia: la entrada suena una sola vez)
		case snd_sfx_45_mus: return 4.091
		case snd_sfx_46_mus: return 9.863
		case snd_sfx_47_mus: return 0.45
		case snd_sfx_23_mus_0: return 6.022
		case snd_sfx_23_mus_1: return 4.675
		case snd_sfx_23_mus_2: return 2.174
		case snd_sfx_23_mus_3: return 8.762
		case snd_sfx_23_mus_4: return 5.289
	}
	return 0
}
// Al volver a editar: se calla todo lo que esté sonando de aquí, también las canciones
function sfx_callar() {
	pegado_init()   // los sonidos pegados de esta partida
	var _l = [snd_sfx_24_0, snd_sfx_24_1, snd_sfx_24_2, snd_sfx_24_3, snd_sfx_24_4, snd_sfx_24_5, snd_sfx_24_6, snd_sfx_24_7, snd_sfx_25, snd_sfx_26, snd_sfx_27,
		snd_sfx_28, snd_sfx_29, snd_sfx_30, snd_sfx_31_0, snd_sfx_31_1, snd_sfx_31_2, snd_sfx_31_3, snd_sfx_31_4, snd_sfx_31_5, snd_sfx_31_6, snd_sfx_31_7, snd_sfx_32,
		snd_sfx_33, snd_sfx_34, snd_sfx_35, snd_sfx_36, snd_sfx_37, snd_sfx_38, snd_sfx_39_0, snd_sfx_39_1, snd_sfx_40_0, snd_sfx_40_1, snd_sfx_40_2, snd_sfx_41_0,
		snd_sfx_41_1, snd_sfx_41_2, snd_sfx_42, snd_sfx_43, snd_sfx_44, snd_sfx_19_mus, snd_sfx_21_mus, snd_sfx_23_mus_0, snd_sfx_23_mus_1, snd_sfx_23_mus_2,
		snd_sfx_23_mus_3, snd_sfx_23_mus_4, snd_sfx_42_mus, snd_sfx_43_mus, snd_sfx_44_mus, snd_sfx_45_mus, snd_sfx_46_mus, snd_sfx_47, snd_sfx_47_mus]
	for (var i = 0; i < array_length(_l); i++) snd3dw_stop(_l[i])
	with (obj_sfx) instance_destroy()
	global.sfx_tele = 0
	global.sfx_vol = 1
}
function sfx_sonido(_t) {
	switch (_t)
	{
		case 24: return choose(snd_sfx_24_0, snd_sfx_24_1, snd_sfx_24_2, snd_sfx_24_3, snd_sfx_24_4, snd_sfx_24_5, snd_sfx_24_6, snd_sfx_24_7)
		case 25: return snd_sfx_25
		case 26: return snd_sfx_26
		case 27: return snd_sfx_27
		case 28: return snd_sfx_28
		case 29: return snd_sfx_29
		case 30: return snd_sfx_30
		case 31: return choose(snd_sfx_31_0, snd_sfx_31_1, snd_sfx_31_2, snd_sfx_31_3, snd_sfx_31_4, snd_sfx_31_5, snd_sfx_31_6, snd_sfx_31_7)
		case 32: return snd_sfx_32
		case 33: return snd_sfx_33
		case 34: return snd_sfx_34
		case 35: return snd_sfx_35
		case 36: return snd_sfx_36
		case 37: return snd_sfx_37
		case 38: return snd_sfx_38
		case 39: return snd_sfx_39_1
		case 40: return snd_sfx_40_0
		case 41: return snd_sfx_41_0
		case 42: return snd_sfx_42
		case 47: return snd_sfx_47
		case 43: return snd_sfx_43
		case 44: return snd_sfx_44
	}
	return -1
}
// Cuánto dejan oír la canción del nivel mientras suenan, y cuánto tarda en bajar y en volver (1 = nada que bajar).
// Son los grupos de sonido de SMM2: OtoasobiDucking y OneshotB la apagan, y OtoasobiDucking1 la deja al 30 %
function sfx_volumen() {
	var _meta = 1, _baja = 0.1
	if (snd3dw_playing(snd_sfx_29) || snd3dw_playing(snd_sfx_27) || snd3dw_playing(snd_sfx_39_0) || snd3dw_playing(snd_sfx_39_1))
		_meta = 0
	else if (snd3dw_playing(snd_sfx_37) || snd3dw_playing(snd_sfx_38) || snd3dw_playing(snd_sfx_32) || global.sfx_tele > 0)
	{
		_meta = 0
		_baja = 0
	}
	else if (snd3dw_playing(snd_sfx_28) || snd3dw_playing(snd_sfx_36))
	{
		_meta = 0.3
		_baja = 0.01
	}
	if (global.sfx_tele > 0) global.sfx_tele -= 1
	if (_meta < 1) global.sfx_vuelve = (_meta == 0) ? 1.5 : 0.1
	if (global.sfx_vol > _meta)
		global.sfx_vol = (_baja * 60 <= 1) ? _meta : max(_meta, global.sfx_vol - 1 / (_baja * 60))
	else if (global.sfx_vol < _meta)
		global.sfx_vol = min(_meta, global.sfx_vol + 1 / (global.sfx_vuelve * 60))
	return global.sfx_vol
}
// En obj_sfx, recién creado y con su tipo puesto
function sfx_empezar() {
	alarm[0] = -1
	sfx_x = x
	sfx_y = y
	var _s = sfx_sonido(tipo)
	if (_s != -1)
	{
		snd3dw_stop(_s)
		snd3dw_play(_s, 0, false)
	}
	dura = 60
	switch (tipo)
	{
		case 24: dura = 152; break
		case 25: dura = 108; break
		case 26: dura = 180; break
		case 27: dura = 72; break
		case 28: dura = 130; break
		case 29: dura = 84; break
		case 30: dura = 36; break
		case 19: dura = 60; break
		case 45: dura = 60; break
		case 46: dura = 60; break
		case 47: dura = 60; break
		case 23: dura = 75; break
		case 31: dura = 130; global.sfx_tele = 120; break   // dos segundos sin música
		case 32: dura = 330; break
		case 33: dura = 28; break
		case 34: dura = 190; break
		case 35: dura = 230; break
		case 36: dura = 300; break
		case 37: dura = 630; break
		case 38: dura = 460; break
		case 39: dura = 186; break
		case 40: dura = 370; break
		case 41: dura = 370; break
		case 42: dura = 75; break
		case 43: dura = 999999; break
		case 21: dura = 999999; break
		case 44: dura = 2; break
	}
	// Los que ocupan toda la pantalla van por delante de Mario (y por detrás del marcador)
	lejos = (tipo != 34 && tipo != 23)
	if (tipo == 23) depth = -10
	if (lejos) depth = -10
	if (sfx_es_musica(tipo)) global.smm2_pide = tipo
}
function sfx_paso() {
	t += 1
	if (lejos)
	{
		x = vista_x() + vista_w() / 2   // siempre con la cámara: así no se desactiva al alejarse
		y = vista_y() + vista_h() / 2
	}
	if (tipo == 40) sfx_tono((t > dura - 5) ? 1 : (0.75 + 0.3 * dsin(t * 9)))
	if (tipo == 41) sfx_tono((t > dura - 5) ? 1 : (1 + 0.18 * dsin(t * 4)))
	// Los de música duran lo que dure la suya
	if ((tipo == 21 || tipo == 43) && t > 10 && global.smm2_mus != tipo && global.smm2_pide != tipo) dura = min(dura, t + 20)
	if (t >= dura)
	{
		// Remix y Mareo terminan con otro sonido
		if (tipo == 40) snd3dw_play(choose(snd_sfx_40_1, snd_sfx_40_2), 0, false)
		if (tipo == 41) snd3dw_play(choose(snd_sfx_41_1, snd_sfx_41_2), 0, false)
		instance_destroy()
	}
}
// Cambia el tono de la canción del nivel
function sfx_tono(_p) {
	if (!instance_exists(obj_levelmanager) || !variable_global_exists("bucle_voz")) exit
	var _v = global.bucle_voz[$ string(obj_levelmanager.levelmusic)]
	if (!is_undefined(_v) && audio_is_playing(_v)) audio_sound_pitch(_v, _p)
}
// Las partículas usan los números del propio juego (Snd_Otoasobi*, Particle.ptcl): cuántas, vida, velocidad, freno, gravedad
// Cuánto avanza en _n pasos algo que sale a velocidad 1 y en cada paso conserva _f de su velocidad
function sfx_avance(_n, _f) { return (1 - power(_f, _n)) / (1 - _f) }
// Valor en el momento _q (0..1) de una lista de claves [momento, valor, momento, valor...]
function sfx_claves(_q, _c) {
	var _n = array_length(_c)
	if (_q <= _c[0]) return _c[1]
	for (var i = 2; i < _n; i += 2)
		if (_q < _c[i]) return lerp(_c[i - 1], _c[i + 1], (_q - _c[i - 2]) / (_c[i] - _c[i - 2]))
	return _c[_n - 1]
}
// Número entre 0 y 1 que siempre sale igual para el mismo _i
function sfx_azar(_i) { return frac(abs(dsin((sem + _i * 77.7) * 12.9898) * 437.5453)) }
function sfx_tablas() {
	if (variable_global_exists("sfx_mat")) exit
	// Cambios de color medidos en el juego. Cada uno: [rojo: r, g, b, suma, verde: ..., azul: ...]
	global.sfx_mat = {}
	global.sfx_mat.pub = [[0.549, -0.175, -0.094, 0.006, -0.05, 0.995, -0.006, 0.005, -0.045, -0.204, 0.737, -0.039], [0.634, -0.098, -0.03, 0.002, -0.032, 1.031, 0.033, 0.011, -0.01, -0.023, 0.949, -0.008], [0.803, -0.046, -0.004, -0.001, 0.019, 1.037, 0.02, 0.025, 0.022, 0.042, 1.04, 0.048], [0.883, -0.024, -0.002, -0.002, 0.031, 1.03, 0.009, 0.024, 0.051, 0.056, 1.046, 0.068], [0.848, -0.039, -0.011, -0, -0.009, 0.994, 0.001, 0.002, 0.027, 0.054, 1.056, 0.06], [0.838, -0.049, -0.023, 0.002, -0.021, 0.909, -0.061, -0.014, 0.024, 0.058, 1.068, 0.047], [0.935, -0.024, -0.018, 0.003, -0.042, 0.806, -0.143, -0.03, 0.011, 0.021, 1.024, 0.025], [1.064, 0.023, 0.004, 0.001, -0.09, 0.737, -0.2, -0.02, -0.024, -0.006, 0.994, 0.007], [1.214, 0.074, 0.015, 0.004, -0.079, 0.752, -0.159, -0.027, -0.033, -0.083, 0.884, -0.035], [1.296, 0.088, -0.017, 0.017, -0.077, 0.795, -0.117, -0.047, -0.061, -0.147, 0.82, -0.062], [1.281, 0.103, 0.003, 0.014, -0.012, 0.896, -0.061, -0.033, -0.069, -0.148, 0.833, -0.061], [1.233, 0.09, 0.027, 0.004, 0.022, 0.952, -0.041, -0.008, -0.045, -0.179, 0.803, -0.046], [1.154, 0.051, 0.01, 0.003, 0.021, 0.987, -0.016, -0.002, -0.045, -0.208, 0.777, -0.047], [1.053, 0.01, -0.003, 0.002, 0.016, 1.005, -0.01, 0.006, -0.077, -0.227, 0.774, -0.052], [0.817, -0.074, -0.029, 0.002, -0.028, 0.98, -0.019, 0.002, -0.122, -0.25, 0.71, -0.037], [0.619, -0.152, -0.076, 0.005, -0.034, 0.983, -0.011, 0.002, -0.104, -0.223, 0.722, -0.039]]
	global.sfx_mat.guit = [[0.633, -0.127, -0.049, 0.004, -0.042, 0.968, -0.019, -0, -0.104, -0.247, 0.713, -0.041], [0.478, -0.159, -0.07, 0.006, -0.054, 0.962, -0.019, -0.001, -0.044, -0.226, 0.723, -0.045], [0.49, -0.137, -0.059, 0.006, -0.04, 0.97, -0.015, -0.002, -0.001, -0.099, 0.844, -0.037], [0.577, -0.083, -0.009, -0.002, -0.026, 0.979, -0.007, -0.001, -0.003, -0.029, 0.959, -0.011], [0.669, -0.062, -0.005, -0.002, -0.021, 0.987, -0.003, 0.001, -0.002, 0.019, 1.016, 0.022], [0.711, -0.066, -0.016, -0, -0.03, 0.979, -0.006, 0, 0.013, 0.033, 1.038, 0.034], [0.727, -0.074, -0.031, 0.002, -0.028, 0.945, -0.033, -0.006, 0.012, 0.04, 1.045, 0.036], [0.725, -0.067, -0.027, 0.001, -0.036, 0.911, -0.055, -0.014, 0.008, 0.038, 1.041, 0.037], [0.8, -0.051, -0.025, 0.002, -0.047, 0.87, -0.08, -0.023, 0.015, 0.032, 1.035, 0.035], [0.921, -0.025, -0.024, 0.002, -0.07, 0.821, -0.11, -0.031, 0.014, 0.011, 1.014, 0.025], [1.011, -0, -0.014, 0.003, -0.126, 0.753, -0.171, -0.023, -0.013, -0.007, 0.993, 0.014], [1.086, 0.021, -0.006, 0.004, -0.168, 0.767, -0.15, -0.026, -0.039, -0.045, 0.923, -0.021], [1.145, 0.06, 0.019, 0.004, -0.159, 0.742, -0.176, -0.022, -0.045, -0.16, 0.779, -0.041], [1.199, 0.073, -0.006, 0.011, -0.147, 0.76, -0.128, -0.032, -0.147, -0.213, 0.759, -0.051], [1.162, 0.041, -0.019, 0.012, -0.065, 0.828, -0.094, -0.042, -0.117, -0.215, 0.75, -0.06], [1.096, 0.03, -0.005, 0.008, -0.022, 0.88, -0.075, -0.032, -0.121, -0.219, 0.754, -0.058], [1.07, 0.019, -0.016, 0.006, -0.027, 0.928, -0.045, -0.021, -0.142, -0.199, 0.775, -0.061], [1.029, 0.004, -0.016, 0.003, -0.024, 0.959, -0.021, -0.008, -0.201, -0.177, 0.845, -0.056], [0.965, -0.022, -0.016, 0.002, -0.004, 0.976, -0.024, -0.001, -0.157, -0.213, 0.757, -0.042], [0.82, -0.066, -0.015, 0.001, -0.023, 0.978, -0.014, -0.001, -0.165, -0.192, 0.802, -0.048]]
	global.sfx_mat.drama = [[1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0], [0.626, 0.103, 0.2, 0.025, 0.045, 0.943, -0.066, 0.015, -0.137, 0.08, 1.043, 0.027], [0.54, 0.146, 0.248, 0.047, 0.156, 0.872, -0.139, 0.012, -0.105, 0.098, 1.019, 0.025], [0.695, 0.078, 0.157, 0.053, 0.137, 0.872, -0.139, 0.018, -0.083, 0.077, 1, 0.031], [0.525, 0.106, 0.249, 0.049, 0.1, 0.904, -0.129, 0.023, -0.164, 0.106, 1.032, 0.038], [0.774, 0.033, 0.113, 0.038, 0.118, 0.908, -0.126, 0.025, -0.074, 0.057, 1.007, 0.034], [0.918, 0.024, 0.055, 0.004, 0.057, 0.954, -0.062, 0.009, -0.056, 0.044, 1.017, 0.015], [0.983, 0.001, 0.01, -0, 0.013, 0.986, -0.02, 0.002, -0.013, 0.011, 1.002, 0.001], [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0]]
	global.sfx_mat.cant = [[0.773, 0.103, 0.129, 0.079, -0.093, 0.886, -0.049, -0.029, -0.145, -0.121, 0.788, -0.076]]
	global.sfx_mat.mald = [[0.781, -0.036, 0.003, -0.003, 0.005, 0.781, -0.139, -0.03, 0.007, -0.018, 0.951, -0.01]]
	global.sfx_mat.glo = [[0.669, -0.082, -0.025, -0, -0.039, 0.865, -0.089, -0.017, -0.008, -0.054, 0.905, -0.017]]
	global.sfx_mat.conf = [[1.261, 0.063, -0.03, 0.018, 0.069, 1.027, -0.01, 0.032, -0.05, -0.037, 0.969, -0.04]]
	global.sfx_mat.casi = [[0.623, -0.106, -0.031, 0.001, -0.08, 0.788, -0.105, -0.03, -0.033, -0.126, 0.832, -0.048]]
}
// El color de un momento (_q: 0..n, da la vuelta) de una tabla
function sfx_mezcla(_tabla, _q) {
	var _n = array_length(_tabla), _i = floor(_q) mod _n, _f = _q - floor(_q), _m = array_create(12, 0)
	var _x = _tabla[_i], _y = _tabla[(_i + 1) mod _n]
	for (var i = 0; i < 12; i++) array_set(_m, i, lerp(_x[i], _y[i], _f))
	return _m
}
// La pantalla con sus colores cambiados (_a: cuánto), bajada _baja píxeles y con ondas
function sfx_filtro(_m, _a, _baja, _onda, _fase, _radio) {
	var _s = relleno_foto(), _w = surface_get_width(_s), _h = surface_get_height(_s)
	var _q = array_create(12, 0)
	for (var i = 0; i < 12; i++) array_set(_q, i, lerp((i == 0 || i == 5 || i == 10) ? 1 : 0, _m[i], _a))
	shader_set(sh_sfx)
	shader_set_uniform_f(shader_get_uniform(sh_sfx, "u_r"), _q[0], _q[1], _q[2], _q[3])
	shader_set_uniform_f(shader_get_uniform(sh_sfx, "u_g"), _q[4], _q[5], _q[6], _q[7])
	shader_set_uniform_f(shader_get_uniform(sh_sfx, "u_b"), _q[8], _q[9], _q[10], _q[11])
	shader_set_uniform_f(shader_get_uniform(sh_sfx, "u_onda"), _onda, _fase, _radio, vista_w() / vista_h())
	shader_set_uniform_f(shader_get_uniform(sh_sfx, "u_baja"), _baja / vista_h())
	draw_surface_ext(_s, vista_x(), vista_y(), vista_w() / _w, vista_h() / _h, 0, c_white, 1)
	shader_reset()
}
// Cómo queda un blanco grisáceo con esos colores (para las rayas)
function sfx_blanco(_m, _g) {
	var _r = 0, _v = 0, _z = 0
	_r = clamp((_m[0] + _m[1] + _m[2]) * _g + _m[3], 0, 1)
	_v = clamp((_m[4] + _m[5] + _m[6]) * _g + _m[7], 0, 1)
	_z = clamp((_m[8] + _m[9] + _m[10]) * _g + _m[11], 0, 1)
	return make_colour_rgb(_r * 255, _v * 255, _z * 255)
}
// Un dibujo que ocupa toda la pantalla
function sfx_entero(_spr, _i, _c, _a) {
	draw_sprite_ext(_spr, _i, vista_x(), vista_y(), vista_w() / 384, vista_h() / 216, 0, _c, _a)
}
// Fotograma de ida y vuelta (los bordes de Remix y Mareo no acaban donde empiezan)
function sfx_vaiven(_q, _n) {
	var _k = floor(_q) mod (2 * _n - 2)
	return (_k < _n) ? _k : 2 * _n - 2 - _k
}
function sfx_anillo(_x, _y, _r1, _r2, _c, _a) {
	if (_r2 <= _r1) exit
	draw_primitive_begin(pr_trianglestrip)
	for (var i = 0; i <= 60; i++)
	{
		draw_vertex_colour(_x + dcos(i * 6) * _r1, _y + dsin(i * 6) * _r1, _c, _a)
		draw_vertex_colour(_x + dcos(i * 6) * _r2, _y + dsin(i * 6) * _r2, _c, _a)
	}
	draw_primitive_end()
}
// Las rayas finas de los bordes (Tambor y Público): cambian a cada momento
function sfx_rayas(_a, _c) {
	var _vx = vista_x(), _vy = vista_y(), _vw = vista_w(), _vh = vista_h(), _mx = _vx + _vw / 2, _my = _vy + _vh / 2
	var _p = (floor(t / 3) mod 40) * 211
	draw_set_alpha(_a)
	draw_set_color(_c)
	for (var i = 0; i < 26; i++)
	{
		// (salen en manojos de dos o tres)
		var _g0 = (i + sfx_azar(_p + i)) * 360 / 26, _n = 1 + floor(sfx_azar(_p + i + 50) * 3)
		for (var k = 0; k < _n; k++)
		{
			var _g = _g0 + k * 2.6, _r = 0.62 + sfx_azar(_p + i * 3 + k + 100) * 0.3, _an = 0.12 + sfx_azar(_p + i * 3 + k + 200) * 0.22
			draw_triangle(_mx + dcos(_g) * _vw * 0.6 * _r, _my + dsin(_g) * _vh * 0.75 * _r, _mx + dcos(_g - _an) * _vw * 0.75, _my + dsin(_g - _an) * _vh * 0.94, _mx + dcos(_g + _an) * _vw * 0.75, _my + dsin(_g + _an) * _vh * 0.94, false)
		}
	}
	draw_set_color(c_white)
	draw_set_alpha(1)
}

function sfx_dibujar() {
	if (tipo == 0) exit
	sfx_tablas()
	var _vx = vista_x(), _vy = vista_y(), _vw = vista_w(), _vh = vista_h(), _mx = _vx + _vw / 2, _my = _vy + _vh / 2
	var _ex = _vw / 384, _ey = _vh / 216, _k = max(_ex, _ey), _T = global.sfx_mat
	switch (tipo)
	{
		case 24:   // Carcajadas: tres filas de bocas que saltan desde abajo (la primera, más grande y más alta)
			var _n = round(8 * _ex), _rosa = make_colour_rgb(255, 150, 190), _azul = make_colour_rgb(120, 170, 255), _oro = make_colour_rgb(255, 215, 110)
			for (var i = 0; i < _n * 6; i++)
			{
				var _fi = (i div _n) mod 3, _len = (i < _n * 3), _j = i mod _n, _q = t - _j * 30 / _n
				if (_q < 0 || _q > 120) continue
				var _g = (0.04 - 0.008 * _fi) / 0.05, _v = (5 - _fi) * (1 - 0.5 * sfx_azar(i))
				var _y = _vy + _vh + 12 - (_v + _g) * sfx_avance(_q, 0.95) + _g * _q, _x = _vx + (frac(_j * 0.618 + 0.1 + _fi * 0.33) + (sfx_azar(i + 30) - 0.5) * 0.12) * _vw
				if (_len)   // los destellos van detrás
				{
					var _a = 0.3 * min(_q / 24, 1, (120 - _q) / 96), _r = (40 - 10 * _fi) * 0.3 * (1 - 0.5 * sfx_azar(i + 60)) * ((_q < 48) ? lerp(0.8, 0.99, _q / 48) : lerp(0.99, 0.75, (_q - 48) / 72))
					var _c = (_fi == 0) ? _rosa : _azul
					if (_fi == 2) _c = _oro
					draw_set_alpha(_a)
					draw_circle_colour(_x, _y, _r, _c, _c, false)
					draw_set_alpha(1)
				}
				else
				{
					var _e = min(1, (120 - _q) / 8.4)
					draw_sprite_ext(spr_sfx_bocas, _fi, _x, _y - 3, _e * (1 + 0.1 * dsin(_q * 36 + i * 70)), _e * (1 + 0.1 * dsin(_q * 36 + i * 70 + 120)), 0, c_white, 1)
				}
			}
			break
		case 25:   // Buu: gotas finas del centro hacia fuera (dos cada paso, y unas más largas una vez sí y otra no)
			for (var i = 0; i < 120; i++)
			{
				var _lar = (i >= 96), _q = _lar ? t - (i - 96) * 2 : t - i / 2
				if (_q < 0 || _q > 60) continue
				var _p = _q / 60, _g = sfx_azar(i + 100) * 360, _r = ((_lar ? 32 : 8) + 4 * (1 - 0.1 * sfx_azar(i + 200)) * sfx_avance(_q, 0.98)) * _k, _c = dcos(_g), _sn = dsin(_g)
				var _ta = 1 - 0.25 * sfx_azar(i + 250), _ea = (_p < 0.2) ? 0.5 + _p * 2.5 : ((_p < 0.5) ? 1 : (1 - _p) * 2)
				var _el = (_p < 0.2) ? 0.5 + _p * 2.5 : ((_p < 0.5) ? lerp(1, 0.66, (_p - 0.2) / 0.3) : (1 - _p) * 1.32)
				// (la gota tiene la punta hacia el centro)
				draw_sprite_ext(spr_sfx_cosas, 4, _mx + _c * _r, _my + _sn * _r, 0.55 * _ea * _ta, (_lar ? 1.5 : 1.05) * _el * _ta, 270 - _g, c_white, 0.9)
			}
			break
		case 26:   // Lanzaconfeti: todo dorado, desde las dos esquinas de abajo
			sfx_filtro(_T.conf[0], min(clamp(t / 25, 0, 1), clamp((135 - t) / 60, 0, 1)), 0, 0, 0, 0)
			var _oro = [make_colour_rgb(255, 236, 120), make_colour_rgb(255, 214, 60), make_colour_rgb(255, 248, 190), make_colour_rgb(226, 160, 30)]
			var _tam = [0, 0.75, 0.19, 0.92, 0.3, 0.97, 0.44, 1, 0.56, 0.97, 0.7, 0.85, 0.8, 0.68, 1, 0]
			// Bolas desenfocadas (30, una cada dos pasos) y brillos (60, uno cada paso), por toda la pantalla
			for (var i = 0; i < 48 * _ex; i++)
			{
				var _bola = (i mod 3 == 0), _q = t - sfx_azar(i) * 60, _vida = _bola ? 120 - 50 * sfx_azar(i + 5) : 60 - 30 * sfx_azar(i + 5)
				if (_q < 0 || _q > _vida) continue
				var _p = _q / _vida, _x = _vx + sfx_azar(i + 20) * _vw, _y = _vy + sfx_azar(i + 60) * _vh + (_bola ? 0.00125 : 0.0025) * _q * _q
				if (_bola) { var _e = 1 - 0.25 * sfx_azar(i + 90); draw_sprite_ext(spr_sfx_cosas, i mod 2, _x, _y, _e, _e, 0, c_white, 0.85 * min(_p / 0.2, 1, (1 - _p) / 0.5)) }
				else { var _e = 1.3 * (1 - 0.33 * sfx_azar(i + 90)) * sfx_claves(_p, _tam); draw_sprite_ext(spr_sfx_cosas, 2, _x, _y, _e, _e, 0, c_white, 0.75 + 0.25 * dsin(t * 18 + i * 60)) }
			}
			// Papelitos: 128 de golpe en cada esquina, y otros que van saliendo por toda la pantalla
			for (var i = 0; i < 380; i++)
			{
				var _q = t, _vida = 180 - 30 * sfx_azar(i + 900), _x, _y, _e
				if (i < 256)
				{
					if (_q > _vida) break
					var _d = (i mod 2 == 0) ? 1 : -1, _s = 16 * (1 - 0.75 * sfx_azar(i + 300)), _g = sfx_azar(i + 600) * 360, _z = 3 * sqrt(sfx_azar(i + 650)), _ad = sfx_avance(_q, 0.925)
					_x = ((_d == 1) ? _vx - 4 : _vx + _vw + 4) + (_d * 0.551 * _s + _z * dcos(_g)) * _ad * _ex
					_y = _vy + _vh + 4 - (0.835 * _s + _z * dsin(_g)) * _ad * _ey + 0.533 * (_q - _ad)
					_e = 0.95 * sfx_claves(_q / _vida, _tam)
				}
				else
				{
					_q = t - (i - 256) * 60 / 124
					_vida -= 60
					if (_q < 0 || _q > _vida) continue
					_x = _vx + sfx_azar(i + 300) * _vw
					_y = _vy + sfx_azar(i + 600) * _vh + 0.533 * (_q - sfx_avance(_q, 0.925))
					_e = 0.85 * min(1, _q / 6, (_vida - _q) / 12)
				}
				_x += 3 * dsin(t * 5 + i * 33)
				var _c = _oro[i mod 4], _an = _e * (0.4 + 1.2 * abs(dsin(t * 11 + i * 25)))
				draw_rectangle_colour(_x - _an, _y - _e * 0.6, _x + _an, _y + _e * 0.6, _c, _c, _c, _c, false)
			}
			// Serpentinas: una por paso y esquina durante seis pasos; dejan un rastro curvo
			for (var i = 0; i < 12; i++)
			{
				var _q = t - (i div 2)
				if (_q <= 0 || _q > 100) continue
				var _d = (i mod 2 == 0) ? 1 : -1, _g = sfx_azar(i + 720) * 360, _hx = _d * 3.3 + 2 * dcos(_g), _hy = 5 + 2 * dsin(_g), _ax = 0, _ay = 0
				for (var j = 0; j <= 8; j++)
				{
					var _u = max(0, _q - j * 1.7), _ad = sfx_avance(_u, 0.975)
					var _x = ((_d == 1) ? _vx - 4 : _vx + _vw + 4) + _hx * _ad * _ex, _y = _vy + _vh + 4 - _hy * _ad * _ey + 4 * (_u - _ad)
					if (j > 0) draw_line_width_colour(_ax, _ay, _x, _y, 1.7 - j * 0.16, _oro[(j < 4) ? 2 : 1], _oro[(j < 4) ? 1 : 3])
					_ax = _x
					_ay = _y
				}
			}
			break
		case 27:   // Casi: la bola negra cruza la pantalla, que se oscurece detrás de ella
			sfx_filtro(_T.casi[0], clamp((t - 20) / 26, 0, 1) * clamp((dura - t) / 24, 0, 1), 0, 0, 0, 0)
			var _q = t / 46, _g = sfx_azar(1) * 50 - 25, _r = _vw / 2 + 60
			if (_q < 1) draw_sprite_ext(spr_sfx_bola, floor(t / 4) mod 4, _mx + (_q * 2 - 1) * _r, _my - 8 + (_q * 2 - 1) * _r * dtan(_g), 1, 1, 0, c_white, 1)
			break
		case 28:   // Derrumbe: tiembla y caen piedras, una por paso
			sfx_filtro([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0], 1, 8 * exp(-t / 26) * abs(dcos(t * 5.2)), 0, 0, 0)
			for (var i = 0; i < 30 * _ex; i++)
			{
				var _q = t - i / _ex
				if (_q < 0 || _q > 100) continue
				var _y = _vy - 22 - sfx_azar(i + 10) * _q + 0.125 * _q * _q, _e = 1.05 * (1 - 0.5 * sfx_azar(i + 60)) * min(1, _q / 4)
				if (_y > _vy + _vh + 16) continue
				draw_sprite_ext(spr_sfx_rocas, i mod 4, _vx + sfx_azar(i + 20) * _vw, _y, _e, _e, sfx_azar(i + 80) * 360 + _q * ((i mod 2 == 0) ? 2 : -2), c_white, 1)
			}
			break
		case 29:   // Drama: humo por los bordes, del azul al rosa y vuelta, con los colores cambiados y temblor
			var _dr = _T.drama
			sfx_filtro(sfx_mezcla(_dr, min(t / 12, array_length(_dr) - 1.01)), 1, 8 * exp(-t / 14) * abs(dcos(t * 9)), 0, 0, 0)
			var _q = clamp(t / 80, 0, 1), _h = 172 + 48 * dsin(min(1, _q * 1.15) * 180)
			sfx_entero(spr_sfx_humo, min(floor(t / 4.7), sprite_get_number(spr_sfx_humo) - 1), make_colour_hsv(_h, 245, 255), 0.9 * clamp((dura - t) / 10, 0, 1))
			break
		case 30:   // Tambor: rayas
			sfx_rayas(0.75, make_colour_rgb(215, 220, 220))
			break
		case 33:   // Rayo: bolas de pinchos blancas unidas por rayos
			sfx_entero(spr_sfx_rayo, floor(t / 2) mod sprite_get_number(spr_sfx_rayo), make_colour_rgb(232, 234, 232), 1)
			break
		case 34:   // Gloria: un haz de luz desde arriba, donde suena
			var _a = min(clamp(t / 16, 0, 1), clamp((dura - t) / 34, 0, 1)), _hx = sfx_x + 8
			sfx_filtro(_T.glo[0], _a, 0, 0, 0, 0)
			var _s = max(135, sfx_y + 8 - _vy) / 135
			draw_sprite_ext(spr_sfx_haz, 0, _hx, _vy, 1, max(1, _s), 0, make_colour_rgb(200, 226, 232), 0.85 * _a)
			for (var i = 0; i < 16; i++)
			{
				var _q = frac(t / 110 + sfx_azar(i)), _w = 12 + _q * 16, _e = 0.4 + sfx_azar(i + 70) * 0.8
				draw_sprite_ext(spr_sfx_cosas, 3, _hx + (sfx_azar(i + 40) * 2 - 1) * _w, _vy + 20 + _q * 120 * _s, _e, _e, 0, c_white, _a * abs(dsin(t * 7 + i * 77)) * dsin(_q * 180))
			}
			break
		case 35:   // Maldad: nubes moradas que pasan despacio
			sfx_filtro(_T.mald[0], min(clamp(t / 65, 0, 1), clamp((dura - t) / 65, 0, 1)), 0, 0, 0, 0)
			// 25 nubes, una cada dos pasos; viven 180 y avanzan despacio hacia la derecha
			for (var i = 0; i < 25 * _ex; i++)
			{
				var _q = t - i * 2 / _ex
				if (_q < 0 || _q > 180) continue
				var _p = _q / 180, _x = _vx + frac(i * 0.618 + 0.07) * (_vw + 60) - 50 + _q * 0.4, _y = _vy + (frac(i * 0.7549 + 0.2) + (sfx_azar(i) - 0.5) * 0.1) * _vh
				draw_sprite_ext(spr_sfx_nubes, i mod sprite_get_number(spr_sfx_nubes), _x, _y, 1, 1, 0, make_colour_rgb(168, 84, 226), 0.9 * min(_p * 4, 1, (1 - _p) * 4))
			}
			break
		case 36:   // Público: las siluetas animando, rayas y la pantalla cambiando de color
			var _a = min(clamp(t / 10, 0, 1), clamp((dura - t) / 25, 0, 1)), _m = sfx_mezcla(_T.pub, t / 7.75)
			sfx_filtro(_m, _a, 0, 0, 0, 0)
			sfx_rayas(0.75 * _a, sfx_blanco(_m, 0.85))
			// [centro, altura de la cabeza, personaje, lado, tamaño]; los Toads van delante
			var _pu = [[35, 6, 0, 1, 0.9], [99, 6, 1, 1, 0.9], [259, 6, 3, -1, 0.9], [345, 6, 4, 1, 0.9], [147, 41, 2, 1, 0.94], [243, 43, 2, 1, 0.94], [73, 35, 2, 1, 1.06], [195, 33, 2, 1, 1.06], [311, 34, 2, 1, 1.06]]
			var _n = max(1, round(_ex)), _e = _vw / _n / 384
			for (var i = 0; i < _n; i++)
				for (var j = 0; j < 9; j++)
				{
					var _p = _pu[j]
					draw_sprite_ext(spr_sfx_publico, _p[2], _vx + (i * 384 + _p[0]) * _e, _vy + _vh + _p[1] - 5 * abs(dsin(t * 7.5 + j * 47)) + 60 * (1 - _a), _p[3] * _p[4], _p[4], 0, c_white, 1)
				}
			break
		case 37:   // Cantante: marrón, con rosas en los lados y pétalos que caen
			var _a = min(clamp(t / 80, 0, 1), clamp((dura - t) / 60, 0, 1))
			sfx_filtro(_T.cant[0], _a, 0, 0, 0, 0)
			// [distancia al borde (negativa: al derecho), altura, dibujo]
			var _ro = [[85, 7, 0], [55, 55, 2], [36, 102, 1], [56, 165, 0], [83, 210, 1], [-74, 8, 0], [-48, 60, 0], [-42, 117, 1], [-58, 185, 0], [-100, 214, 2]]
			for (var i = 0; i < 120; i++)   // pétalos: uno cada cuatro pasos; crecen, flotan casi quietos y menguan
			{
				var _q = t - i * 4
				if (_q < 0 || _q > 180) continue
				var _p = _q / 180, _r = _ro[(i * 7) mod 10], _g = sfx_azar(i + 60) * 360, _e = 1.1 * (1 - 0.3 * sfx_azar(i + 80)) * (1 - abs(_p * 2 - 1))
				var _x = ((_r[0] > 0) ? _vx + _r[0] : _vx + _vw + _r[0]) + dcos(_g) * (17 + 14 * sfx_azar(i) + _q * 0.05), _y = _vy + _r[1] * _ey + dsin(_g) * (17 + 14 * sfx_azar(i) + _q * 0.05)
				draw_sprite_ext(spr_sfx_petalos, (i mod 3) + ((i mod 5 < 2) ? 3 : 0), _x, _y, _e, _e, _g + _q, c_white, _a * min(_p / 0.3, 1, (1 - _p) * 10))
			}
			for (var i = 0; i < array_length(_ro); i++)
			{
				var _r = _ro[i], _b = clamp((t - i * 6) / 77, 0, 1) * clamp((dura - t) / 77, 0, 1), _e = min(1, 0.75 + t * 0.0033) * min(1, 0.9 + (dura - t) * 0.001)
				draw_sprite_ext(spr_sfx_rosas, _r[2], (_r[0] > 0) ? _vx + _r[0] : _vx + _vw + _r[0], _vy + _r[1] * _ey , _e, _e, (i * 77 + t * 0.2) * ((i mod 2 == 0) ? 1 : -1), c_white, _b)
			}
			if (dura - t < 70)
				for (var i = 0; i < 16; i++)
				{
					var _r = _ro[i mod 10]
					draw_sprite_ext(spr_sfx_cosas, 3, ((_r[0] > 0) ? _vx + _r[0] : _vx + _vw + _r[0]) + (sfx_azar(i + 80) - 0.5) * 40, _vy + _r[1] * _ey + (sfx_azar(i + 99) - 0.5) * 40, 1, 1, 0, c_white, abs(dsin(t * 9 + i * 45)) * clamp((dura - t) / 30, 0, 1))
				}
			break
		case 38:   // Fiesta: farolillos en ola por arriba y pétalos que caen despacio
			var _n = 190 * _ex
			for (var i = 0; i < _n; i++)
			{
				var _q = t - i * 220 / _n
				if (_q < 0 || _q > 240) continue
				var _p = _q / 240, _e = 0.85 * min(1, _p * 20, (1 - _p) * 5), _x = _vx + sfx_azar(i + 300) * _vw + 5 * dsin(_q * 5 + i * 41), _y = _vy - 60 + sfx_azar(i + 150) * (_vh + 60) + 0.533 * (_q - sfx_avance(_q, 0.925)) + 3 * dcos(_q * 5 + i * 41)
				draw_sprite_ext(spr_sfx_petalos, 6, _x, _y, _e * (0.35 + 0.65 * abs(dsin(_q * 7 + i * 60))), _e, _q * 6 + i * 60, (i mod 3 == 0) ? make_colour_rgb(255, 215, 240) : c_white, 0.95)
			}
			_n = round(_vw / 45.7)
			for (var i = 0; i <= _n; i++)
			{
				// Aparecen de izquierda a derecha, y viven 360
				var _x = (i + 0.35) * _vw / _n, _q = t - i * 24 / _n, _a = min(clamp(_q / 11, 0, 1), clamp((374 - _q) / 14, 0, 1))
				if (_a > 0) draw_sprite_ext(spr_sfx_farol, 0, _vx + _x, _vy + 9 + 8 * dsin(t * 10 - _x * 0.9) - 20 * (1 - _a), 1, 1, 0, c_white, _a)
			}
			break
		case 39:   // Guitarra: astillas de colores que salen del centro, anillos y la pantalla cambiando de color
			var _a = clamp((dura - t) / 12, 0, 1), _c = make_colour_hsv((18 + t * 6.2) mod 255, 215, 235)
			sfx_filtro(sfx_mezcla(_T.guit, t / 6 + 16.7), min(_a, clamp(t / 20, 0, 1)), 0, 0, 0, 0)
			for (var i = 0; i < 32; i++)   // una por paso, y viven 32
			{
				var _p = t + i - 31
				if (_p < 0) continue
				var _q = (_p mod 32) / 32, _se = floor(_p / 32) * 37 + i, _g = i * 12 + sfx_azar(_se) * 34, _e = (0.45 + sfx_azar(_se + 500) * 0.75) * _k
				var _r = (46 + max(0, _q - 0.45) * 190) * _k, _la = min(1, _q / 0.4)
				draw_sprite_ext(spr_sfx_lasca, clamp(floor((_q - 0.55) / 0.09), 0, 4), _mx + dcos(_g) * _r, _my + dsin(_g) * _r, _e * _la, _e * (0.5 + 0.5 * _la) * ((i mod 2 == 0) ? 1 : -1), -_g, _c, _a)
			}
			for (var i = 0; i < 2; i++)   // un anillo cada 25 pasos; crece del 55 % al tamaño entero en 48
			{
				var _q = (t mod 25) + i * 25, _r = 270 * lerp(0.55, 1, _q / 48)
				if (_q < 48 && t >= _q) sfx_anillo(_mx, _my, _r * _k, _r * 1.02 * _k, _c, _a * min(1, (48 - _q) / 5))
			}
			break
		case 40:   // Remix y Mareo: rayas de colores moviéndose por los bordes, y dos anillos al empezar
		case 41:
			var _spr = (tipo == 40) ? spr_sfx_remix : spr_sfx_mareo, _c = make_colour_hsv((8 + t * 2.12) mod 255, 135, 225)
			sfx_entero(_spr, sfx_vaiven(t / 4, sprite_get_number(_spr)), _c, 0.85 * min(clamp(t / 26, 0, 1), clamp((dura - t) / 24, 0, 1)))
			if (t < 34)
			{
				var _q = t / 26, _c2 = make_colour_hsv((12 + t * 8) mod 255, 70, 170)
				if (_q < 1) sfx_anillo(_mx, _my, (34 + 54 * _q) * _k, (34 + 54 * _q + 5.5 * (1 - _q)) * _k, _c2, 0.75)
				sfx_anillo(_mx, _my, lerp(7, 20, min(1, _q * 1.2)) * _k, lerp(29, 20.4, min(1, _q)) * _k, _c2, 0.75 * clamp((34 - t) / 8, 0, 1))
			}
			break
		case 42:   // Tranquila: ondas de agua desde el centro
			sfx_filtro([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0], 1, 0, 0.014 * clamp((dura - t) / 60, 0, 1) * clamp(t / 6, 0, 1), t * 0.42, 0.1 + t * 0.014)
			break
		case 43:   // Terror: fogonazo, a oscuras y todo en blanco y negro mientras suena
			var _l = 0.65, _s = 0
			if (t < 8) { _l = lerp(1, 1.5, t / 8); _s = 0.33 * t / 8 }
			else if (t < 14) { _l = lerp(1.5, 0, (t - 8) / 6); _s = lerp(0.33, 0, (t - 8) / 6) }
			else if (t < 18) _l = 0.06
			else if (t < 22) _l = lerp(0.06, 0.65, (t - 18) / 4)
			var _fila = [0.25 * _l, 0.6 * _l, 0.15 * _l, _s]
			sfx_filtro([_fila[0], _fila[1], _fila[2], _s, _fila[0], _fila[1], _fila[2], _s, _fila[0], _fila[1], _fila[2], _s], min(clamp(t / 4, 0, 1), clamp((dura - t) / 20, 0, 1)), 0, 0, 0, 0)
			break
		case 21:   // Latido: las esquinas se oscurecen con cada golpe
			var _b = t mod 68, _f = sfx_claves(_b / 68, [0, 0.31, 0.16, 1.01, 0.32, 0.65, 0.54, 0.43, 1, 0.31]), _al = 0.75 * sfx_claves(_b / 68, [0, 0.66, 0.15, 1, 1, 0.66])
			_al *= min(clamp(t / 10, 0, 1), clamp((dura - t) / 20, 0, 1))
			var _es = [[_vx, _vy, 1, 1], [_vx + _vw, _vy, -1, 1], [_vx, _vy + _vh, 1, -1], [_vx + _vw, _vy + _vh, -1, -1]]
			for (var i = 0; i < 4; i++)
			{
				var _q = _es[i]
				draw_primitive_begin(pr_trianglelist)
				draw_vertex_colour(_q[0], _q[1], c_black, _al)
				draw_vertex_colour(_q[0] + _q[2] * 125 * _f * _k, _q[1], c_black, 0)
				draw_vertex_colour(_q[0], _q[1] + _q[3] * 96 * _f * _k, c_black, 0)
				draw_primitive_end()
			}
			break
		case 19:   // Galaxy, Mario Kart y Sunshine: el logo de su consola, que se acerca, encoge y se va
		case 45:
		case 46:
		case 47:   // y la foto de la cucaracha
			var _p = t / dura, _e = ((tipo == 19 || tipo == 47) ? 250 : ((tipo == 45) ? 200 : 160)) / 256 * lerp(1, 0.25, _p)
			draw_sprite_ext((tipo == 47) ? spr_sfx_foto_cuca : spr_sfx_logos, (tipo == 45 || tipo == 46) ? tipo - 44 : 0, _mx, _my, _e, _e, 0, c_white, 1 - abs(_p * 2 - 1))
			break
		case 23:   // Jefe: la cara de Bowsy en rojo sobre quien lo toca, y la pantalla se oscurece un momento
			var _p = t / dura, _os = 0.75 * max(0, 1 - abs(t / 60 * 2 - 1)), _e = 200 / 256 * lerp(1, 0.25, _p)
			draw_set_alpha(_os)
			draw_rectangle_colour(_vx - 2, _vy - 2, _vx + _vw + 2, _vy + _vh + 2, c_black, c_black, c_black, c_black, false)
			draw_set_alpha(1)
			draw_sprite_ext(spr_sfx_logos, 3, sfx_x + 8, sfx_y + 8, _e, _e, 0, merge_colour(make_colour_rgb(255, 60, 45), make_colour_rgb(150, 25, 10), clamp(_p * 2 - 1, 0, 1)), min(_p / 0.2, 1, (1 - _p) / 0.21))
			break
		case 31:   // Tele: trocitos de la pantalla que saltan de sitio, sobre todo a los lados
			var _sf = relleno_foto(), _sw = surface_get_width(_sf), _sh = surface_get_height(_sf), _kx = _sw / _vw, _ky = _sh / _vh
			for (var i = 0; i < 330; i++)
			{
				var _q = (i < 300) ? t - ((i mod 2 == 0) ? 5 : 10) - (i div 2) / 1.5 : t - (i - 300) * 4
				if (_q < 0 || _q > 20) continue
				var _cx = ((i < 300) ? ((i mod 2 == 0) ? 0.125 : 0.875) : 0.5) * _vw + (sfx_azar(i) - 0.5) * 64, _cy = sfx_azar(i + 400) * (_vh - 4)
				var _w = 10 + 38 * sfx_azar(i + 800), _h = (i mod 3 == 0) ? 2 : 1, _dx = (sfx_azar(i + 1200) < 0.5) ? -8 : 8, _dy = (sfx_azar(i + 1600) < 0.5) ? -5 : 5
				_cx = clamp(_cx - _w / 2, 0, _vw - _w)
				draw_surface_part_ext(_sf, clamp(_cx + _dx, 0, _vw - _w) * _kx, clamp(_cy + _dy, 0, _vh - _h) * _ky, _w * _kx, _h * _ky, _vx + _cx, _vy + _cy, 1 / _kx, 1 / _ky, c_white, 1)
			}
			break
		case 32:   // Ninja: Takamaru (Nazo no Murasame Jo) y los ninjas; hay tres escenas y sale una cualquiera
			var _es = sem mod 3, _fn = floor(t / 6) mod 3
			if (_es == 0)   // saltan desde abajo mientras él se defiende en el centro
			{
				var _tam = [0, 0.75, 0.41, 1.46, 0.43, 1.2, 0.44, 1.78, 0.46, 1.55, 1, 2.5]
				for (var i = 0; i < 45 * _ex; i++)
				{
					var _q = t - i * 4 / _ex
					if (_q < 0 || _q > 120) continue
					var _ad = sfx_avance(_q, 0.975), _v = 12 * (1 - 0.75 * sfx_azar(i)), _y = _vy + _vh - _v * _ad * _ey + 8 * (_q - _ad), _e = sfx_claves(_q / 120, _tam)
					if (_y < _vy + _vh + 40) draw_sprite_ext(spr_sfx_ninja, (floor(_q / 6) + i) mod 3, _vx + sfx_azar(i + 60) * _vw, _y, _e, _e, 0, c_white, 1)
				}
			}
			else if (_es == 1)   // aparecen a su alrededor y dan un bote
			{
				for (var i = 0; i < 16; i++)
				{
					var _q = t - (i div 2) * 24
					if (_q < 0 || _q > 120) continue
					var _p = _q / 120, _d = (i mod 2 == 0) ? -1 : 1, _e = 1.25 * sfx_claves(_p, [0, 1, 0.22, 1, 0.23, 0.8, 0.24, 1.2, 0.25, 1])
					draw_sprite_ext(spr_sfx_ninja, (floor(_q / 6) + i) mod 3, _mx + _d * (128 + (sfx_azar(i) - 0.5) * 64) * _ex, _my + (sfx_azar(i + 30) - 0.5) * 150 * _ey, -_d * _e, _e, 0, c_white, 1)
				}
			}
			else   // corren hacia él desde la izquierda
			{
				for (var i = 0; i < 10; i++)
				{
					var _q = t - i * 12
					if (_q < 0 || _q > 240) continue
					var _e = 1.25 * sfx_claves(_q / 240, [0, 1, 0.43, 1, 0.44, 0.8, 0.45, 1.2, 0.46, 1])
					draw_sprite_ext(spr_sfx_ninja, (floor(_q / 6) + i) mod 3, _vx - 10 + 3 * (1 - 0.25 * sfx_azar(i)) * _q, _my + (sfx_azar(i + 30) - 0.5) * 180 * _ey, _e, _e, 0, c_white, 1)
				}
				if (t < 208) draw_sprite_ext(spr_sfx_takamaru, _fn, _vx + _vw + 24 - 2 * t * _ex, _my - 8, 1.25, 1.25, 0, c_white, 1)
			}
			if (_es < 2 && t < 240)
			{
				var _r = t mod 120, _iz = (_r < 60)
				draw_sprite_ext(spr_sfx_takamaru, _fn, _mx + ((_es == 0) ? (_iz ? 8 - _r * 0.4 : -8 + (_r - 60) * 0.4) : 0), _my - 8, _iz ? 1.25 : -1.25, 1.25, 0, c_white, 1)
			}
			break
		// (44, Silencio: no se ve nada, como en el juego)
	}
}
