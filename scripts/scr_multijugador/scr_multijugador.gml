// Multijugador local (1.2.0, no existe en 3.5.1): varios obj_mario en el mismo nivel, cada uno con su
// mando o con el teclado.
//
// El juego está hecho para un solo Mario: el código usa "obj_mario.x" (el primero) y lee el teclado
// directamente. Para no reescribirlo todo:
//  - web_mj_instalar() (web_import.js) intercepta en el motor HTML5 cada "obj_mario.algo" y lo cambia
//    por el Mario que toca según quién pregunta (mj_cual).
//  - Las lecturas del teclado de los controles del juego van por mj_k / mj_kp / mj_kr, que leen los
//    controles del jugador de ese Mario.
//  - Las variables globales de cada jugador (power-up, Yoshi, personaje...) se guardan en su obj_mario
//    y se cargan con mj_cargar() al empezar cada evento suyo.

#macro MJ_TECLADO 99

function mj_init() {
	global.mj_activo = false
	global.mj_jug = []        // [{pad, pj}] en orden de jugador
	global.mj_in = []         // [{c, p}] bits de los controles este paso y el anterior
	global.mj_dueno = noone   // el obj_mario cuyas variables están cargadas en las globales
	global.mj_ctx = noone     // último Mario con el que ha pasado algo (para objetos que crea)
	global.mj_lider = noone   // el que va más adelantado: lo sigue la cámara
	global.mj_jugador_orig = 0
}

// ---------- Controles ----------
function mj_bit(_k) {
	if (_k == global.derecha) return 1
	if (_k == global.izquierda) return 2
	if (_k == global.arriba) return 4
	if (_k == global.abajo) return 8
	if (_k == global.saltar) return 16
	if (_k == global.saltar_spin) return 32
	if (_k == global.lanzar_agarrar) return 64
	return 0
}

// Ojo: nada de | ni & aquí. En HTML5 los operadores de bits devuelven enteros de 64 bits (objetos)
// y las comparaciones con ellos fallan a ratos: los mandos dejaban de responder. Se usa aritmética.
function mj_tiene(_c, _b) { return (floor(real(_c) / _b) mod 2) == 1 }

function mj_leer(_pad) {
	var b = 0
	if (_pad == MJ_TECLADO)
	{
		if (keyboard_check(global.derecha)) b += 1
		if (keyboard_check(global.izquierda)) b += 2
		if (keyboard_check(global.arriba)) b += 4
		if (keyboard_check(global.abajo)) b += 8
		if (keyboard_check(global.saltar)) b += 16
		if (keyboard_check(global.saltar_spin)) b += 32
		if (keyboard_check(global.lanzar_agarrar)) b += 64
	}
	else if (gamepad_is_connected(_pad))
	{
		var _ax = gamepad_axis_value(_pad, gp_axislh), _ay = gamepad_axis_value(_pad, gp_axislv)
		if (gamepad_button_check(_pad, gp_padr) || _ax > 0.5) b += 1
		if (gamepad_button_check(_pad, gp_padl) || _ax < -0.5) b += 2
		if (gamepad_button_check(_pad, gp_padu) || _ay < -0.5) b += 4
		if (gamepad_button_check(_pad, gp_padd) || _ay > 0.5) b += 8
		if (gamepad_button_check(_pad, gp_face1) || gamepad_button_check(_pad, gp_face2)) b += 16
		if (gamepad_button_check(_pad, gp_shoulderl) || gamepad_button_check(_pad, gp_shoulderr) || gamepad_button_check(_pad, gp_shoulderlb) || gamepad_button_check(_pad, gp_shoulderrb)) b += 32
		if (gamepad_button_check(_pad, gp_face3) || gamepad_button_check(_pad, gp_face4)) b += 64
	}
	return b
}

function mj_actualizar_entrada() {
	for (var j = 0; j < array_length(global.mj_jug); j++)
	{
		global.mj_in[j].p = global.mj_in[j].c
		global.mj_in[j].c = mj_leer(global.mj_jug[j].pad)
	}
}

