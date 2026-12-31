// 3D World: el personaje con las animaciones oficiales de SMM2 enteras, a 60 fotogramas por segundo.
// Los sprites del juego (sprite_index / image_index) siguen mandando en la lógica; aquí solo se cambia lo que se
// ve. Los dibujos van en páginas aparte (datafiles/a3_<personaje>_<forma>_*.png, hechas con an3.py) que se bajan
// la primera vez que hacen falta; mientras llegan se ve el sprite de siempre.
//   personaje: m Mario, l Luigi, t Toad, e Toadette.   forma: small, big, fire, helice, arcon (gato), penguin (obrero)

function a3_ini() {
	if (variable_global_exists("a3_pag")) exit
	global.a3_pag = ds_map_create()     // "m_big" → lo cargado
	global.a3_cual = ds_map_create()    // sprite → [forma, movimiento]
	global.a3_reloj = 0
	// movimiento del juego → [animación, la que sigue]: "" = se queda en el último; la misma = se repite
	var _m = ds_map_create()
	global.a3_mov = _m
	a3_pon(_m, "idle,flip,flip_start,walkhome,crouch_no", "Wait", "Wait")
	a3_pon(_m, "ground_idle", "Land", "Wait")
	a3_pon(_m, "acrouch", "SquatEnd", "Wait")
	a3_pon(_m, "standup", "HipDropLand", "Wait")
	a3_pon(_m, "groundpound_stop", "HipDropLand", "Wait")
	a3_pon(_m, "walk", "Walk", "Walk")
	a3_pon(_m, "run", "Run", "Run")
	a3_pon(_m, "runmax", "DashFast", "DashFast")
	a3_pon(_m, "skid", "Brake", "")
	a3_pon(_m, "skid_left,skid_right", "Turn", "Run")
	a3_pon(_m, "stun", "Shock", "Shock")
	a3_pon(_m, "jump1,triple_jump0,triple_jump1,triple_jump2,triple_jump3", "Jump", "FallLoop")
	a3_pon(_m, "largo", "JumpBroad", "JumpBroadLoop")
	a3_pon(_m, "jump2", "Jump2", "FallLoop")
	a3_pon(_m, "jump3", "Jump3", "FallLoop")
	a3_pon(_m, "cae", "Fall", "FallLoop")
	a3_pon(_m, "jump_star,doblejump", "JumpSuperStar", "JumpSuperStar")
	a3_pon(_m, "crouch", "SquatStart", "SquatWait")
	a3_pon(_m, "crouch_idle,crouch_fall,crouch_jump,spincrouch", "SquatWait", "SquatWait")
	a3_pon(_m, "climb", "TreeClimb", "TreeClimb")
	a3_pon(_m, "climb_start,climb_quieto", "TreeWait", "TreeWait")
	a3_pon(_m, "tubo", "Tubo", "Tubo")   // volando por el tubo transparente
	a3_pon(_m, "pino0", "Pino0", "Pino")
	a3_pon(_m, "pinogira,pinogira2", "PinoGira", "Pino")
	a3_pon(_m, "pinosalta", "PinoSalta", "FallLoop")
	a3_pon(_m, "climb_pole", "GoalPoleFall", "GoalPoleFall")
	a3_pon(_m, "standup_pole", "GoalPoleFallEnd", "")
	a3_pon(_m, "goalpole", "GoalPoleJump", "")
	a3_pon(_m, "dead1,dead2", "DieOver", "")
	a3_pon(_m, "groundpound,groundpount", "HipDropStart", "HipDropLoop")
	a3_pon(_m, "groundpound_canceled", "Fall", "FallLoop")
	a3_pon(_m, "hold,hold_ground", "cWait", "cWait")
	a3_pon(_m, "walkhold", "cWalk", "cWalk")
	a3_pon(_m, "corre_llevando", "cRun", "cRun")
	a3_pon(_m, "hold_jump,hold_jump_right", "cJump", "cFall")
	a3_pon(_m, "airspin,airspin1,spinjump,hold_airspin,hold_spinjump", "SpinJumpL", "SpinJumpL")
	a3_pon(_m, "kick", "CarryFrontThrow", "Wait")
	a3_pon(_m, "swim,swim_kick", "SwimStand", "SwimStandWait")
	a3_pon(_m, "swim_fall", "SwimFall", "SwimFall")
	a3_pon(_m, "swim_float", "SwimStandMove", "SwimStandMove")
	a3_pon(_m, "swim_idle", "SwimStandWait", "SwimStandWait")
	a3_pon(_m, "swim_ground", "SwimLand", "SwimStandWait")
	a3_pon(_m, "swim_hold", "SwimCarryMove", "SwimCarryMove")
	a3_pon(_m, "swim_walk", "SwimWalk", "SwimWalk")
	a3_pon(_m, "shoot", "Fire", "Wait")
	a3_pon(_m, "swim_shoot", "FireFloat", "SwimStandWait")
	a3_pon(_m, "wall_slide,wallslide_l,wallslide_r", "WallSlideLoop_L", "WallSlideLoop_L")
	a3_pon(_m, "walkpipes", "DokanSideIn", "")
	a3_pon(_m, "fly,fall,fall_hold,down_spin,down_spin_hold,drill_spin,drill_spin_end,hold_fly", "Prop", "Prop")
	a3_pon(_m, "fly_d,fly_fall,fly_start,fly_turn,flyhold,flyhold_start", "FallLoop", "FallLoop")
	a3_pon(_m, "cat_aseo", "Grooming", "Wait")
	a3_pon(_m, "cat_arana", "Attack", "")
	a3_pon(_m, "cat_arana_aire", "AttackAir", "")
	a3_pon(_m, "cat_pared", "Wall", "Wall")
	a3_pon(_m, "cat_picado", "Dive", "DiveLoop")
	a3_pon(_m, "cat_tumbado", "DiveLand", "")
	// Mandadas por gato_paso y martillo_paso (a3_orden)
	a3_pon(_m, "g_arana", "Attack", "")
	a3_pon(_m, "g_aire", "AttackAir", "")
	a3_pon(_m, "g_salto", "AttackJump", "")
	a3_pon(_m, "g_salto2", "AttackJumpLand", "")
	a3_pon(_m, "g_agua", "AttackSwim", "")
	a3_pon(_m, "g_desliza", "Slide", "")
	a3_pon(_m, "g_quieto", "WallKeep", "WallKeep")
	a3_pon(_m, "g_cae0", "WallFallStart", "WallFallStart")
	a3_pon(_m, "g_cae", "WallFall", "WallFall")
	// (Mirando a la izquierda SMM2 usa Hammer_Left, que es la misma del revés: aquí se voltea sola)
	a3_pon(_m, "o_suelo", "HammerR", "")
	a3_pon(_m, "o_aire", "HammerAirR", "")
	a3_pon(_m, "o_rebota", "HammerPushed", "")
	a3_pon(_m, "o_caja0", "BoxReady", "BoxReady")
	a3_pon(_m, "o_caja", "BoxCreate", "")
}
function a3_pon(_m, _lista, _a, _b) {
	var _l = string_split(_lista, ",")
	for (var i = 0; i < array_length(_l); i++) ds_map_set(_m, _l[i], [_a, _b])
}
// (en cada paso, desde obj_persistent)
function a3_paso() {
	a3_ini()
	global.a3_reloj++
	// Las del personaje puesto se van bajando de una en una nada más elegir el estilo
	if (global.a3_reloj mod 20 == 0 && a3_estilo())
	{
		var _f = ["small", "big", "fire", "helice", "arcon", "penguin"]
		for (var i = 0; i < 6; i++)
		{
			var _p = a3_pagina(a3_letra(pj_principal()) + "_" + _f[i])
			if (!a3_lista(_p)) break
		}
	}
}
function a3_estilo() {
	return global.apariencia == 3 && variable_global_exists("e3dw_activo") && global.e3dw_activo
}
function a3_letra(_pj) {
	switch (_pj)
	{
		case 1: return "l"
		case 2: return "t"
		case 3: return "e"
	}
	return "m"
}
// Páginas de un personaje y forma (las pide si no están)
function a3_pagina(_id) {
	if (ds_map_exists(global.a3_pag, _id)) return ds_map_find_value(global.a3_pag, _id)
	var _r = { mal: true, n: 0, an: undefined, dat: -1, base: 0, hd: [], sd: [] }
	ds_map_add(global.a3_pag, _id, _r)
	var _b = buffer_load("a3_" + _id + ".dat")
	if (_b < 0) return _r
	var _cab = string_split(buffer_read(_b, buffer_string), "|")
	_r.n = real(_cab[0])
	_r.an = ds_map_create()
	var _l = string_split(_cab[1], ",")
	for (var i = 0; i < array_length(_l); i++)
	{
		var _q = string_split(_l[i], ":")
		if (real(_q[2]) > 0) ds_map_add(_r.an, _q[0], [real(_q[1]), real(_q[2])])
	}
	_r.dat = _b
	_r.base = buffer_tell(_b)
	_r.mal = false
	for (var i = 0; i < _r.n; i++)
	{
		_r.hd[i] = sprite_add("a3_" + _id + "_h" + string(i) + ".png", 1, false, false, 0, 0)
		_r.sd[i] = sprite_add("a3_" + _id + "_s" + string(i) + ".png", 1, false, false, 0, 0)
	}
	return _r
}
// ¿Han llegado ya todas sus imágenes? (en la web se bajan aparte)
function a3_lista(_p) {
	if (_p.mal) return true
	for (var i = 0; i < _p.n; i++)
	{
		if (!sprite_exists(_p.hd[i]) || !sprite_exists(_p.sd[i])) return false
		if (sprite_get_width(_p.hd[i]) < 2048 || sprite_get_width(_p.sd[i]) < 1024) return false
	}
	return true
}
// ¿Lleva ropa tuya, tu personaje importado o va sin gorra? Eso solo lo tienen los sprites de siempre
function a3_con_ropa(_spr, _j) {
	if (glitch_activo()) return true
	if (pj_tex_spr(_spr, _spr, _j) >= 0) return true
	var _k = skin_de(_j)
	if (!is_array(_k)) return false
	if (_k[1] > 0) return true
	var _r = _k[0]
	for (var i = 0; i < 5; i++) if (_r[i] > 0) return true
	return false
}
// [forma, movimiento] de un sprite del juego, o 0 si no es de estos
function a3_de(_spr) {
	if (ds_map_exists(global.a3_cual, _spr)) return ds_map_find_value(global.a3_cual, _spr)
	var _n = sprite_get_name(_spr), _i = string_pos("spr_NSMBU_mario_", _n), _r = 0
	if (_i > 0)
	{
		_n = string_delete(_n, 1, _i + 15)
		var _g = string_pos("_", _n), _f = string_copy(_n, 1, _g - 1), _s = string_delete(_n, 1, _g)
		if (_f == "cat") _r = ["arcon", _n]
		else if (_f == "small" || _f == "big" || _f == "fire" || _f == "helice" || _f == "arcon" || _f == "penguin") _r = [_f, _s]
		if (is_array(_r))
		{
			if (!ds_map_exists(global.a3_mov, _r[1])) _r = 0
		}
	}
	ds_map_add(global.a3_cual, _spr, _r)
	return _r
}
// (self = quien se dibuja) Avanza su animación: solo una vez por paso, aunque se dibuje varias (sombra, estrella…)
function a3_avanza(_p, _mov, _img) {
	var _d = global.a3_reloj
	if (!variable_instance_exists(id, "a3_k"))
	{
		a3_k = ""; a3_sig = ""; a3_t = 0; a3_u = _d; a3_im = 0; a3_mv = ""
	}
	if (a3_u == _d && a3_mv == _mov) exit
	var _par = ds_map_find_value(global.a3_mov, _mov), _a = _par[0], _dt = min(4, _d - a3_u)
	var _suelta = (a3_sig != a3_k)   // la que hay no se repite
	var _nueva = false
	if (_mov != a3_mv)
	{
		if (_a != a3_k)
		{
			// De una que acaba en esta (aterrizar → quieto): primero termina entera
			_nueva = !(_suelta && a3_sig == _a)
		}
	}
	else if (_suelta || _a != a3_k)
	{
		// El juego la ha vuelto a empezar (otra brazada, otro salto)
		_nueva = (_img < a3_im - 0.5 && _img < 1 && _a != _par[1])
	}
	if (_nueva)
	{
		a3_k = _a
		a3_sig = _par[1]
		a3_t = 0
	}
	else if (_mov != a3_mv && _a == a3_k) a3_sig = _par[1]
	a3_mv = _mov
	a3_im = _img
	a3_u = _d
	if (!ds_map_exists(_p.an, a3_k)) exit
	if (!_nueva)
	{
		// Andando y corriendo, al ritmo de los pasos (lo que avanza el pie en cada fotograma de la animación)
		var _v = 1
		switch (a3_k)
		{
			case "Walk": case "cWalk": _v = abs(hspeed) / 0.42; break
			case "Run": case "cRun": _v = abs(hspeed) / 0.61; break
			case "DashFast": _v = abs(hspeed) / 0.85; break
		}
		if (_v != 1) _v = clamp(_v, 0.5, 4)
		a3_t += _dt * _v
	}
	var _q = ds_map_find_value(_p.an, a3_k), _n = _q[1]
	if (a3_t >= _n)
	{
		if (a3_sig == "") a3_t = _n - 1
		else
		{
			a3_t -= _n
			if (a3_sig != a3_k && ds_map_exists(_p.an, a3_sig))
			{
				a3_k = a3_sig
				_q = ds_map_find_value(_p.an, a3_k)
			}
			a3_t = a3_t mod _q[1]
		}
	}
}
// draw_sprite_ext del personaje con su animación oficial. false = no se puede (dibujar el sprite de siempre)
function a3_dibuja(_spr, _img, _x, _y, _xs, _ys, _rot, _col, _a, _j) {
	a3_ok = false
	if (!a3_estilo()) return false
	a3_ini()
	var _q = a3_de(_spr)
	if (!is_array(_q)) return false
	if (a3_con_ropa(_spr, _j)) return false
	var _f = _q[0], _m = _q[1], _pj = pj_principal()
	if (global.mj_activo && _j >= 0 && _j < array_length(global.mj_jug)) _pj = global.mj_jug[_j].pj
	// Casos en los que el juego usa un mismo sprite para dos cosas
	if (_m == "groundpound_stop")
	{
		var _fs = ["small", "big", "fire", "helice", "arcon", "penguin"]
		_f = _fs[clamp(floor(_img), 0, 5)]
	}
	else if (_m == "climb" && hspeed == 0 && vspeed == 0) _m = "climb_quieto"
	else if (_m == "walkhold" && abs(hspeed) > 1.4) _m = "corre_llevando"
	else if (_f == "arcon" && _m == "flip") _m = "cat_aseo"
	else if (_f == "helice" && (_m == "airspin1" || _m == "spinjump")) _m = "fly"
	else if (_m == "jump1" && (_img >= 22 || variable_instance_exists(id, "a3_mv")))
	{
		// Se ha caído de un sitio sin saltar (el juego empieza el salto por la mitad)
		if (_img >= 22 && (!variable_instance_exists(id, "a3_mv") || (a3_mv != "jump1" && a3_mv != "cae"))) _m = "cae"
		else if (variable_instance_exists(id, "a3_mv"))
		{
			if (a3_mv == "cae" && _img >= 22) _m = "cae"
		}
	}
	if (variable_instance_exists(id, "largo") && largo > 0) _m = "largo"
	if (variable_instance_exists(id, "arbol_mov") && arbol_mov != "") _m = arbol_mov   // encima del árbol o saltando de él
	var _manda = variable_instance_exists(id, "a3_orden") && a3_orden != "" && (_f == "arcon" || _f == "penguin")
	if (_manda) _m = a3_orden
	var _p = a3_pagina(a3_letra(_pj) + "_" + _f)
	if (_p.mal || !a3_lista(_p)) return false
	a3_avanza(_p, _m, _img)
	if (_manda && a3_fijo >= 0) a3_t = a3_fijo
	if (!ds_map_exists(_p.an, a3_k)) return false
	if (a3_k == "Brake") _xs = -_xs   // al derrapar mira hacia donde iba; "Turn" ya empieza así y acaba del otro lado
	var _an = ds_map_find_value(_p.an, a3_k)
	var _o = _p.base + (_an[0] + clamp(floor(a3_t), 0, _an[1] - 1)) * 14, _b = _p.dat
	var _pg = buffer_peek(_b, _o, buffer_u16), _sx = buffer_peek(_b, _o + 2, buffer_u16), _sy = buffer_peek(_b, _o + 4, buffer_u16)
	var _w = buffer_peek(_b, _o + 6, buffer_u16), _h = buffer_peek(_b, _o + 8, buffer_u16)
	var _ox = buffer_peek(_b, _o + 10, buffer_s16) * 0.5 * _xs, _oy = buffer_peek(_b, _o + 12, buffer_s16) * 0.5 * _ys
	var _dx = _ox, _dy = _oy
	if (_rot != 0)
	{
		_dx = lengthdir_x(_ox, _rot) + lengthdir_x(_oy, _rot - 90)
		_dy = lengthdir_y(_ox, _rot) + lengthdir_y(_oy, _rot - 90)
	}
	if (global.hd) draw_sprite_general(_p.hd[_pg], 0, _sx, _sy, _w, _h, _x + _dx, _y + _dy, _xs * 0.5, _ys * 0.5, _rot, _col, _col, _col, _col, _a)
	else draw_sprite_general(_p.sd[_pg], 0, _sx div 2, _sy div 2, _w div 2, _h div 2, _x + _dx, _y + _dy, _xs, _ys, _rot, _col, _col, _col, _col, _a)
	a3_ok = true
	return true
}
