// Tuberías con enemigos dentro (como en SMM2): en el editor se arrastra un enemigo (o un objeto)
// encima de una tubería y, al soltarlo, se mete dentro. Al jugar, la tubería lo va soltando cada
// cierto tiempo (como mucho 3 a la vez) mientras su salida no esté tapada.

#macro TUB_CADA 150      // pasos entre uno y otro
#macro TUB_PRIMERO 60    // pasos hasta el primero
#macro TUB_MAX 3         // cuántos puede haber fuera a la vez
#macro TUB_SALIR 24      // pasos que tarda en salir

// Qué objeto del juego sale de cada uno del editor, y su desplazamiento (como en scr_edit_to_play)
function tuberia_juego(_res) {
	switch (_res)
	{
		case "obj_ninji_res": if (global.apariencia == 3) return [obj_NSMBU_ninji, 5, 7]; return [obj_ninji, 0, 0]
		case "obj_goomba_res": return [obj_galoomba, 8, 0]
		case "obj_goomba_b_res": return [obj_galoomba_b, 8, 0]
		case "obj_goombrat_res": return [obj_galoomba2, 8, 0]
		case "obj_goombrat_b_res": return [obj_galoomba2_b, 8, 0]
		case "obj_waddlewing_res": return [obj_waddlewing, 8, 0]
		case "obj_koopa_res": return [obj_koopa, 8, 0]
		case "obj_koopa_b_res": return [obj_koopa_b, 16, 16]
		case "obj_koopa_red_res": return [obj_koopa_red, 8, 0]
		case "obj_koopa_red_b_res": return [obj_koopa_red_b, 16, 16]
		case "obj_buzzybeetle_res": return [obj_buzzybeetle, 8, 0]
		case "obj_buzzybeetle_b_res": return [obj_buzzybeetle_b, 16, 16]
		case "obj_spiny_res": return [obj_spiny, 8, 0]
		case "obj_spiketop_res": return [obj_spiketop, 8, 0]
		case "obj_pezhueso_res": return [obj_pezhueso, 8, 0]
		case "obj_pyonchu_res": return [obj_pyonchu, 8, 0]
		case "obj_bobomb_res": return [obj_bobomb, 8, 0]
		case "obj_bobomb_ready_res": return [obj_bobomb_ready, 8, 0]
		case "obj_bonybeetle_res": return [obj_bonybeetle, 8, 0]
		case "obj_bonybeetle_b_res": return [obj_bonybeetle_b, 16, 16]
		case "obj_drybones_res": return [obj_drybones, 8, 0]
		case "obj_monty_res": return [obj_monty_chase, 8, 0]
		case "obj_cheepcheep_res": return [obj_cheepcheep, 8, 0]
		case "obj_cheepcheep2_res": return [obj_cheepcheep2, 8, 0]
		case "obj_hammerbro_res": return [obj_hammerbro, 8, 0]
		case "obj_boomerangbro_res": return [obj_boomerangbro, 8, 0]
		case "obj_firebro_res": return [obj_firebro, 8, 0]
		case "obj_icebro_res": return [obj_icebro, 8, 0]
		case "obj_sledgebro_res": return [obj_sledgebro, 8, 0]
		case "obj_blooper_res": return [obj_blooper, 8, 0]
		case "obj_rocangrejo_res": return [obj_rocangrejo, 8, 0]
		case "obj_floruga_res": return [obj_floruga, 8, 0]
		case "obj_mechakoopa_res": return [obj_mechakoopa, 8, 0]
		case "obj_spike_res": return [obj_spike, 8, 0]
		case "obj_shell_drybones_res": return [obj_shell_drybones, 8, 0]
		case "obj_buzzy_shell_res": return [obj_shell_empty, 8, 0]
		case "obj_spiny_shell_res": return [obj_spiny_empty, 8, 0]
		case "obj_mushroom_res": return [obj_mushroom, 0, 0]
		case "obj_SMB2_mushroom_res": return [obj_SMB2_mushroom, 0, 0]
		case "obj_1up_res": return [obj_1up, 0, 0]
		case "obj_star_res": return [obj_star, 0, 0]
		case "obj_coin_res": return [obj_coin, 0, 0]
		case "obj_key_res": return [obj_key, 0, 0]
		case "obj_keyflip_res": return [obj_keyflip, 0, 0]
		case "obj_spring_res": return [obj_spring, 0, 0]
		case "obj_pswitch_res": return [obj_pswitch, 0, 0]
	}
	return undefined
}