// Jugador al que pertenece el código que se está ejecutando
function mj_j_de() {
	if (object_index == obj_mario)
		return variable_instance_exists(id, "mj_j") ? mj_j : 0
	var _m = mj_cual(false)
	if (_m != obj_mario && instance_exists(_m) && variable_instance_exists(_m, "mj_j")) return _m.mj_j
	return 0
}

function mj_k(_k) {
	if (!global.mj_activo) return keyboard_check(_k)
	var _b = mj_bit(_k)
	if (_b == 0) return keyboard_check(_k)
	var _j = mj_j_de()
	if (_j >= array_length(global.mj_in)) return false
	return mj_tiene(global.mj_in[_j].c, _b)
}
function mj_kp(_k) {
	if (!global.mj_activo) return keyboard_check_pressed(_k)
	var _b = mj_bit(_k)
	if (_b == 0) return keyboard_check_pressed(_k)
	var _j = mj_j_de()
	if (_j >= array_length(global.mj_in)) return false
	return mj_tiene(global.mj_in[_j].c, _b) && !mj_tiene(global.mj_in[_j].p, _b)
}
function mj_kr(_k) {
	if (!global.mj_activo) return keyboard_check_released(_k)
	var _b = mj_bit(_k)
	if (_b == 0) return keyboard_check_released(_k)
	var _j = mj_j_de()
	if (_j >= array_length(global.mj_in)) return false
	return !mj_tiene(global.mj_in[_j].c, _b) && mj_tiene(global.mj_in[_j].p, _b)
}

// ---------- Qué Mario toca ----------
// Objetos que acompañan a un Mario concreto toda su vida (se quedan con el primero que vean)
function mj_es_acompanante() {
	return (object_index == obj_mario_transform2 || object_index == obj_cap_mario || object_index == obj_mario_pballon)
}

// Devuelve el obj_mario del contexto actual. Con _todos, si no hay ninguno claro devuelve obj_mario
// (todos, para "with"); sin _todos devuelve el más cercano (para "obj_mario.x").
function mj_cual(_todos = false) {
	if (!global.mj_activo || !instance_exists(obj_mario)) return obj_mario
	try
	{
		if (object_index == obj_mario) return id
		var _o = other
		var _om = noone
		try { if (instance_exists(_o) && _o.object_index == obj_mario) _om = _o.id } catch (_e) { }
		if (mj_es_acompanante())
		{
			if (!variable_instance_exists(id, "mj_mio") || !instance_exists(mj_mio))
				mj_mio = (_om != noone) ? _om : (instance_exists(global.mj_ctx) ? global.mj_ctx : instance_nearest(x, y, obj_mario))
			if (!_todos) with (mj_mio) mj_cargar()
			return mj_mio
		}
		if (_om != noone)
		{
			if (!_todos) with (_om) mj_cargar()
			return _om
		}
		if (_todos)
		{
			// Solo los que tocan (con margen) a este objeto; si no toca ninguno, a todos
			var _c = collision_rectangle(bbox_left - 4, bbox_top - 4, bbox_right + 4, bbox_bottom + 4, obj_mario, false, true)
			return (_c != noone) ? _c : obj_mario
		}
		var _n = instance_nearest(x, y, obj_mario)
		return (_n != noone) ? _n : obj_mario
	}
	catch (_e2)
	{
		return obj_mario
	}
}

// En los eventos de colisión con obj_mario de otros objetos: recuerda con qué Mario ha sido
function mj_ctx_otro() {
	if (global.mj_activo) global.mj_ctx = other.id
}

// ---------- Variables de cada jugador ----------
function mj_guardar_en(_m) {
	_m.mj_powerup = global.powerup
	_m.mj_yoshi = global.yoshi
	_m.mj_ef = global.ef_repeat
	_m.mj_jugador = global.jugador
}

