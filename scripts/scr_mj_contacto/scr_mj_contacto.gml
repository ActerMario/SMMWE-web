// Multijugador: los jugadores chocan entre ellos, rebotan al caerse encima y se pueden agarrar y lanzar.
// Nada de relojes ni azar aquí: en red cada navegador tiene que sacar lo mismo.

#macro MJ_APLASTA_T 14   // pasos que dura el aplastamiento

function mj_var(_m, _n) {
	if (!variable_instance_exists(_m, _n)) return noone
	return variable_instance_get(_m, _n)
}
function mj_lo_lleva(_m) { return instance_exists(mj_var(_m, "mj_por")) }     // ¿va agarrado?
function mj_lleva_a(_m) { return instance_exists(mj_var(_m, "mj_lleva")) }   // ¿lleva a otro?

// ¿Se puede empujar a este Mario _d píxeles a un lado?
function mj_libre(_m, _d) {
	with (_m)
	{
		var _x1 = bbox_left + _d, _y1 = bbox_top + 4, _x2 = bbox_right + _d, _y2 = bbox_bottom - 1 - rampa_pie()
		if (collision_rectangle(_x1, _y1, _x2, _y2, obj_solid, true, false) != noone) return false
		if (collision_rectangle(_x1, _y1, _x2, _y2, obj_physicssolid, true, false) != noone) return false
		if (collision_rectangle(_x1, _y1, _x2, _y2, obj_bullebill_base, true, false) != noone) return false
	}
	return true
}

// Cada paso, después de que todos se muevan (obj_mj_control)
function mj_contactos() {
	var _l = [], _n = array_length(global.mj_jug)
	with (obj_mario) if (variable_instance_exists(id, "mj_aplasta") && mj_aplasta > 0) mj_aplasta--
	if (instance_exists(obj_player_goal_parent) || instance_exists(obj_mario_transform2)) exit
	// Siempre en el orden de los jugadores
	for (var j = 0; j < _n; j++)
		with (obj_mario) if (variable_instance_exists(id, "mj_j") && mj_j == j && state < 3) array_push(_l, id)
	for (var i = 0; i < array_length(_l); i++)
		for (var k = i + 1; k < array_length(_l); k++) mj_contacto(_l[i], _l[k])
}

function mj_contacto(_a, _b) {
	if (mj_lo_lleva(_a) || mj_lo_lleva(_b) || mj_en_boca(_a) || mj_en_boca(_b)) exit
	var _ov = min(_a.bbox_right, _b.bbox_right) - max(_a.bbox_left, _b.bbox_left) + 1
	if (_ov <= 0) exit
	if (_a.bbox_bottom < _b.bbox_top || _b.bbox_bottom < _a.bbox_top) exit
	// El de arriba cae encima del otro
	var _s = _a, _i = _b
	if (_b.bbox_bottom < _a.bbox_bottom) { _s = _b; _i = _a }
	var _rel = _s.vspeed - _i.vspeed
	if (_s.bbox_bottom - _i.bbox_top <= 9 + max(0, _rel))
	{
		if (_rel > 0 && _s.vspeed > 0) mj_rebotar(_s, _i)
		exit
	}
	// De lado: cada uno se aparta un poco, y el que empuja mueve al otro despacio
	var _d = sign(_a.x - _b.x)
	if (_d == 0) _d = -1
	var _p = min(2, _ov / 2), _la = mj_libre(_a, _d * _p), _lb = mj_libre(_b, -_d * _p)
	if (_la) _a.x += _d * _p
	if (_lb) _b.x -= _d * _p
	if ((_a.hspeed - _b.hspeed) * _d < 0)
	{
		var _m = (_a.hspeed + _b.hspeed) / 2
		if ((!_lb && _m * _d < 0) || (!_la && _m * _d > 0)) _m = 0   // contra una pared
		_a.hspeed = _m
		_b.hspeed = _m
	}
}

// _s rebota encima de _i como en un muelle (más alto con el botón de salto pulsado)
function mj_rebotar(_s, _i) {
	_i.mj_aplasta = MJ_APLASTA_T
	if (_i.vspeed != 0 || _i.gravity != 0) _i.vspeed = max(_i.vspeed, 1.5)
	with (_s)
	{
		mj_cargar()
		var _alto = mj_k(global.saltar) || mj_k(global.saltar_spin)
		event_user(1)
		if (_alto && isswim == 0 && !(global.bg_level == "sky" && global.modo_noche == 1)) vspeed = -5.225
		if (global.apariencia == 3) snd3dw_play(_alto ? snd_NSMBU_spring_high : snd_NSMBU_spring, 0, false)
		else
		{
			snd3dw_stop(scr_snd_spring())
			snd3dw_play(scr_snd_spring(), 0, false)
		}
	}
}