// Casilla (16x16) por la que sale y hacia dónde: [x, y, dx, dy] (en el contexto de la tubería; vale
// para la del editor y la del juego)
function tuberia_salida() {
	switch (direct_t)
	{
		case 1: return [x + 32 + size * 16, y + 16, 1, 0]
		case 2: return [x + 8, y + 32 + size * 16, 0, 1]
		case 3: return [x - 16, y + 16, -1, 0]
	}
	return [x + 8, y - 16, 0, -1]
}

// Editor, al soltar un objeto (obj_parent_resource Alarm 0): si está encima de una tubería normal y
// puede ir dentro, se mete. Devuelve true si se ha metido (y ya no existe)
function tuberia_meter() {
	if (object_index == obj_tuberia_res || is_undefined(tuberia_juego(object_get_name(object_index)))) return false
	var _t = collision_rectangle(x + 4, y + 4, x + 11, y + 11, obj_tuberia_res, false, true)
	if (_t == noone || _t.warp != 0 || _t.plant != 0) return false
	_t.enemigo = object_get_name(object_index)
	snd3dw_stop(scr_snd_pipes()); snd3dw_play(scr_snd_pipes(), 0, false)
	with (instance_create(_t.x - 8, _t.y - 8, obj_smoke))
	{
		sprite_index = spr_effect_transform
		image_speed = 0.3
	}
	instance_destroy()
	return true
}

// Editor (obj_tuberia_res Draw): lo que lleva dentro, asomando por la salida
function tuberia_dibujar_editor() {
	if (enemigo == "") exit
	var _o = asset_get_index(enemigo)
	if (_o < 0) exit
	var _s = object_get_sprite(_o)
	if (_s < 0) exit
	var _p = tuberia_salida()
	var _dx = x_draw - x, _dy = y_draw - y
	var _cx = _p[0] + 8 + _dx, _cy = _p[1] + 8 + _dy
	// Los objetos del editor tienen un fotograma por estilo (SMB, SMB3, SMW, NSMBU)
	var _f = (sprite_get_number(_s) > global.apariencia) ? global.apariencia : 0
	draw_sprite_ext(_s, _f, _cx - sprite_get_width(_s) / 2 + sprite_get_xoffset(_s), _cy - sprite_get_height(_s) / 2 + sprite_get_yoffset(_s), 1, 1, 0, c_white, 0.75 * m_alpha)
}

// Juego (obj_tuberia Step): va soltando lo que lleva dentro
function tuberia_paso() {
	if (enemigo == "") exit
	var _j = tuberia_juego(enemigo)
	if (is_undefined(_j)) exit
	// Saliendo
	if (sale >= 0)
	{
		sale++
		if (sale >= TUB_SALIR)
		{
			sale = -1
			var _p = tuberia_salida()
			var _i = instance_create(_p[0] + _j[1], _p[1] + _j[2], _j[0])
			// Sale mirando hacia el jugador (por una tubería de lado, hacia fuera)
			if (variable_instance_exists(_i, "direct")) _i.direct = tub_dir
			array_push(fuera, _i)
		}
		exit
	}
	// Solo cuando hay un jugador cerca (en red cuenta cualquiera: así va igual en todos)
	var _cerca = false, _tx = x
	with (obj_mario) if (abs(x - _tx) < 320) { _cerca = true; break }
	if (!_cerca) exit
	tub_t++
	if (tub_t < ((tub_primero) ? TUB_PRIMERO : TUB_CADA)) exit
	// Cuántos de los suyos siguen por ahí
	for (var i = array_length(fuera) - 1; i >= 0; i--) if (!instance_exists(fuera[i])) array_delete(fuera, i, 1)
	if (array_length(fuera) >= TUB_MAX) exit
	// Salida tapada (un bloque, o algo parado delante): espera
	var _p = tuberia_salida()
	var _x1 = _p[0] + 1, _y1 = _p[1] + 1, _x2 = _p[0] + 14, _y2 = _p[1] + 14
	if (collision_rectangle(_x1, _y1, _x2, _y2, obj_solid, false, true) || collision_rectangle(_x1, _y1, _x2, _y2, obj_physicssolid, false, true)
		|| collision_rectangle(_x1, _y1, _x2, _y2, obj_enemyparent, false, true)) exit
	tub_t = 0
	tub_primero = false
	sale = 0
	// El sprite del que sale es el que elige el propio enemigo según el estilo: se crea uno un
	// momento para verlo y se quita sin su evento de destrucción
	if (tub_spr < 0)
	{
		var _tmp = instance_create(-1000, -1000, _j[0])
		tub_spr = _tmp.sprite_index
		instance_destroy(_tmp, false)
	}
	// Hacia dónde mirará: el jugador más cercano (igual en todos los navegadores en red)
	if (_p[2] != 0) tub_dir = _p[2]
	else
	{
		var _sx = _p[0] + 8, _mejor = 100000
		tub_dir = -1
		with (obj_mario) if (abs(x - _sx) < _mejor) { _mejor = abs(x - _sx); other.tub_dir = (x > _sx) ? 1 : -1 }
	}
}