// Al principio de cada evento de obj_mario: carga en las globales las variables de este Mario.
// Devuelve 1 para poder usarse como "repeat (mj_cargar())".
function mj_cargar() {
	if (!global.mj_activo || object_index != obj_mario || !variable_instance_exists(id, "mj_j")) return 1
	global.mj_ctx = id
	if (global.mj_dueno == id) return 1
	if (instance_exists(global.mj_dueno) && global.mj_dueno.object_index == obj_mario && variable_instance_exists(global.mj_dueno, "mj_j"))
		mj_guardar_en(global.mj_dueno)
	global.powerup = mj_powerup
	global.yoshi = mj_yoshi
	global.ef_repeat = mj_ef
	global.jugador = mj_jugador
	global.mj_dueno = id
	return 1
}

// Mientras un Mario se transforma, los demás se quedan quietos (el resto del nivel también lo está)
function mj_congelado() {
	if (!global.mj_activo || !instance_exists(obj_mario_transform2)) return false
	with (obj_mario_transform2)
		if (variable_instance_exists(id, "mj_mio") && mj_mio != other.id) return true
	return false
}

// Crea el Mario del jugador _j (pequeño y sin nada) en (_x, _y)
function mj_crear_jugador(_j, _x, _y) {
	if (instance_exists(global.mj_dueno) && global.mj_dueno.object_index == obj_mario && variable_instance_exists(global.mj_dueno, "mj_j"))
		mj_guardar_en(global.mj_dueno)
	global.powerup = 0
	global.yoshi = 0
	global.ef_repeat = 0
	global.jugador = global.mj_jug[_j].pj
	var _m = instance_create(_x, _y, obj_mario)
	_m.mj_j = _j
	mj_guardar_en(_m)
	_m.mj_jugador = global.mj_jug[_j].pj
	global.mj_dueno = _m
	return _m
}

// Muerte de un jugador con más Marios vivos: no se reinicia el nivel, reaparece al rato.
// Se llama al principio del Create de obj_deadmario (other = el Mario que muere). Devuelve true si
// la muerte no cuenta para el nivel.
function mj_muerte() {
	if (!global.mj_activo) return false
	var _yo = noone
	try { if (instance_exists(other) && other.object_index == obj_mario) _yo = other.id } catch (_e) { }
	if (_yo == noone && instance_exists(global.mj_dueno)) _yo = global.mj_dueno
	var _vivos = 0
	with (obj_mario) if (id != _yo) _vivos++
	if (_vivos == 0) return false
	if (instance_exists(obj_mj_control) && _yo != noone && variable_instance_exists(_yo, "mj_j"))
		obj_mj_control.resp_t[_yo.mj_j] = current_time + 3000
	// Animación y sonido de muerte (los dibuja obj_mj_control)
	if (instance_exists(obj_mj_control))
	{
		var _n = (global.apariencia == 3)
		array_push(obj_mj_control.muertes, { s: scr_mariodead(), x: x, y: y, vy: 0, t: 0, img: 0, vel: _n ? 1 : 0, espera: _n ? 40 : 30, nsmbu: _n })
		if (_n) audio_play_sound(scr_NSMBU_snd_dead(global.dead_type), 0, false)
		else audio_play_sound(scr_snd_dead(), 1, false)
	}
	global.dead_type = 0
	return true
}

// Empieza una partida multijugador con los jugadores de la sala (array de {pad, pj})
function mj_empezar(_jugadores) {
	global.mj_jug = _jugadores
	global.mj_in = []
	for (var j = 0; j < array_length(_jugadores); j++) global.mj_in[j] = { c: 0, p: 0 }
	global.mj_jugador_orig = global.jugador
	global.jugador = _jugadores[0].pj
	global.mj_dueno = noone
	global.mj_ctx = noone
	global.mj_lider = noone
	global.mj_activo = true
	web_mj_instalar(obj_mario)
	web_mj_activo(1)
	if (!instance_exists(obj_mj_control)) instance_create_depth(0, 0, -15000, obj_mj_control)
}

function mj_terminar() {
	if (!global.mj_activo) return
	global.mj_activo = false
	web_mj_activo(0)
	global.jugador = global.mj_jugador_orig
	global.mj_dueno = noone
}

