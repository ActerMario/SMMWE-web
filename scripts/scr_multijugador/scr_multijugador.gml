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

function mj_leer(_pad) {
	var b = 0
	if (_pad == MJ_TECLADO)
	{
		if (keyboard_check(global.derecha)) b |= 1
		if (keyboard_check(global.izquierda)) b |= 2
		if (keyboard_check(global.arriba)) b |= 4
		if (keyboard_check(global.abajo)) b |= 8
		if (keyboard_check(global.saltar)) b |= 16
		if (keyboard_check(global.saltar_spin)) b |= 32
		if (keyboard_check(global.lanzar_agarrar)) b |= 64
	}
	else if (gamepad_is_connected(_pad))
	{
		var _ax = gamepad_axis_value(_pad, gp_axislh), _ay = gamepad_axis_value(_pad, gp_axislv)
		if (gamepad_button_check(_pad, gp_padr) || _ax > 0.5) b |= 1
		if (gamepad_button_check(_pad, gp_padl) || _ax < -0.5) b |= 2
		if (gamepad_button_check(_pad, gp_padu) || _ay < -0.5) b |= 4
		if (gamepad_button_check(_pad, gp_padd) || _ay > 0.5) b |= 8
		if (gamepad_button_check(_pad, gp_face1) || gamepad_button_check(_pad, gp_face2)) b |= 16
		if (gamepad_button_check(_pad, gp_shoulderl) || gamepad_button_check(_pad, gp_shoulderr) || gamepad_button_check(_pad, gp_shoulderlb) || gamepad_button_check(_pad, gp_shoulderrb)) b |= 32
		if (gamepad_button_check(_pad, gp_face3) || gamepad_button_check(_pad, gp_face4)) b |= 64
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
	return (global.mj_in[_j].c & _b) != 0
}
function mj_kp(_k) {
	if (!global.mj_activo) return keyboard_check_pressed(_k)
	var _b = mj_bit(_k)
	if (_b == 0) return keyboard_check_pressed(_k)
	var _j = mj_j_de()
	if (_j >= array_length(global.mj_in)) return false
	return ((global.mj_in[_j].c & _b) != 0) && ((global.mj_in[_j].p & _b) == 0)
}
function mj_kr(_k) {
	if (!global.mj_activo) return keyboard_check_released(_k)
	var _b = mj_bit(_k)
	if (_b == 0) return keyboard_check_released(_k)
	var _j = mj_j_de()
	if (_j >= array_length(global.mj_in)) return false
	return ((global.mj_in[_j].c & _b) == 0) && ((global.mj_in[_j].p & _b) != 0)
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