// Juego (obj_tuberia Draw, antes de la tubería, para que esta lo tape): el que está saliendo
function tuberia_dibujar_juego() {
	if (enemigo == "" || sale < 0) exit
	var _j = tuberia_juego(enemigo)
	if (is_undefined(_j)) exit
	var _s = tub_spr
	if (_s < 0) exit
	var _p = tuberia_salida()
	var _f = 16 * (1 - sale / TUB_SALIR)
	var _esc = tub_dir
	draw_sprite_ext(_s, 0, _p[0] + _j[1] - _p[2] * _f, _p[1] + _j[2] - _p[3] * _f, _esc, 1, 0, c_white, 1)
}

// --- Camino de bloques ---
// Una tubería con una hilera de bloques de 2 de ancho saliendo de su parte de atrás es una tubería larga:
// se entra por ella y se recorre la hilera por dentro. Si acaba en la parte de atrás de otra tubería se sale
// por ella; si no, se choca y se vuelve; y si por el camino hay pinchos, muere.
// Los niveles guardan "camino" en la tubería: en los de antes, una tubería sobre bloques sigue siendo normal.
#macro CAMINO_VEL 4
#macro CAMINO_MIN 4   // casillas de recorrido (si no llega a otra tubería)

function camino_llave(_cx, _cy) { return (_cx + 50) * 10000 + _cy + 50 }