// ---------- Pantalla dividida (se llaman desde obj_mj_control) ----------
// 2 jugadores: izquierda y derecha a tamaño normal. 3 o 4: cuatro cuadros con la vista entera a la
// mitad de tamaño (el juego dibuja a 2x por dentro, así que se ve nítido).
function mj_split_tam() {
	return (array_length(global.mj_jug) > 2) ? [384, 216] : [192, 216]
}

function mj_split_poner() {
	split = true
	var _np = array_length(global.mj_jug), _cuad = (_np > 2), _t = mj_split_tam()
	var _c0 = view_get_camera(0)
	split_borde = [camera_get_view_border_x(_c0), camera_get_view_border_y(_c0)]
	camera_set_view_target(_c0, noone)
	split_cams = []
	for (var i = 0; i < _np; i++)
	{
		var _cam = _c0
		if (i > 0)
		{
			_cam = camera_create_view(camera_get_view_x(_c0), camera_get_view_y(_c0), _t[0], _t[1], 0, noone, -1, -1, 0, 0)
			split_cams[i] = _cam
			view_set_camera(i, _cam)
			view_set_visible(i, true)
		}
		camera_set_view_size(_cam, _t[0], _t[1])
		if (!_cuad)
		{
			view_set_xport(i, i * 384); view_set_yport(i, 0)
			view_set_wport(i, 384); view_set_hport(i, 432)
		}
		else
		{
			view_set_xport(i, (i mod 2) * 384); view_set_yport(i, (i div 2) * 216)
			view_set_wport(i, 384); view_set_hport(i, 216)
		}
	}
	mj_split_mover(true)
}

function mj_split_quitar() {
	split = false
	for (var i = 1; i < 4; i++)
	{
		view_set_visible(i, false)
		if (i < array_length(split_cams) && split_cams[i] != undefined && split_cams[i] >= 0)
			camera_destroy(split_cams[i])
	}
	split_cams = []
	var _c0 = view_get_camera(0)
	camera_set_view_size(_c0, 384, 216)
	view_set_xport(0, 0); view_set_yport(0, 0)
	view_set_wport(0, 768); view_set_hport(0, 432)
	camera_set_view_border(_c0, split_borde[0], split_borde[1])
	if (instance_exists(obj_levelmanager)) camera_set_view_target(_c0, obj_levelmanager)
}

// Cada vista sigue a su jugador (si está muerto, al que va delante)
function mj_split_mover(_directo) {
	var _t = mj_split_tam()
	for (var i = 0; i < array_length(global.mj_jug); i++)
	{
		var _cam = (i == 0) ? view_get_camera(0) : split_cams[i]
		var _m = noone
		with (obj_mario) if (variable_instance_exists(id, "mj_j") && mj_j == i) _m = id
		if (_m == noone) _m = global.mj_lider
		if (!instance_exists(_m)) continue
		var _tx = clamp(_m.x - _t[0] / 2, 0, max(0, room_width - _t[0]))
		var _ty = clamp(_m.y - _t[1] / 2 - 16, 0, max(0, room_height - _t[1]))
		var _vx = camera_get_view_x(_cam), _vy = camera_get_view_y(_cam)
		if (!_directo) { _tx = _vx + (_tx - _vx) * 0.25; _ty = _vy + (_ty - _vy) * 0.25 }
		camera_set_view_pos(_cam, round(_tx), round(_ty))
	}
}

// El nivel solo activa los objetos cerca de la vista 0: con la pantalla dividida, también cerca de
// las demás (si no, el otro jugador se caería por el suelo desactivado)
function mj_activar_vistas() {
	if (!global.mj_activo) return
	for (var i = 1; i < 4; i++)
	{
		if (!view_get_visible(i)) continue
		var _c = view_get_camera(i)
		var _x = camera_get_view_x(_c), _y = camera_get_view_y(_c), _w = camera_get_view_width(_c), _h = camera_get_view_height(_c)
		instance_activate_region(_x - 128, -96, _w + 256, room_height + 192, true)
		instance_activate_region(_x - 32, _y - 32, _w + 64, _h + 64, true)
	}
}
