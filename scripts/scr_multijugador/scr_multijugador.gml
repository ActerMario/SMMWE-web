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
	mp_init()
	ed_init()
	zona_init()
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
	else if (_pad == MJ_RED_LOCAL)
	{
		var _k = mj_leer(MJ_TECLADO)
		var _g = 0
		for (var g = 0; g < 16; g++) if (gamepad_is_connected(g)) { _g = mj_leer(g); if (_g != 0) break }
		for (var _bit = 1; _bit <= 64; _bit *= 2) if (mj_tiene(_k, _bit) || mj_tiene(_g, _bit)) b += _bit
	}
	else if (_pad >= 0 && gamepad_is_connected(_pad))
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
	if (global.mp_red) exit   // en red lo hace obj_persistent (Begin Step)
	for (var j = 0; j < array_length(global.mj_jug); j++)
	{
		global.mj_in[j].p = global.mj_in[j].c
		global.mj_in[j].c = mj_leer(global.mj_jug[j].pad)
	}
}

// Mario de cualquier estilo (obj_marioU es el de NSMBU y 3D World)
function mj_es_mario(_o) {
	return (_o == obj_mario || _o == obj_marioU)
}

// Jugador al que pertenece el código que se está ejecutando
function mj_j_de() {
	if (mj_es_mario(object_index))
		return variable_instance_exists(id, "mj_j") ? mj_j : 0
	var _m = mj_cual(false)
	if (_m != obj_mario && instance_exists(_m) && variable_instance_exists(_m, "mj_j")) return _m.mj_j
	return 0
}

// Con el nivel del revés (subterráneo de noche), arriba y abajo se cambian: se pulsa hacia donde se ve
function mj_vuelta(_k) {
	if (global.modo_noche != 1 || (_k != global.arriba && _k != global.abajo) || !vuelta_es()) return _k
	return (_k == global.arriba) ? global.abajo : global.arriba
}