// Casillas de 16x16 ocupadas del editor: 1 bloque, 2 pinchos, 3 suelo
function camino_mapa() {
	if (!variable_global_exists("caminos_ds"))
	{
		global.caminos_ds = ds_map_create()
		global.caminos_t = -1
	}
	if (global.caminos_t >= 0 && current_time - global.caminos_t < 300 && current_time >= global.caminos_t) return global.caminos_ds
	global.caminos_t = current_time
	// En el editor lo que no se ve está desactivado: se activa para verlo entero (el gestor lo vuelve a dormir)
	if (instance_exists(obj_levelmanager) && obj_levelmanager.editor == 1) instance_activate_object(obj_parent_save)
	global.caminos_tubos = camino_tubos()
	var _m = global.caminos_ds
	ds_map_clear(_m)
	// objeto, tamaño en casillas, origen, tipo
	var _l = [[obj_rock_res, 1, 0, 1], [obj_block_res, 1, 0, 1], [obj_block_gold_res, 1, 0, 1], [obj_qblock_res, 1, 0, 1], [obj_ice_res, 1, 0, 1], [obj_noteblock_res, 1, 0, 1], [obj_noteblock_s_res, 1, 0, 1], [obj_musicblock_res, 1, 0, 1], [obj_onoffblock_res, 1, 0, 1], [obj_onoffblock2_res, 1, 0, 1], [obj_pblock_res, 1, 0, 1], [obj_pblock2_res, 1, 0, 1], [obj_base_res, 2, 0, 1], [obj_pipebase_res, 2, 0, 1], [obj_pinchos_res, 1, 0, 2], [obj_muncher_res, 1, 0, 2], [obj_spike_ball_res, 1, 8, 2], [obj_muncher_b_res, 2, 16, 2]]
	for (var i = 0; i < array_length(_l); i++)
	{
		var _d = _l[i]
		var _n = _d[1], _o = _d[2], _t = _d[3]
		with (_d[0])
		{
			if (drag == 1) continue
			var _cx = round((x - _o) / 16), _cy = round((y - _o) / 16)
			for (var a = 0; a < _n; a++)
				for (var b = 0; b < _n; b++)
					ds_map_set(_m, camino_llave(_cx + a, _cy + b), _t)
		}
	}
	with (obj_ground)
	{
		if (drag == 1 || rampa != 0) continue
		ds_map_set(_m, camino_llave(round(x / 16), round(y / 16)), 3)
	}
	return _m
}
// (dx, dy): hacia dónde se aleja de la tubería. El suelo normal no es un camino aunque tenga una tubería encima: solo
// si justo detrás de ella es una columna (o fila) suelta de 2 de ancho
function camino_suelo_ok(_m, _cx, _cy, _dx, _dy) {
	var _hay = false
	for (var a = 0; a < 2; a++)
		for (var b = 0; b < 2; b++)
			if (camino_casilla(_m, _cx + a, _cy + b) == 3) _hay = true
	if (!_hay) return true
	if (_dy != 0)
	{
		var _f = (_dy > 0) ? _cy : _cy + 1
		return camino_casilla(_m, _cx - 1, _f) == 0 && camino_casilla(_m, _cx + 2, _f) == 0
	}
	var _c = (_dx > 0) ? _cx : _cx + 1
	return camino_casilla(_m, _c, _cy - 1) == 0 && camino_casilla(_m, _c, _cy + 2) == 0
}
function camino_casilla(_m, _cx, _cy) {
	var _v = ds_map_find_value(_m, camino_llave(_cx, _cy))
	if (is_undefined(_v)) return 0
	return _v
}
// El hueco de 2x2 está lleno (0 no, 1 bloques, 2 con pinchos); en una masa de 3x3 ya no es una hilera
function camino_hueco(_m, _cx, _cy) {
	var _t = 1
	for (var a = 0; a < 2; a++)
		for (var b = 0; b < 2; b++)
		{
			var _v = camino_casilla(_m, _cx + a, _cy + b)
			if (_v == 0) return 0
			if (_v == 2) _t = 2
		}
	for (var c = -1; c < 1; c++)
		for (var d = -1; d < 1; d++)
		{
			var _lleno = true
			for (var a = 0; a < 3 && _lleno; a++)
				for (var b = 0; b < 3 && _lleno; b++)
					if (camino_casilla(_m, _cx + c + a, _cy + d + b) == 0) _lleno = false
			if (_lleno) return 0
		}
	return _t
}
// (self = obj_tuberia_res) primer hueco detrás de la tubería: [cx, cy, dx, dy]
function camino_detras() {
	var _cx = round(x / 16), _cy = round(y / 16)
	if (direct_t == 0) return [_cx, _cy + 2 + size, 0, 1]
	if (direct_t == 1) return [_cx - 2, _cy, -1, 0]
	if (direct_t == 2) return [_cx, _cy - 2, 0, -1]
	return [_cx + 2 + size, _cy, 1, 0]
}
// ¿Se puede estar en ese hueco? (0 no, 1 bloques, 2 pinchos). Jugando, los bloques se pueden haber roto o
// convertido en monedas (interruptor P): ahí ya no hay camino
function camino_hay(_m, _cx, _cy, _real) {
	var _h = camino_hueco(_m, _cx, _cy)
	if (_h == 1 && _real && !camino_entero(_cx * 16, _cy * 16)) return 0
	return _h
}
// ¿Siguen siendo macizas las 4 casillas?
function camino_entero(_x, _y) {
	instance_activate_region(_x, _y, 32, 32, true)   // el del otro extremo de un tubo largo está fuera de la pantalla: dormido
	for (var a = 0; a < 2; a++)
		for (var b = 0; b < 2; b++)
		{
			var _px = _x + a * 16 + 8, _py = _y + b * 16 + 8
			if (camino_casilla(global.caminos_ds, round(_x / 16) + a, round(_y / 16) + b) == 3) continue   // el suelo no se rompe
			if (!collision_point(_px, _py, obj_solid, false, true) && !collision_point(_px, _py, obj_physicssolid, false, true)) return false
		}
	return true
}