// (en el Step de cada Mario, antes de moverse) el botón de spin al lado de otro jugador lo agarra; otra vez, lo lanza
function mj_agarrar_paso() {
	if (!global.mj_activo || !variable_instance_exists(id, "mj_j") || mj_j >= array_length(global.mj_in)) exit
	var _in = global.mj_in[mj_j], _pulsa = mj_tiene(_in.c, 32) && !mj_tiene(_in.p, 32)
	if (!mj_tiene(_in.c, 32)) _in.tapa = false
	if (mj_var(id, "mj_lleva") != noone)
	{
		if (!mj_lleva_a(id))   // el otro ha muerto, se ha ido...
		{
			mj_lleva = noone
			holding = 0
			exit
		}
		if (global.apariencia != 0) holding = 2
		if (state >= 3 || stuntime > 0 || global.yoshi > 0 || disablecontrols != 0) mj_soltar(0)
		else if (_pulsa)
		{
			_in.tapa = true
			mj_soltar(1)
		}
		exit
	}
	if (!_pulsa || state >= 2 || holding != 0 || global.yoshi > 0 || disablecontrols != 0 || stuntime > 0 || isswim == 1 || instance_exists(obj_player_goal_parent)) exit
	// El más cercano por el lado al que mira
	var _x1 = bbox_left, _x2 = bbox_right + 8
	if (direct < 0) { _x1 = bbox_left - 8; _x2 = bbox_right }
	var _yo = id, _y1 = bbox_top, _y2 = bbox_bottom, _otro = noone, _dist = 1000
	for (var j = 0; j < array_length(global.mj_jug); j++)
		with (obj_mario) if (id != _yo && variable_instance_exists(id, "mj_j") && mj_j == j)
		{
			if (bbox_right < _x1 || bbox_left > _x2 || bbox_bottom < _y1 + 4 || bbox_top > _y2 - 4) continue
			if (state >= 3 || mj_yoshi > 0 || disablecontrols != 0 || mj_lleva_a(id) || mj_lo_lleva(id) || mj_en_boca(id)) continue
			if (abs(x - _yo.x) < _dist)
			{
				_dist = abs(x - _yo.x)
				_otro = id
			}
		}
	if (_otro == noone) exit
	_in.tapa = true   // (este botón ya no hace el salto con giro)
	mj_lleva = _otro
	if (global.apariencia != 0) holding = 2
	_otro.mj_por = id
	_otro.holding = 0
	if (global.apariencia == 3) snd3dw_play(snd_NSMBU_hold1, 0, false)
	else snd3dw_play(scr_snd_kick(), 0, false)
}

// (en el que lleva) deja al otro: lanzado hacia delante (1) o cayendo sin más (0)
function mj_soltar(_lanza) {
	var _o = mj_lleva, _d = direct, _hs = hspeed, _yo = id
	mj_lleva = noone
	holding = 0
	with (_o)
	{
		mj_por = noone
		state = 2
		jumpnow = 2
		hspeed = 0
		vspeed = 0
		if (_lanza)
		{
			direct = _d
			hspeed = _d * 3 + _hs * 0.5
			vspeed = -2.6
		}
		// Si arriba había techo, sale desde donde está el otro
		if (!mj_libre(id, 0))
		{
			x = _yo.x
			y = _yo.y
		}
	}
	if (_lanza)
	{
		if (global.apariencia == 3) snd3dw_play(snd_NSMBU_throw1, 0, false)
		else snd3dw_play(scr_snd_kick(), 0, false)
	}
}

// (al principio del Step y del End Step de cada Mario) si otro lo lleva, va encima de su cabeza sin moverse
// por su cuenta. Con el salto se suelta. Devuelve true mientras va agarrado
function mj_llevado_paso() {
	if (mj_boca_paso()) return true   // está en la boca de un Yoshi
	if (!global.mj_activo || mj_var(id, "mj_por") == noone) return false
	if (!instance_exists(mj_por) || mj_var(mj_por, "mj_lleva") != id)   // el que lo llevaba ya no está
	{
		mj_por = noone
		state = 2
		return false
	}
	var _p = mj_por
	if (mj_kp(global.saltar))
	{
		with (_p) mj_soltar(0)
		vspeed = -3.6
		jumpnow = 1
		snd3dw_play(scr_jump(), 0, false)
		return false
	}
	x = _p.x
	y = _p.bbox_top - ((global.apariencia == 3) ? 34 : 28)   // (los dibujos de NSMBU son más altos que su máscara)
	hspeed = 0
	vspeed = 0
	gravity = 0
	direct = _p.direct
	state = 2
	isduck = 0
	stompstyle = 0
	sprite_index = scr_marioidle()
	image_index = 0
	yview = _p.yview
	return true
}