function mj_k(_k) {
	_k = mj_vuelta(_k)
	if (!global.mj_activo) return keyboard_check(_k)
	var _b = mj_bit(_k)
	if (_b == 0) return keyboard_check(_k)
	var _j = mj_j_de()
	if (_j >= array_length(global.mj_in)) return false
	if (_b == 32 && global.mj_in[_j].tapa) return false   // esa pulsación ha sido para agarrar (scr_mj_contacto)
	return mj_tiene(global.mj_in[_j].c, _b)
}
function mj_kp(_k) {
	_k = mj_vuelta(_k)
	if (!global.mj_activo) return keyboard_check_pressed(_k)
	var _b = mj_bit(_k)
	if (_b == 0) return keyboard_check_pressed(_k)
	var _j = mj_j_de()
	if (_j >= array_length(global.mj_in)) return false
	if (_b == 32 && global.mj_in[_j].tapa) return false
	return mj_tiene(global.mj_in[_j].c, _b) && !mj_tiene(global.mj_in[_j].p, _b)
}
function mj_kr(_k) {
	_k = mj_vuelta(_k)
	if (!global.mj_activo) return keyboard_check_released(_k)
	var _b = mj_bit(_k)
	if (_b == 0) return keyboard_check_released(_k)
	var _j = mj_j_de()
	if (_j >= array_length(global.mj_in)) return false
	if (_b == 32 && global.mj_in[_j].tapa) return false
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
		if (mj_es_mario(object_index)) return id
		// Objetos que saben con qué Mario están (el trampolín: el que ha caído encima)
		if (variable_instance_exists(id, "mj_fijo") && mj_fijo != noone && instance_exists(mj_fijo))
		{
			if (!_todos) with (mj_fijo) mj_cargar()
			return mj_fijo
		}
		var _o = other
		var _om = noone
		try { if (instance_exists(_o) && mj_es_mario(_o.object_index)) _om = _o.id } catch (_e) { }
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

// Para los que acompañan a un Mario (la transformación del power-up...): pone en las globales las
// de SU Mario. Si no, el power-up se lo lleva (o lo muestra) el Mario que se cargó el último
// En las versiones nativas (Android y PC) no se puede interceptar "obj_mario.algo" como en la web: al compilarlas,
// tools/nativo_mario.py cambia en la copia del código cada "obj_mario.algo" por "mj_uno().algo"
function mj_uno() {
	if (!global.mj_activo) return obj_mario
	var _m = mj_cual(false)
	return instance_exists(_m) ? _m : obj_mario
}

function mj_cargar_mio() {
	if (!global.mj_activo) return 1
	if (!variable_instance_exists(id, "mj_mio") || !instance_exists(mj_mio)) mj_cual(true)
	if (variable_instance_exists(id, "mj_mio") && instance_exists(mj_mio)) with (mj_mio) mj_cargar()
	return 1
}

// En los eventos de colisión con obj_mario de otros objetos: recuerda con qué Mario ha sido
function mj_ctx_otro() {
	if (!global.mj_activo) exit
	global.mj_ctx = other.id
	// Y sus variables (power-up, Yoshi...): el objeto las mira y las cambia para ese Mario
	try { if (instance_exists(other) && mj_es_mario(other.object_index)) with (other) mj_cargar() } catch (_e) { }
}

// ---------- Variables de cada jugador ----------
function mj_guardar_en(_m) {
	_m.mj_powerup = global.powerup
	_m.mj_yoshi = global.yoshi
	_m.mj_ef = global.ef_repeat
	_m.mj_jugador = global.jugador
}

// Al cambiar un Mario por otro objeto (obj_mario -> obj_marioU al cargar un nivel NSMBU): el nuevo
// sigue siendo el mismo jugador
function mj_pasar_a(_nuevo) {
	if (!variable_instance_exists(id, "mj_j")) exit
	_nuevo.mj_j = mj_j
	_nuevo.mj_powerup = mj_powerup
	_nuevo.mj_yoshi = mj_yoshi
	_nuevo.mj_ef = mj_ef
	_nuevo.mj_jugador = mj_jugador
	if (global.mj_dueno == id) global.mj_dueno = _nuevo
}

// Al principio de cada evento de obj_mario: carga en las globales las variables de este Mario.
// Devuelve 1 para poder usarse como "repeat (mj_cargar())".
function mj_cargar() {
	if (!global.mj_activo || !mj_es_mario(object_index) || !variable_instance_exists(id, "mj_j")) return 1
	global.mj_ctx = id
	if (global.mj_dueno == id) return 1
	if (instance_exists(global.mj_dueno) && mj_es_mario(global.mj_dueno.object_index) && variable_instance_exists(global.mj_dueno, "mj_j"))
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

// (en el contexto de un Mario, al principio de su Step y End Step) si otro se está transformando,
// este se queda quieto de verdad: durante la transformación el nivel está desactivado (el suelo
// también) y con solo saltarse su código la gravedad lo seguía moviendo y se caía muy abajo.
// Al acabar recupera la velocidad que llevaba. Devuelve true mientras está congelado.
function mj_congelar() {
	if (mj_congelado())
	{
		if (!variable_instance_exists(id, "mj_cong") || !is_array(mj_cong))
			mj_cong = [x, y, hspeed, vspeed, gravity, image_speed]
		x = mj_cong[0]; y = mj_cong[1]
		hspeed = 0; vspeed = 0; gravity = 0
		image_speed = 0
		return true
	}
	if (variable_instance_exists(id, "mj_cong") && is_array(mj_cong))
	{
		hspeed = mj_cong[2]; vspeed = mj_cong[3]; gravity = mj_cong[4]
		image_speed = mj_cong[5]
		mj_cong = undefined
	}
	return false
}

// En red: el jugador _j se ha ido de la partida (su Mario ya no reaparece)
function mj_fuera(_j) {
	return variable_struct_exists(global.mj_jug[_j], "fuera") && global.mj_jug[_j].fuera
}

// Crea el Mario del jugador _j (pequeño y sin nada) en (_x, _y)
function mj_crear_jugador(_j, _x, _y) {
	if (instance_exists(global.mj_dueno) && mj_es_mario(global.mj_dueno.object_index) && variable_instance_exists(global.mj_dueno, "mj_j"))
		mj_guardar_en(global.mj_dueno)
	global.powerup = 0
	global.yoshi = 0
	global.ef_repeat = 0
	global.jugador = global.mj_jug[_j].pj
	// En NSMBU y 3D World el jugador es obj_marioU (hijo de obj_mario con los sprites y la física de
	// ese estilo); con obj_mario el juego se paraba al andar (sin sprites NSMBU)
	var _m = instance_create(_x, _y, (global.apariencia == 3) ? obj_marioU : obj_mario)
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
	try { if (instance_exists(other) && mj_es_mario(other.object_index)) _yo = other.id } catch (_e) { }
	if (_yo == noone && instance_exists(global.mj_dueno)) _yo = global.mj_dueno
	var _vivos = 0
	with (obj_mario) if (id != _yo) _vivos++
	if (_vivos == 0) return false
	if (instance_exists(obj_mj_control) && _yo != noone && variable_instance_exists(_yo, "mj_j"))
	{
		obj_mj_control.resp_t[_yo.mj_j] = current_time + 3000
		// Su cámara se queda donde murió: esa zona sigue activa hasta que reaparezca (si no,
		// desaparecían el suelo y los objetos de su pantalla)
		obj_mj_control.muerto_en[_yo.mj_j] = [_yo.x, _yo.y]
	}
	// Animación y sonido de muerte (los dibuja obj_mj_control)
	if (instance_exists(obj_mj_control))
	{
		var _n = (global.apariencia == 3)
		array_push(obj_mj_control.muertes, { s: scr_mariodead(), j: (_yo != noone && variable_instance_exists(_yo, "mj_j")) ? _yo.mj_j : 0, x: x, y: y, vy: 0, t: 0, img: 0, vel: _n ? 1 : 0, espera: _n ? 40 : 30, nsmbu: _n })
		if (_n) snd3dw_play(scr_NSMBU_snd_dead(global.dead_type), 0, false)
		else snd3dw_play(scr_snd_dead(), 1, false)
	}
	global.dead_type = 0
	return true
}

// Empieza una partida multijugador con los jugadores de la sala (array de {pad, pj})
function mj_empezar(_jugadores) {
	global.mj_jug = _jugadores
	global.mj_in = []
	for (var j = 0; j < array_length(_jugadores); j++) global.mj_in[j] = { c: 0, p: 0, tapa: false }
	// Solo si no había ya una partida (si no, al acabar te quedabas con el personaje de otro)
	if (!global.mj_activo) global.mj_jugador_orig = global.jugador
	global.jugador = _jugadores[0].pj
	global.mj_dueno = noone
	global.mj_ctx = noone
	global.mj_lider = noone
	global.mj_activo = true
	if (IS_WEB) web_mj_instalar(obj_mario)
	if (IS_WEB) web_mj_activo(1)
	if (!instance_exists(obj_mj_control)) instance_create_depth(0, 0, -15000, obj_mj_control)
}

function mj_terminar() {
	if (!global.mj_activo) exit
	global.mj_activo = false
	if (IS_WEB) web_mj_activo(0)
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
		if (_m == noone && instance_exists(obj_mj_control)) { if (is_struct(obj_mj_control.burb[i])) _m = obj_mj_control.burb[i] }
		if (!is_struct(_m))
		{
			if (_m == noone) _m = global.mj_lider
			if (!instance_exists(_m)) continue
		}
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
	if (!global.mj_activo) exit
	for (var i = 1; i < 4; i++)
	{
		if (!view_get_visible(i)) continue
		var _c = view_get_camera(i)
		var _x = camera_get_view_x(_c), _y = camera_get_view_y(_c), _w = camera_get_view_width(_c), _h = camera_get_view_height(_c)
		instance_activate_region(_x - 128, -96, _w + 256, room_height + 192, true)
		instance_activate_region(_x - 32, _y - 32, _w + 64, _h + 64, true)
	}
	// En red cada uno ve a su personaje (la cámara de la lógica es la misma en todos): se activa la
	// zona de cada jugador, igual en todos los navegadores
	if (global.mp_red)
	{
		with (obj_mario)
		{
			instance_activate_region(x - 192 - 128, -96, 384 + 256, room_height + 192, true)
			instance_activate_region(x - 192 - 32, y - 108 - 32, 384 + 64, 216 + 64, true)
		}
		// Y donde murió quien espera para reaparecer (su cámara sigue ahí)
		if (instance_exists(obj_mj_control))
			for (var j = 0; j < array_length(obj_mj_control.muerto_en); j++)
			{
				var _p = obj_mj_control.muerto_en[j]
				if (!is_array(_p)) continue
				instance_activate_region(_p[0] - 192 - 128, -96, 384 + 256, room_height + 192, true)
				instance_activate_region(_p[0] - 192 - 32, _p[1] - 108 - 32, 384 + 64, 216 + 64, true)
			}
	}
}

// En red: el Mario del jugador de este navegador (noone si no está)
function mp_mi_mario() {
	var _r = noone
	with (obj_mario) if (variable_instance_exists(id, "mj_j") && global.mj_jug[mj_j].pad == MJ_RED_LOCAL) _r = id
	return _r
}

// ======================= MULTIJUGADOR EN RED =======================
// Lockstep: cada navegador simula el nivel entero con los botones de todos (web_import.js guarda
// los botones de cada fotograma y para el juego mientras falten los de alguien). Así lo que pasa
// en el nivel (enemigos, bloques...) es igual en todas las pantallas.
// Por eso, mientras se juega en red, nada puede depender de cosas locales: la pausa no para el
// juego (sale un aviso para salir), la presentación no se puede saltar y el reloj (current_time)
// cuenta fotogramas.
#macro MJ_RED -1          // pad de un jugador de otro navegador
#macro MJ_RED_LOCAL 98    // pad del jugador de este navegador: teclado o cualquier mando
#macro RED_PRESENTA_MS 5000 // presentación de los jugadores antes de un nivel en red
#macro RED_JUGAR_X 337     // partida rápida: botón Jugar, encima del recuadro 2/4
#macro RED_JUGAR_Y 170
#macro MP_CUENTA 180      // fotogramas de la cuenta atrás (3, 2, 1) antes de poder moverse

function mp_init() {
	global.mp_barrera = 0; global.mp_techo = -100000; global.mp_suelo = 0
	global.mp_sonido = {}        // en red, hasta qué fotograma suena cada sonido (scr_snd3dw)
	global.mp_red = false        // jugando un nivel en red ahora mismo
	global.mp_corriendo = false  // ya se cuentan fotogramas (desde que empieza el nivel)
	global.mp_sala = undefined   // última información de la sala (del servidor)
	global.mp_lista = []         // salas públicas
	global.mp_lista_t = 0
	global.mp_error = ""         // último error del servidor (para el aviso)
	global.mp_empezar = undefined// el anfitrión ha empezado un nivel (lo recoge obj_online_mundo)
	global.mp_pend = []          // mensajes esperando a que se abra la conexión
	global.mp_semilla = 0
	global.mp_yo = -1
	global.mp_pausa = 0          // menú de pausa en red abierto (fotogramas que lleva abierto)
	global.mp_desync = 0
	global.mp_cuenta = -1        // fotograma en que empieza la cuenta atrás (-1 = todavía no)
	global.mp_chat = []          // últimos mensajes del chat {n, pj, x, t}
}

function mp_url() { return string_replace(ONLINE_URL, "https://", "wss://") + "/api/mp" }

function mp_conectar() {
	if (web_mp_estado() == 0)
	{
		web_mp_conectar(mp_url())
		var _yo = mp_yo_msg()
		if online_logged_in() _yo.token = global.online_token
		global.mp_pend = [_yo]
	}
}

// Quién eres para la sala: nombre, personaje y ropa del creador (si juegas con ella)
function mp_yo_msg() {
	return { t: "yo", nombre: online_logged_in() ? global.online_user : "Jugador", pj: global.jugador, ropa: skin_texto() }
}

function mp_enviar(_m) {
	// Al entrar en una sala, tu ropa de ahora (puede haber cambiado desde que se conectó)
	if (web_mp_estado() == 2 && (_m.t == "crear" || _m.t == "unir" || _m.t == "rapida")) web_mp_enviar(json_stringify(mp_yo_msg()))
	if (web_mp_estado() == 2) web_mp_enviar(json_stringify(_m))
	else { mp_conectar(); array_push(global.mp_pend, _m) }
}

function mp_desconectar() {
	web_mp_cerrar()
	global.mp_sala = undefined
	global.mp_pend = []
	global.mp_empezar = undefined
}

// Lo llama obj_persistent en cada paso: lee lo que manda el servidor
function mp_procesar() {
	if (web_mp_estado() == 2 && array_length(global.mp_pend) > 0)
	{
		for (var i = 0; i < array_length(global.mp_pend); i++) web_mp_enviar(json_stringify(global.mp_pend[i]))
		global.mp_pend = []
	}
	repeat (50)
	{
		var _t = web_mp_recibir()
		if (_t == "") break
		var _m
		try { _m = json_parse(_t) } catch (_e) { continue }
		if (!is_struct(_m) || !variable_struct_exists(_m, "t")) continue
		switch (_m.t)
		{
			case "sala": global.mp_sala = _m; global.mp_yo = _m.yo; break
			case "lista": global.mp_lista = _m.salas; break
			case "error": global.mp_error = _m.e; break
			case "empezar": global.mp_empezar = _m; break
			case "chat":
				array_push(global.mp_chat, { n: string(_m.n), pj: clamp(real(_m.pj), 0, 3), txt: string(_m.x), t: get_timer() / 1000 })
				if (array_length(global.mp_chat) > 6) array_delete(global.mp_chat, 0, 1)
				break
			// Editor en red (scr_editor_red)
			case "editar": global.ed_ir = true; break
			case "ed_pide": array_push(global.ed_pides, real(_m.a)); break
			case "ed_nivel": if (global.ed_esperando) global.ed_nivel_txt = string(_m.d); break
			case "ed": if (global.ed_red && is_struct(_m.d)) array_push(global.ed_cola, _m.d); break
			case "cur":
				var _s = real(_m.s)
				if (_s >= 0 && _s < 4)
				{
					var _c = variable_struct_exists(_m, "c") ? real(_m.c) : 0
					var _v = global.ed_cur[_s]
					if (is_undefined(_v)) global.ed_cur[_s] = { x: real(_m.x), y: real(_m.y), dx: real(_m.x), dy: real(_m.y), c: _c, t: get_timer() / 1000 }
					else { _v.x = real(_m.x); _v.y = real(_m.y); _v.c = _c; _v.t = get_timer() / 1000 }
				}
				break
			case "desconectado":
				if (!is_undefined(global.mp_sala)) global.mp_error = "desconectado"
				global.mp_sala = undefined
				if (global.mp_red) mp_salir_partida()
				break
		}
	}
}

// Jugadores de la sala para mj_empezar (en orden de slot): el de este navegador con MJ_RED_LOCAL
function mp_jugadores() {
	var _r = []
	if (is_undefined(global.mp_sala)) return _r
	var _j = global.mp_sala.jugadores
	for (var s = 0; s < array_length(_j); s++)
		if (!is_undefined(_j[s]) && is_struct(_j[s]))
			array_push(_r, { pad: (s == global.mp_sala.yo) ? MJ_RED_LOCAL : MJ_RED, pj: _j[s].pj, slot: s, nombre: _j[s].nombre,
				ropa: skin_leer(variable_struct_exists(_j[s], "ropa") ? _j[s].ropa : "") })
	return _r
}

// Empieza la partida en red (antes del room_goto del nivel)
function mp_empezar_partida(_jug, _semilla, _retraso) {
	var _slots = ""
	for (var i = 0; i < array_length(_jug); i++) _slots += string(_jug[i].slot) + ","
	global.mp_semilla = _semilla
	global.mp_sonido = {}
	global.mp_red = true
	global.mp_corriendo = false
	global.mp_pausa = 0
	global.mp_desync = 0
	global.mp_cuenta = -1
	est_suma("co_plays")
	web_mp_empezar(global.mp_sala.yo, _slots, _retraso)
	mj_empezar(_jug)
}

// Al empezar el nivel (Room Start): avisar de que ya está cargado y esperar a los demás
function mp_nivel_listo() {
	if (!global.mp_red || global.mp_corriendo) exit
	global.mp_corriendo = true
	web_mp_esperar_go()
	mp_enviar({ t: "listo" })
}

// Salir de la partida (el aviso de la pausa, o se ha cortado la conexión)
function mp_salir_partida() {
	if (!global.mp_red) exit
	web_mp_terminar()
	global.mp_red = false
	global.mp_corriendo = false
	if (web_mp_estado() == 2) mp_enviar({ t: "salir" })
	global.mp_sala = undefined
	global.nm_play = 1
	global.online_return = 0
	audio_stop_all()
	room_goto(rm_course_world)
}

// Fin del nivel (meta): desde aquí cada uno sigue por su cuenta (pantalla de nivel superado)
function mp_fin_nivel() {
	if (!global.mp_red) exit
	web_mp_terminar()
	global.mp_red = false
	global.mp_corriendo = false
	mp_enviar({ t: "fin" })
	global.mp_pausa = 0
}

// Entrada de este paso en red (en vez de leer los mandos de los jugadores)
// Solo en las pruebas: el estado de cada jugador en cada fotograma, para comparar dos copias
function mp_traza(_f) {
	var _t = "T " + string(_f) + " n" + string(instance_count)
	for (var j = 0; j < array_length(global.mj_in); j++) _t += " b" + string(global.mj_in[j].c)
	with (obj_mario) _t += " | " + string(variable_instance_exists(id, "mj_j") ? mj_j : undefined) + " " + string_format(x, 0, 5) + " " + string_format(y, 0, 5) + " " + string_format(hspeed, 0, 5) + " " + string_format(vspeed, 0, 5) + " " + string_format(gravity, 0, 5) + " s" + string(state) + " " + object_get_name(object_index) + " " + sprite_get_name(sprite_index) + " " + string_format(image_index, 0, 4) + " " + string(bbox_left) + " " + string(bbox_right) + " " + string(bbox_top) + " " + string(bbox_bottom)
	if (instance_count < 12) with (all) _t += " | " + object_get_name(object_index) + " a" + string(alarm[0]) + "," + string(alarm[1]) + "," + string(alarm[2]) + " y" + string_format(y, 0, 2) + " i" + string_format(image_alpha, 0, 3)
	with (obj_claw) if (abs(x - obj_mario.x) < 400) _t += " | g" + string(xstart) + " " + string_format(x, 0, 5) + " " + string_format(y, 0, 5) + " " + string(hold) + " " + string(ready) + " " + string(alarm[0]) + " " + string_format(knopen_xspeed[segmenten], 0, 9) + " " + string_format(knopen_x[segmenten], 0, 9)
	if (_f > 160 && _f mod 20 == 0) { var _m = {}; with (all) { var _k = object_get_name(object_index); _m[$ _k] = (variable_struct_exists(_m, _k) ? _m[$ _k] : 0) + 1 } var _ks = variable_struct_get_names(_m); array_sort(_ks, true); var _u = "O " + string(_f); for (var _i = 0; _i < array_length(_ks); _i++) _u += " " + _ks[_i] + ":" + string(_m[$ _ks[_i]]); show_debug_message(_u) }
	show_debug_message(_t)
}

function mp_actualizar_entrada() {
	if (!global.mp_corriendo) exit
	var _escribe = (instance_exists(obj_mj_control) && !is_undefined(obj_mj_control.chat_txt))
	web_mp_local((global.mp_pausa > 0 || _escribe) ? 0 : mj_leer(MJ_RED_LOCAL))   // en el menú de pausa o escribiendo no te mueves
	var _f = web_mp_frame()
	for (var j = 0; j < array_length(global.mj_jug); j++)
	{
		global.mj_in[j].p = global.mj_in[j].c
		var _b = web_mp_bits(global.mj_jug[j].slot, _f)
		if (_b < 0)
		{
			// Se ha ido: su Mario desaparece (en el mismo fotograma en todos los navegadores)
			_b = 0
			if (!variable_struct_exists(global.mj_jug[j], "fuera") || !global.mj_jug[j].fuera)
			{
				global.mj_jug[j].fuera = true
				with (obj_mario) if (variable_instance_exists(id, "mj_j") && mj_j == j)
				{
					instance_create(x, y, obj_smoke)
					instance_destroy()
				}
			}
		}
		global.mj_in[j].c = _b
	}
	// Cuenta atrás al empezar (cuando acaba la presentación): hasta entonces nadie se mueve
	// (durante la cuenta atrás uno se puede mover, pero no pasar la barrera: obj_mj_control)
	if (global.mp_cuenta < 0 && instance_exists(obj_mario) && !instance_exists(obj_mariostart))
	{
		global.mp_cuenta = _f
		var _bx = -100000
		with (obj_mario) _bx = max(_bx, bbox_right)
		global.mp_barrera = _bx + 6; var _by = 100000; with (obj_mario) _by = min(_by, bbox_top); global.mp_techo = _by - 20; var _bb = -100000; with (obj_mario) _bb = max(_bb, bbox_bottom); global.mp_suelo = _bb
	}
	if (global.mp_cuenta < 0)
		for (var j = 0; j < array_length(global.mj_jug); j++) global.mj_in[j].c = 0
	// Cada segundo se compara una "suma" del estado con los demás para detectar desincronizaciones
	if (_f mod 60 == 0)
	{
		var _s = instance_count
		with (obj_mario) _s += floor(x) * 3 + floor(y) * 7
		global.mp_desync = web_mp_suma(_f, _s)
	}
	if (obj_persistent.prueba_red) mp_traza(_f)
	web_mp_avanzar()
}

// Menú de pausa en red: el mismo diseño que la pausa de Niveles Mundiales, pero sin congelar el juego
// (los demás siguen jugando) y con "Salir" como único botón. Mientras está abierto tus botones no cuentan
function mp_pausa_alternar() {
	if (!global.mp_red) exit
	if (instance_exists(obj_settings_panel) || (instance_exists(obj_nm_reportar) || instance_exists(obj_comentarios))) exit
	if (global.mp_pausa > 0) mp_pausa_cerrar()
	else if (!instance_exists(obj_player_goal_parent))
	{
		global.mp_pausa = 1
		snd3dw_play(scr_snd_pausa(), 0, false)
		with (obj_mj_control) { pausa_hover = 0; pausa_pulsado = 0; pausa_voto = 0; pausa_rep = 0; pausa_aj = 0 }
		if (!instance_exists(obj_cursor))
		{
			var _cur = instance_create_depth(mouse_x, mouse_y, -16000, obj_cursor)
			_cur.depth = -16000   // su Create le pone -15000, lo mismo que el menú: tiene que ir por encima
			if (obj_persistent.modo_android != 0) _cur.visible = false
		}
	}
}
function mp_pausa_cerrar() {
	global.mp_pausa = 0
	snd3dw_play(scr_snd_pausa(), 0, false)
	with (obj_cursor) instance_destroy()
	with (obj_nm_reportar) instance_destroy()
}
// Botón Salir y demás (en coordenadas de la vista, 384x216)
#macro MP_PAUSA_BX 255
#macro MP_PAUSA_BY 105   // Continuar; debajo Volver a empezar (+26, en gris en red) y Salir (+52)
function mp_pausa_paso() {
	if (!global.mp_red || global.mp_pausa <= 0) { pausa_hover = 0; pausa_pulsado = 0; exit }
	global.mp_pausa++
	if (pausa_pulsado > 0) { pausa_pulsado -= 1; if (pausa_pulsado <= 0) { with (obj_cursor) instance_destroy(); mp_salir_partida() } exit }
	var _libre = !instance_exists(obj_settings_panel) && !(instance_exists(obj_nm_reportar) || instance_exists(obj_comentarios))
	var _s = pantalla_gk()
	var _mx = device_mouse_x_to_gui(0) / _s - global.pant_dx, _my = device_mouse_y_to_gui(0) / _s - global.pant_dy
	var _a = [pausa_hover, pausa_voto, pausa_rep, pausa_aj]
	// 1 Continuar, 2 Volver a empezar (bloqueado: en red no se puede reiniciar solo para uno), 3 Salir
	pausa_hover = 0
	if (_libre && _mx >= MP_PAUSA_BX && _mx < MP_PAUSA_BX + sprite_get_width(spr_bt_parent))
		for (var k = 0; k < 3; k++) if (k != 1 && _my >= MP_PAUSA_BY + k * 26 && _my < MP_PAUSA_BY + k * 26 + sprite_get_height(spr_bt_parent)) pausa_hover = k + 1
	pausa_voto = 0
	if (_libre) { if (point_distance(_mx, _my, 281, 71) < 27) pausa_voto = 1 else if (point_distance(_mx, _my, 341, 71) < 27) pausa_voto = -1 }
	pausa_rep = _libre && (_mx >= 329 && _my >= 183 && _mx < 350 && _my < 204)
	pausa_aj = _libre && (_mx >= 352 && _my >= 183 && _mx < 352 + sprite_get_width(spr_settings_button_about) && _my < 183 + sprite_get_height(spr_settings_button_about))
	if ((pausa_hover != 0 && pausa_hover != _a[0]) || (pausa_voto != 0 && pausa_voto != _a[1]) || (pausa_rep && !_a[2])) { snd3dw_stop(snd_paloma_move); snd3dw_play(snd_paloma_move, 0, false) }
	if (pausa_aj && !_a[3]) { snd3dw_stop(snd_menu_settings_button_move); snd3dw_play(snd_menu_settings_button_move, 0, false) }
	if (!_libre || global.mp_pausa <= 15) exit
	var _clic = mouse_check_button_pressed(mb_left) || mouse_check_button_released(mb_left)   // un clic rápido a veces deja solo uno de los dos
	if (pausa_hover == 1 && _clic) { mp_pausa_cerrar(); exit }
	if (pausa_hover == 3 && _clic)
	{
		snd3dw_play(snd_salir_del_nivel, 0, false)
		pausa_pulsado = 6
		exit
	}
	if (!_clic) exit
	if (pausa_aj)
	{
		snd3dw_stop(snd_niveles_mundiales); snd3dw_play(snd_niveles_mundiales, 0, false)
		var _c = view_get_camera(0)
		instance_create(camera_get_view_x(_c), camera_get_view_y(_c), obj_settings_panel)
		// Cambiar de personaje a mitad de partida desincronizaría a los demás: aquí no se puede
		with (obj_selecting_player) instance_destroy()
		exit
	}
	if (pausa_rep)
	{
		snd3dw_play(snd_abrir_menu, 0, false)
		with (instance_create_depth(0, 0, depth - 50, obj_nm_reportar)) codigo = global.level_id
		exit
	}
	if (pausa_voto != 0)
	{
		if (online_logged_in() && string_lower(string(global.author)) == string_lower(global.online_user)) { snd3dw_play(snd_wrong, 0, false); exit }
		if (!online_logged_in())
		{
			snd3dw_play(snd_wrong, 0, false)
			scr_toast(1, tr("Inicia sesión en Niveles Mundiales", "Log in from Course World first", "Inicie sessão nos Níveis Mundiais", "Accedi dai Livelli Mondiali", "请先在世界关卡中登录"))
			exit
		}
		var _nuevo = (global.nm_voto == pausa_voto) ? 0 : pausa_voto
		if (global.nm_voto == 1) global.number_like = max(0, real(global.number_like) - 1)
		if (_nuevo == 1) global.number_like = real(global.number_like) + 1
		global.nm_voto = _nuevo
		snd3dw_play((_nuevo == 0) ? snd_back : snd_aceptar, 0, false)
		pausa_req = online_request("POST", "/api/levels/" + string(global.level_id) + "/vote", { vote: _nuevo })
	}
}

// Icono de la pausa para el multijugador: uno de los muñequitos del botón Multijugador de Niveles
// Mundiales (spr_nm_buttons_big, imagen 2), en blanco
function mp_icono_mj(_x, _y) {
	var _f = ["...WWWW...", ".WWW..WWW.", ".W......W.", "W........W", "W..W..W..W", "W........W", ".W......W.", ".WW....WW.", "..WW..WW..", "...W..W...", "..WW..WW.."]
	draw_set_colour(c_white)
	for (var r = 0; r < array_length(_f); r++)
		for (var c = 1; c <= 10; c++)
			if (string_char_at(_f[r], c) == "W") draw_rectangle(_x + c - 1, _y + r, _x + c - 1, _y + r, false)
}
// Título de la pausa en multijugador
function mp_titulo_pausa() {
	return global.mp_red ? tr("Multijugador en red", "Online Multiplayer", "Multijogador online", "Multigiocatore online", "联机多人")
		: tr("Multijugador local", "Local Multiplayer", "Multijogador local", "Multigiocatore locale", "本地多人")
}

// Dibujo del menú de pausa en red (Draw de obj_mj_control, que va por delante de todo)
function mp_pausa_dibujar() {
	if (!global.mp_red || global.mp_pausa <= 0 || instance_exists(obj_settings_panel)) exit
	var _c = view_get_camera(0), cx = camera_get_view_x(_c), cy = camera_get_view_y(_c)
	var x0 = cx + 239, y0 = cy
	draw_sprite_stretched(spr_expand_bg, 1, cx, cy, 239, 216)
	draw_sprite_stretched(spr_menu_pausa, 0, x0, y0, 145, 216)
	draw_sprite(spr_pausa_text, global.idioma, cx + 260, cy + 9)
	mp_icono_mj(cx + 6, cy + 10)
	draw_sprite(spr_pausa_icons, 2, cx + 14, cy + 65)
	draw_sprite(spr_pausaicons, 0, cx + 14, cy + 88)
	draw_sprite(spr_pausaicons, 1, cx + 14, cy + 103)
	draw_sprite(spr_pausaicons, 3, cx + 14, cy + 118)
	draw_sprite(spr_pausaicons, 3, cx + 14, cy + 133)
	draw_sprite(spr_pausaicons, 5, cx + 12, cy + 148)
	draw_sprite(spr_user_icon, 0, cx + 14, cy + 46)
	draw_sprite_stretched(spr_pausa_line, 0, cx + 7, cy + 22, 224, 1)
	draw_sprite_stretched(spr_pausa_line, 0, cx + 7, cy + 60, 224, 1)
	draw_sprite_stretched(spr_pausa_line, 0, cx + 7, cy + 80, 224, 1)
	draw_set_font(global.font_google)
	draw_set_colour(c_white)
	draw_set_halign(fa_left); draw_set_valign(fa_top)
	var _level = global.level_name
	if (string_width(string_hash_to_newline(_level)) > 205) _level = string_copy(_level, 0, 40) + "..."
	draw_text(cx + 22, cy + 8, string_hash_to_newline(mp_titulo_pausa()))
	draw_text(cx + 16, cy + 26, string_hash_to_newline(_level))
	draw_text(cx + 26, cy + 45, string_hash_to_newline(global.author))
	draw_text(cx + 26, cy + 85, string_hash_to_newline(global.number_like))
	draw_text(cx + 26, cy + 100, string_hash_to_newline(global.intentos))
	draw_text(cx + 26, cy + 114, string_hash_to_newline(global.tag1_pub))
	draw_text(cx + 26, cy + 129, string_hash_to_newline(global.tag2_pub))
	var _record = global.record
	if (string(_record) == "0") draw_text(cx + 26, cy + 145, "--")
	else draw_text(x0 - 195 - round(string_width(string_hash_to_newline(_record)) / 2), cy + 145, string_hash_to_newline(_record))
	var _cc = global.condiciones_count
	var _cnd = [scr_language(46), scr_language(47), scr_language(48), scr_language(49)]
	if (global.condiciones == 1 && global.condiciones_type != 0) texto_cabe(cx + 26, cy + 63, cond_texto(), 170)
	else draw_text(cx + 26, cy + 63, (_cc != 0 && _cc < 4) ? string_hash_to_newline(_cnd[_cc]) : "--")
	draw_sprite(spr_pausaicons, 7, cx + 12, cy + 194)
	draw_text(cx + 26, cy + 192, string_hash_to_newline((is_string(global.my1) && global.my1 != "") ? global.my1 : "--"))
	// Votos ¡Genial! / ¡Así No! (como en la pausa de Niveles Mundiales)
	var _sesion = online_logged_in() && string_lower(string(global.author)) != string_lower(global.online_user)
	var _txt = [scr_language(78), scr_language(79)]
	for (var v = 0; v < 2; v++)
	{
		var _voto = (v == 0) ? 1 : -1
		var _bx = cx + 281 + v * 60, _by = cy + 71
		var _elegido = (global.nm_voto == _voto)
		var _sc = (pausa_voto == _voto) ? 1.06 : 1
		var _fondo = !_sesion ? 3 : (_elegido ? ((v == 0) ? 1 : 2) : 0)
		draw_sprite_ext(spr_nm_likes_bg, _fondo, _bx, _by, _sc, _sc, 0, c_white, 1)
		var _cor = !_sesion ? 2 : (_elegido ? 1 : 0)
		draw_sprite_ext((v == 0) ? spr_nm_likes_heart : spr_nm_likes_brokenheart, _cor, _bx, _by - 7, _sc, _sc, 0, c_white, 1)
		draw_set_halign(fa_center); draw_set_valign(fa_middle)
		draw_set_colour(_elegido ? c_white : make_colour_rgb(89, 15, 16))
		draw_text(_bx, _by + 10, _txt[v])
		draw_set_halign(fa_left); draw_set_valign(fa_top)
	}
	// Botones (como obj_pausa_button): Continuar, Volver a empezar (en gris) y Salir
	var _bw = sprite_get_width(spr_bt_parent), _bh = sprite_get_height(spr_bt_parent)
	var _txb = [scr_language(152), scr_language(150), scr_language(161)]
	var _gris = make_colour_rgb(128, 128, 128)
	pausa_anim += 0.3
	draw_set_halign(fa_center)
	for (var k = 0; k < 3; k++)
	{
		var _bx = cx + MP_PAUSA_BX, _by = cy + MP_PAUSA_BY + k * 26
		var _pul = (k == 2 && pausa_pulsado > 0)
		draw_sprite_ext((k == 0) ? spr_bt_parent_white : spr_bt_parent, _pul ? 1 : 0, _bx, _by, 1, 1, 0, (k == 1) ? _gris : c_white, 1)
		draw_set_colour((k == 1) ? _gris : (_pul ? c_white : make_colour_rgb(89, 15, 16)))
		draw_text(_bx + _bw / 2, _by + 3, string_hash_to_newline(_txb[k]))
		if (pausa_hover == k + 1) mp_pausa_esquinas(_bx, _by, _bw, _bh - 1)
	}
	draw_set_halign(fa_left)
	// Reportar y ajustes
	draw_sprite(spr_nm_button_report, 0, cx + 329, cy + 183)
	if (pausa_rep) mp_pausa_esquinas(cx + 329, cy + 183, 21, 20)
	draw_sprite(spr_settings_button_about, 2, cx + 352, cy + 183)
	if (pausa_aj) mp_pausa_esquinas(cx + 352, cy + 183, sprite_get_width(spr_settings_button_about), sprite_get_height(spr_settings_button_about) - 2)
	draw_set_colour(c_white)
}
function mp_pausa_esquinas(_x, _y, _w, _h) {
	esquina_hover(spr_nm_buttons_hover, pausa_anim, _x, _y, 1, 1, 0, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, pausa_anim, _x + _w, _y, 1, 1, 270, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, pausa_anim, _x, _y + _h, 1, 1, 90, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, pausa_anim, _x + _w, _y + _h, 1, 1, 180, c_white, 1)
}

// Multijugador: el botón P, el POW y los power-ups colocados en el nivel vuelven a salir en su
// sitio unos segundos después de gastarlos (si no, el primero que los coge deja a los demás sin
// ellos). Se apuntan al empezar el nivel; solo cuentan como gastados si no existen estando cerca
// de algún Mario (lejos pueden estar solo desactivados)
#macro MJ_REPONER_T 5000
function mj_reponible(_o) {
	if (_o == obj_pswitch || _o == obj_block_pow_hold) return true
	if (!object_is_ancestor(_o, obj_powerupparent)) return false
	return string_pos("coin", object_get_name(_o)) == 0
}
function mj_reponer_iniciar() {
	reponer = []
	reponer_vistos = {}
	reponer_cuenta = 0
	// Lo que se cree a partir de ahora (lo que sale de los bloques...) tiene un id mayor y no cuenta
	var _d = instance_create_depth(-1000, -1000, 0, obj_smoke)
	reponer_tope = real(_d)
	instance_destroy(_d)
	mj_reponer_buscar()
}
// Los que están lejos al empezar están desactivados: se apuntan cuando se activan
function mj_reponer_buscar() {
	with (all)
		if (real(id) < other.reponer_tope && mj_reponible(object_index) && !variable_struct_exists(other.reponer_vistos, string(real(id))))
		{
			other.reponer_vistos[$ string(real(id))] = true
			array_push(other.reponer, { id: id, o: object_index, x: x, y: y, xs: image_xscale,
				wings: variable_instance_exists(id, "wings") ? wings : 0,
				elem: (object_index == obj_pswitch) ? elem : 0, t: 0 })
		}
}
function mj_reponer_paso() {
	reponer_cuenta++
	if (reponer_cuenta mod 30 == 0) mj_reponer_buscar()
	for (var i = 0; i < array_length(reponer); i++)
	{
		var _r = reponer[i]
		if (instance_exists(_r.id)) { _r.t = 0; continue }
		var _cerca = false
		with (obj_mario) if (abs(x - _r.x) < 280) _cerca = true
		if (!_cerca && _r.t == 0) continue
		if (_r.t == 0) { _r.t = current_time + MJ_REPONER_T; continue }
		if (current_time < _r.t) continue
		// Sin nadie encima ni el botón P aún pulsado
		if (collision_rectangle(_r.x - 8, _r.y - 8, _r.x + 24, _r.y + 24, obj_mario, false, false)) continue
		if (_r.o == obj_pswitch && instance_exists(obj_pswitch_press)) continue
		var _n = instance_create(_r.x, _r.y, _r.o)
		_n.image_xscale = _r.xs
		if (_r.o == obj_pswitch) _n.elem = _r.elem
		if (variable_instance_exists(_n, "wings")) _n.wings = _r.wings
		instance_create(_r.x + 8, _r.y + 8, obj_smoke)
		_r.id = _n
		_r.t = 0
	}
}

// Solo en las pruebas: cómo choca y cómo sortea cada motor (se compara con lo mismo en la web)
function mp_sonda() {
	random_set_seed(12345); var _t = "S azar"
	for (var i = 0; i < 8; i++) _t += " " + string_format(random(1), 0, 8)
	for (var i = 0; i < 8; i++) _t += " " + string(irandom(99))
	for (var i = 0; i < 8; i++) _t += " " + string(choose(1, 2, 3))
	for (var i = 0; i < 8; i++) _t += " " + string_format(random_range(-3, 5), 0, 6)
	for (var i = 0; i < 8; i++) _t += " " + string(irandom_range(10, 30))
	show_debug_message(_t)
	var _s = instance_create_depth(1000, 1000, 0, obj_solid)
	_s.sprite_index = spr_square; _s.mask_index = spr_square
	for (var p = 0; p < 2; p++) for (var k = 0; k < 4; k++)
	{
		_t = "S rect" + string(p) + " " + string(k) + " bb " + string(_s.bbox_left) + "," + string(_s.bbox_right) + "," + string(_s.bbox_top) + "," + string(_s.bbox_bottom) + " "
		for (var d = -12; d <= 12; d++)
		{
			var _d = d / 4, _r = 0
			if (k == 0) _r = collision_rectangle(_s.bbox_left - 5 + _d, 1002, _s.bbox_left + _d, 1006, obj_solid, p, 0)
			if (k == 1) _r = collision_rectangle(_s.bbox_right + _d, 1002, _s.bbox_right + 5 + _d, 1006, obj_solid, p, 0)
			if (k == 2) _r = collision_rectangle(1002, _s.bbox_top - 5 + _d, 1006, _s.bbox_top + _d, obj_solid, p, 0)
			if (k == 3) _r = collision_rectangle(1002, _s.bbox_bottom + _d, 1006, _s.bbox_bottom + 5 + _d, obj_solid, p, 0)
			_t += (_r != noone) ? "1" : "0"
		}
		show_debug_message(_t)
	}
	for (var p = 0; p < 2; p++) for (var k = 0; k < 4; k++)
	{
		_t = "S punto" + string(p) + " " + string(k) + " "
		for (var d = -12; d <= 12; d++)
		{
			var _d = d / 4, _r = 0
			if (k == 0) _r = collision_point(_s.bbox_left + _d, 1004, obj_solid, p, 0)
			if (k == 1) _r = collision_point(_s.bbox_right + _d, 1004, obj_solid, p, 0)
			if (k == 2) _r = collision_line(1002, _s.bbox_top + _d, 1006, _s.bbox_top + _d, obj_solid, p, 0)
			if (k == 3) _r = collision_line(1002, _s.bbox_bottom + _d, 1006, _s.bbox_bottom + _d, obj_solid, p, 0)
			_t += (_r != noone) ? "1" : "0"
		}
		show_debug_message(_t)
	}
	var _o = instance_create_depth(0, 0, 0, obj_solid); _o.sprite_index = spr_mario_small_idle; _o.mask_index = -1
	for (var k = 0; k < 4; k++)
	{
		_t = "S sitio " + string(k) + " "
		for (var d = -80; d <= 80; d++)
		{
			var _d = d / 4
			with (_o) _t += place_meeting((k < 2) ? 1000 + ((k == 0) ? -8 : 24) + _d : 1008.25 * 1, (k < 2) ? 985 : 1000 + ((k == 2) ? -32 : 0) + _d, _s) ? "1" : "0"
		}
		show_debug_message(_t)
	}
	_t = "S cajas"
	for (var d = 0; d < 8; d++) { _o.x = 1000 + d / 8; _o.y = 900 - d / 8; _t += " " + string(_o.bbox_left) + "," + string(_o.bbox_right) + "," + string(_o.bbox_top) + "," + string(_o.bbox_bottom) }
	show_debug_message(_t)
	instance_destroy(_o); instance_destroy(_s)
}