// (self = obj_tuberia_res u obj_tuberia) hueco que queda justo delante de la boca: [cx, cy]
function camino_delante() {
	var _cx = round(x / 16), _cy = round(y / 16)
	if (direct_t == 0) return [_cx, _cy - 2]
	if (direct_t == 1) return [_cx + 2 + size, _cy]
	if (direct_t == 2) return [_cx, _cy + 2 + size]
	return [_cx - 2, _cy]
}
// (self = obj_tuberia_res u obj_tuberia) ¿la boca da justo a un bloque de metal? Entonces no se ve: el tubo se pega
// al bloque, que hace de codo, y el recorrido sigue por él. En 3D World ese bloque es una caja que se rompe: no cuenta
function tubo_pegado() {
	if (enemigo != "" || (warp != 0 && warp != 5)) return false
	if (global.apariencia == 3 && global.estilo_3dw == 1) return false
	var _ed = (object_index == obj_tuberia_res)
	if (_ed && (plant == 1 || drag == 1)) return false
	var _p = camino_delante()
	var _b = collision_point(_p[0] * 16 + 16, _p[1] * 16 + 16, _ed ? obj_pipebase_res : obj_pipebase, false, true)
	if (_b == noone) return false
	if (_ed && _b.drag == 1) return false
	return (round(_b.x / 16) == _p[0] && round(_b.y / 16) == _p[1])
}
// La boca de un tubo pegado, con dos trozos de tubo liso (mismas medidas que el dibujo de la boca)
function tubo_boca_lisa(_s, _k, _x, _y, _ex, _ey, _rot, _c, _a) {
	var _dx = 0, _dy = 0
	if (direct_t == 0) _dy = -16
	if (direct_t == 1) _dx = 16
	if (direct_t == 2) _dy = 16
	if (direct_t == 3) _dx = -16
	draw_sprite_ext(_s, _k, _x, _y, _ex, _ey, _rot, _c, _a)
	draw_sprite_ext(_s, _k, _x + _dx, _y + _dy, _ex, _ey, _rot, _c, _a)
}

// Tuberías normales del nivel: [cx, cy, dx, dy, x, y, dirección, id, pegado, cx de delante, cy de delante] (hueco de
// detrás, hacia dónde se va al entrar por ella, y por dónde se sale; si está pegada a un bloque, el hueco del bloque)
function camino_tubos() {
	var _l = []
	with (obj_tuberia_res)
	{
		if (drag == 1 || warp != 0 || plant == 1 || enemigo != "") continue
		var _q = camino_detras()
		var _sx = x + 16, _sy = y
		if (direct_t == 1) _sx += size * 16
		if (direct_t == 2) _sy += 16 + size * 16
		var _w = camino_delante()
		array_push(_l, [_q[0], _q[1], _q[2], _q[3], _sx, _sy, direct_t, id, tubo_pegado(), _w[0], _w[1]])
	}
	return _l
}

// Hacia dónde se puede seguir desde un hueco, yendo hacia (dx, dy): lista de [cx, cy, dx, dy, tipo, tubería]
// (tipo 1 bloques, 2 pinchos, 3 tubería). Si salen varias, es un cruce y elige el jugador
function camino_opciones(_m, _tubos, _cx, _cy, _dx, _dy, _real) {
	var _r = []
	for (var i = 0; i < array_length(_tubos); i++)
	{
		var _t = _tubos[i]
		// Tubo pegado a un bloque: se entra por la boca y se sigue por lo que tenga detrás
		if (_t[8] && _t[9] == _cx && _t[10] == _cy && !(_t[2] == -_dx && _t[3] == -_dy))
		{
			var _hd = camino_hay(_m, _t[0], _t[1], _real)
			if (_hd != 0) array_push(_r, [_t[0], _t[1], _t[2], _t[3], _hd, -1])
			continue
		}
		if (_t[0] != _cx || _t[1] != _cy) continue
		if (_t[2] == _dx && _t[3] == _dy) continue   // (es por donde se viene)
		if (_t[8])   // y al revés: no se sale por él, se sigue por el bloque que tiene en la boca
		{
			var _hb = camino_hay(_m, _t[9], _t[10], _real)
			if (_hb != 0) array_push(_r, [_t[9], _t[10], -_t[2], -_t[3], _hb, -1])
			continue
		}
		if (!camino_suelo_ok(_m, _cx, _cy, _t[2], _t[3])) continue
		array_push(_r, [_cx, _cy, -_t[2], -_t[3], 3, i])
	}
	// Recto y a los lados; un saliente de una sola casilla no es un camino
	var _lx = -_dy, _ly = _dx
	var _d = [[_dx, _dy], [_lx, _ly], [-_lx, -_ly]]
	var _corto = undefined
	for (var i = 0; i < 3; i++)
	{
		var _e = _d[i]
		var _nx = _cx + _e[0], _ny = _cy + _e[1]
		var _h = camino_hay(_m, _nx, _ny, _real)
		if (_h == 0) continue
		var _o = [_nx, _ny, _e[0], _e[1], _h, -1]
		if ((i > 0 || array_length(_r) > 0) && _h == 1 && camino_hay(_m, _nx + _e[0], _ny + _e[1], _real) == 0)
		{
			if (_corto == undefined) _corto = _o
			continue
		}
		array_push(_r, _o)
	}
	if (array_length(_r) > 0) return _r
	// En escalera
	for (var i = 1; i < 3; i++)
	{
		var _e2 = _d[i]
		var _ex = _cx + _dx + _e2[0], _ey = _cy + _dy + _e2[1]
		var _h2 = camino_hay(_m, _ex, _ey, _real)
		if (_h2 == 0) continue
		array_push(_r, [_ex, _ey, _dx, _dy, _h2, -1])
		return _r
	}
	if (_corto != undefined) array_push(_r, _corto)
	return _r
}