// ---------- Yoshi coge a otro jugador con la lengua ----------
// La lengua lo trae a la boca, ahí se queda (no se lo traga ni le hace daño) y Yoshi lo escupe con el botón de siempre.
// También sale si se bajan de Yoshi, si Yoshi se va o si entra en una tubería o una puerta.
function mj_en_boca(_m) { return instance_exists(mj_var(_m, "mj_boca")) }

// (en obj_tongue, cada paso) ¿toca a alguien?
function mj_lengua_paso() {
	if (!global.mj_activo || hunger != 0 || ready == 2 || mj_var(id, "mj_presa") != noone || !instance_exists(yo)) exit
	if (yo.mouthholder != noone) exit
	var _yo = yo, _x1 = min(tongue1x, x), _x2 = max(tongue1x, x) + 6, _y1 = y - 6, _y2 = y + 10, _p = noone
	for (var j = 0; j < array_length(global.mj_jug); j++)
		with (obj_mario) if (_p == noone && id != _yo.mj_fijo && variable_instance_exists(id, "mj_j") && mj_j == j)
		{
			if (bbox_right < _x1 || bbox_left > _x2 || bbox_bottom < _y1 || bbox_top > _y2) continue
			if (state >= 3 || mj_yoshi > 0 || disablecontrols != 0 || mj_lleva_a(id) || mj_lo_lleva(id) || mj_en_boca(id)) continue
			_p = id
		}
	if (_p == noone) exit
	mj_presa = _p
	ready = 1
	alarm[0] = 4
	_p.mj_boca = _yo.id
	_p.holding = 0
	snd3dw_play(snd_yoshi_eat, 0, false)
}
// (en obj_tongue, al volver a la boca)
function mj_lengua_vuelve() {
	var _p = mj_var(id, "mj_presa")
	if (_p == noone || !instance_exists(_p) || mj_var(_p, "mj_boca") != yo) exit
	yo.mj_dentro = _p
	yo.mouthholder = obj_mario
	yo.mouthsprite = noone
}
// (al principio del paso del jugador cogido) va con la lengua y luego dentro de la boca. true mientras siga ahí
function mj_boca_paso() {
	if (!global.mj_activo || mj_var(id, "mj_boca") == noone) return false
	var _b = mj_boca, _yo = id, _l = noone
	if (instance_exists(_b))
	{
		with (obj_tongue) if (mj_var(id, "mj_presa") == _yo) _l = id
		if (_l == noone && mj_var(_b, "mj_dentro") != _yo) _b = noone
	}
	else _b = noone
	if (_b == noone)   // ese Yoshi ya no está
	{
		mj_boca_sale(0, 1)
		return false
	}
	if (_l != noone)
	{
		x = _l.x + 3
		y = _l.y - 4
	}
	else
	{
		x = _b.x
		y = _b.y - 6
		visible = false
	}
	hspeed = 0
	vspeed = 0
	gravity = 0
	direct = -_b.direct
	state = 2
	isduck = 0
	stompstyle = 0
	mask_index = spr_firemaker   // (diminuta: dentro no le da nada)
	sprite_index = scr_marioidle()
	image_index = 0
	return true
}
// (en el jugador) sale de la boca: escupido hacia delante (1) o cayendo sin más (0)
function mj_boca_sale(_lanza, _d) {
	var _b = mj_var(id, "mj_boca")
	mj_boca = noone
	visible = true
	mask_index = spr_smallmask   // (su paso pone la que toca)
	state = 2
	jumpnow = 2
	gravity = 0
	hspeed = 0
	vspeed = 0
	if (_lanza)
	{
		direct = _d
		x += _d * 16
		hspeed = _d * 3.4
		vspeed = -1.5
		if (!mj_libre(id, 0)) x -= _d * 16   // (pegado a una pared)
	}
}
// (en obj_yoshi2) suelta al que lleve dentro
function mj_yoshi_suelta(_lanza) {
	var _p = mj_var(id, "mj_dentro"), _d = direct
	mj_dentro = noone
	if (mouthholder == obj_mario) mouthholder = noone
	if (_p == noone || !instance_exists(_p)) exit
	with (_p) mj_boca_sale(_lanza, _d)
}