// (self = obj_tuberia_res) ¿lleva a algún sitio? A otra tubería, o a un recorrido un poco largo
function tubo_tiene_camino() {
	if (warp != 0 || plant == 1 || enemigo != "") return false
	if (tubo_pegado()) return false   // es un tramo de en medio: no se entra por él
	var _d = camino_detras()
	// (sin nada detrás no hace falta mirar el nivel)
	if (!collision_rectangle(_d[0] * 16 + 4, _d[1] * 16 + 4, _d[0] * 16 + 27, _d[1] * 16 + 27, obj_parent_resource, false, true)) return false
	var _m = camino_mapa()
	if (camino_hueco(_m, _d[0], _d[1]) == 0 || !camino_suelo_ok(_m, _d[0], _d[1], _d[2], _d[3])) return false
	var _tubos = global.caminos_tubos
	var _cola = [[_d[0], _d[1], _d[2], _d[3], 1]]
	var _visto = ds_map_create()
	ds_map_set(_visto, camino_llave(_d[0], _d[1]), 1)
	// Si nada más entrar hay que torcer puede ser una plataforma: solo cuenta si lleva a otra tubería
	var _recto = (camino_hueco(_m, _d[0] + _d[2], _d[1] + _d[3]) != 0 && camino_casilla(_m, _d[0], _d[1]) != 3)   // (de suelo, tampoco)
	var _si = false
	for (var k = 0; k < array_length(_cola) && !_si; k++)
	{
		var _c = _cola[k]
		if (_c[4] == 2) continue
		var _op = camino_opciones(_m, _tubos, _c[0], _c[1], _c[2], _c[3], false)
		for (var i = 0; i < array_length(_op); i++)
		{
			var _o = _op[i]
			if (_o[4] == 3)
			{
				var _t = _tubos[_o[5]]
				if (_t[7] != id) _si = true
				continue
			}
			var _k = camino_llave(_o[0], _o[1])
			if (ds_map_exists(_visto, _k)) continue
			ds_map_set(_visto, _k, 1)
			array_push(_cola, _o)
		}
		if (_recto && array_length(_cola) > CAMINO_MIN) _si = true
	}
	ds_map_destroy(_visto)
	return _si
}

// (self = obj_tuberia_res) botón rojo de la ventana: qué hay que hacer para que la tubería siga por los bloques
function tubo_camino_ayuda() {
	var _t = tr("Pon detrás de la tubería una fila de bloques de 2 de ancho.\nSi llega hasta otra tubería, Mario saldrá por ella.", "Place a path of blocks, 2 wide, behind the pipe.\nIf it reaches another pipe, Mario will come out of it.", "Coloque atrás do cano uma fila de blocos com 2 de largura.\nSe chegar a outro cano, o Mario sairá por ele.", "Metti dietro il tubo una fila di blocchi larga 2.\nSe arriva a un altro tubo, Mario uscirà da lì.", "在水管后面放置宽2格的砖块路径。\n如果通到另一根水管，马力欧会从那里出来。")
	if (tubo_tiene_camino()) _t = tr("¡Ya está activado en esta tubería!\nMario irá por dentro de los bloques.", "It's already active on this pipe!\nMario will travel inside the blocks.", "Já está ativado neste cano!\nO Mario irá por dentro dos blocos.", "È già attivo in questo tubo!\nMario passerà dentro i blocchi.", "这根水管已经启用！\n马力欧会在砖块里前进。")
	else if (warp != 0) _t = tr("Esta tubería ya lleva a otro sitio.\nUsa una normal, sin flecha azul ni verde.", "This pipe already leads somewhere else.\nUse a normal one, with no blue or green arrow.", "Este cano já leva a outro lugar.\nUse um normal, sem seta azul nem verde.", "Questo tubo porta già altrove.\nUsane uno normale, senza freccia blu o verde.", "这根水管已通往别处。\n请使用没有蓝色或绿色箭头的普通水管。")
	else if (plant == 1 || enemigo != "") _t = tr("Esta tubería lleva algo dentro.\nUsa una vacía.", "There's something inside this pipe.\nUse an empty one.", "Este cano tem algo dentro.\nUse um vazio.", "C'è qualcosa dentro questo tubo.\nUsane uno vuoto.", "这根水管里有东西。\n请使用空的水管。")
	with (obj_zona_boton)
	{
		cartel = _t
		cartel_t = 600
	}
}

// (self = obj_tuberia recién creada) por dónde se empieza y las demás tuberías
function tubo_camino_poner(_res) {
	if (_res.warp != 0 || (room != rm_editor && !_res.camino)) exit
	var _hay = false, _d = undefined
	with (_res)
	{
		_hay = tubo_tiene_camino()
		_d = camino_detras()
	}
	if (!_hay) exit
	warp = 5
	camino = {ini : _d, tubos : camino_tubos()}
	w_direct = _res.direct_t
	w_posx = _res.x + 16
	w_posy = _res.y
}

// (self = obj_tuberia) el jugador ya ha entrado: empieza el recorrido
function tubo_camino_empezar() {
	var _v = camino
	var _p = _v.ini
	with (instance_create(m_posx, m_posy, obj_player_warp))
	{
		camino = _v.tubos
		cam_x = _p[0]
		cam_y = _p[1]
		cam_dx = _p[2]
		cam_dy = _p[3]
		cam_tipo = 1
		cam_primero = true
		cam_op = undefined   // parado en un cruce: entre qué se elige
		cam_t = 0
		camino_para = 0
		canmove = 0
		speed = 0
		cam_sale = undefined   // hacia la boca del tubo de salida: [x, y, dirección]
		x = other.m_posx   // (desde la boca: si no, la cámara daba un salto hasta el final del tubo)
		y = other.m_posy
		xprevious = x
		yprevious = y
		prof = depth
		visible = false   // va por dentro: no se le ve hasta que sale
		holding = other.holding
		helmet = other.helmet
		myitem = global.warp_item
		w_posx = other.m_posx
		w_posy = other.m_posy
		w_direct = other.direct_t
		tuberia_mj_sale(other)
	}
	if instance_exists(obj_autoscroll) obj_autoscroll.hspeed = 0
}

// (self = obj_player_warp) un paso del recorrido
function tubo_camino_paso() {
	speed = 0
	yview = y + 32
	if instance_exists(obj_autoscroll) obj_autoscroll.x = clamp(x, 192, max(192, room_width - 192))
	if (camino_para > 0) { camino_para--; exit }
	if (is_array(cam_sale))   // por dentro del tubo de salida, hasta su boca
	{
		x += clamp(cam_sale[0] - x, -CAMINO_VEL, CAMINO_VEL)
		y += clamp(cam_sale[1] - y, -CAMINO_VEL, CAMINO_VEL)
		yview = y + 32
		if (x == cam_sale[0] && y == cam_sale[1]) tubo_camino_salir(cam_sale[0], cam_sale[1], cam_sale[2])
		exit
	}
	var _ddx = (cam_x + 1) * 16 - x, _ddy = cam_y * 16 - y
	if (_ddx != 0 || _ddy != 0)
	{
		x += clamp(_ddx, -CAMINO_VEL, CAMINO_VEL)
		y += clamp(_ddy, -CAMINO_VEL, CAMINO_VEL)
		if (_ddy != 0) direction = (_ddy > 0) ? 270 : 90
		else
		{
			direction = (_ddx > 0) ? 0 : 180
			direct = sign(_ddx)
		}
		if (x != (cam_x + 1) * 16 || y != cam_y * 16) exit
	}
	if (cam_tipo == 2)   // pinchos
	{
		instance_create(x, y, obj_deadmario)
		instance_destroy()
		exit
	}
	var _m = global.caminos_ds
	var _op = []
	if (!cam_primero || camino_hay(_m, cam_x, cam_y, true) != 0) _op = camino_opciones(_m, camino, cam_x, cam_y, cam_dx, cam_dy, true)
	var _n = array_length(_op)
	if (_n == 0)
	{
		// No se puede seguir: choca y se vuelve; y si tampoco se puede volver, sale por donde entró
		snd3dw_play(scr_snd_bump(), 0, false)
		camino_quieto(false)
		var _at = []
		if (!cam_primero) _at = camino_opciones(_m, camino, cam_x, cam_y, -cam_dx, -cam_dy, true)
		if (array_length(_at) == 0) { cam_sale = [w_posx, w_posy, w_direct]; exit }
		cam_dx = -cam_dx
		cam_dy = -cam_dy
		camino_para = 18
		exit
	}
	var _o = _op[0]
	if (_n > 1)
	{
		// Cruce: se para hasta que se elige, con el mando o pulsando la flecha
		if (!is_array(cam_op)) { camino_quieto(true); snd3dw_play(snd_paloma_move, 0, false) }
		cam_op = _op
		cam_t++
		_o = camino_elegida()
		if (_o == undefined) exit
	}
	camino_quieto(false)
	cam_primero = false
	if (_o[4] == 3)
	{
		var _t = camino[_o[5]]
		cam_sale = [_t[4], _t[5], _t[6]]
		exit
	}
	cam_x = _o[0]
	cam_y = _o[1]
	cam_dx = _o[2]
	cam_dy = _o[3]
	cam_tipo = _o[4]
}

// Parado en un cruce solo se ven las flechas (él sigue dentro)
function camino_quieto(_si) {
	if (!_si) cam_op = undefined
	cam_t = 0
	visible = _si
	depth = _si ? -60 : prof
}
// Dónde va cada flecha: [x, y]
function camino_flecha(_o) {
	var _a = 26 + round(1.5 + 1.5 * sin(cam_t * 0.15))   // va y viene un poco
	return [x + _o[2] * _a, y + 16 + _o[3] * _a]
}
function camino_elegida() {
	var _pul = (cam_t > 2 && !global.mp_red && mouse_check_button_pressed(mb_left))   // (en red, solo con el mando: el ratón no viaja)
	for (var i = 0; i < array_length(cam_op); i++)
	{
		var _o = cam_op[i]
		var _k = global.derecha
		if (_o[2] < 0) _k = global.izquierda
		if (_o[3] < 0) _k = global.arriba
		if (_o[3] > 0) _k = global.abajo
		if (mj_kp(_k)) return _o
		if (_pul)
		{
			var _f = camino_flecha(_o)
			if (abs(raton_x() - _f[0]) <= 13 && abs(raton_y() - _f[1]) <= 13) return _o
		}
	}
	return undefined
}
// (obj_player_warp Draw)
function camino_dibujar() {
	if (!is_array(cam_op)) exit
	for (var i = 0; i < array_length(cam_op); i++)
	{
		var _o = cam_op[i]
		var _f = camino_flecha(_o)
		draw_sprite_ext(spr_camino_flecha, 0, _f[0], _f[1], 1, 1, point_direction(0, 0, _o[2], _o[3]) + 90, c_white, 1)
	}
}

// Sale por la tubería, como en cualquier otra
function tubo_camino_salir(_x, _y, _dir) {
	camino = undefined
	depth = prof
	visible = true
	x = _x
	y = _y
	if (_dir == 0) direction = 90
	if (_dir == 1) { direction = 0; y -= 1 }
	if (_dir == 2) { direction = 270; y -= 16 }
	if (_dir == 3) { direction = 180; y -= 1 }
	direct = (_dir == 3) ? -1 : 1
	xstart = x
	ystart = y
	salir = 1
	event_user(0)
	canmove = 1
	alarm[2] = 1
	if instance_exists(obj_autoscroll) obj_autoscroll.hspeed = obj_autoscroll.velocidad
}
