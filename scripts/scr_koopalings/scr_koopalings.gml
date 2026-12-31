// Los siete Koopalings, con los estados, velocidades y animaciones del código de SMM2 (60 pasos por segundo).
//   quien: 0 Larry 1 Iggy 2 Wendy 3 Lemmy 4 Morton 5 Roy 6 Ludwig · x = centro, y = arriba · esc 2 = con superseta

#macro KE_CAE 0
#macro KE_ESPERA 1
#macro KE_PRESALTO 2
#macro KE_SALTO 3
#macro KE_POSA 4
#macro KE_DANO 5
#macro KE_ENTRA 6
#macro KE_CONCHA 7
#macro KE_CONCHA_SALTA 8
#macro KE_CONCHA_RUEDA 9
#macro KE_SALE 10
#macro KE_CARGA 11
#macro KE_ATACA 12
#macro KE_ANDA 13
#macro KE_ALETEA 14
#macro KE_ALETEA_FIN 15
#macro KE_ALETEA_ALAS 16
#macro KE_TEMBLOR_PRE 17
#macro KE_TEMBLOR_SUBE 18
#macro KE_TEMBLOR_AVISA 19
#macro KE_TEMBLOR_CAE 20
#macro KE_TEMBLOR 21
#macro KE_FINTA 22
#macro KE_FINTA_FIN 23
#macro KE_CAVA 24
#macro KE_BAJO_TIERRA 25
#macro KE_ASOMA 26
#macro KE_MIRA 27
#macro KE_ESCONDE 28
#macro KE_APARECE 29
#macro KE_TECHO 30
#macro KE_TECHO_CAE 31
#macro KE_APARECE_ALAS 32
#macro KE_FLOTA 33
#macro KE_CREA_BOLA 34
#macro KE_AVISO_BOLA 35
#macro KE_RUEDA 36
#macro KE_FRENA 37
#macro KE_BOTE 38
#macro KE_MUERE 39

// Animaciones (en el orden de scr_koop_tabla)
#macro KA_QUIETO 0
#macro KA_PRESALTO 1
#macro KA_SALTO 2
#macro KA_POSA 3
#macro KA_LEVANTA 4
#macro KA_CARGA 5
#macro KA_LANZA 6
#macro KA_DANO 7
#macro KA_ANDA 8
#macro KA_CONCHA 9
#macro KA_ENTRA 10
#macro KA_SALE 11
#macro KA_CAVA 12
#macro KA_ASOMA 13
#macro KA_MIRA 14
#macro KA_ESCONDE 15
#macro KA_APARECE 16
#macro KA_TEMBLOR1 17
#macro KA_TEMBLOR2 18
#macro KA_TEMBLOR_FIN 19
#macro KA_ALETEA 20
#macro KA_ALETEA_FIN 21
#macro KA_LEVANTA_HB 22
#macro KA_CARGA_HB 23
#macro KA_LANZA_HB 24
#macro KA_BOLA 25
#macro KA_CAE 26
#macro KA_LEVANTA_BOLA 27
#macro KA_CARGA_BOLA 28
#macro KA_LANZA_BOLA 29

// ---------- Dibujo ----------

function kp_sprite(_q)
{
	var _n = (global.apariencia == 3)
	switch (_q)
	{
		case 0: return _n ? spr_NSMBU_koop_larry : spr_koop_larry
		case 1: return _n ? spr_NSMBU_koop_iggy : spr_koop_iggy
		case 2: return _n ? spr_NSMBU_koop_wendy : spr_koop_wendy
		case 3: return _n ? spr_NSMBU_koop_lemmy : spr_koop_lemmy
		case 4: return _n ? spr_NSMBU_koop_morton : spr_koop_morton
		case 5: return _n ? spr_NSMBU_koop_roy : spr_koop_roy
	}
	return _n ? spr_NSMBU_koop_ludwig : spr_koop_ludwig
}
// La animación, o la que hace sus veces si ese estilo no la tiene
function kp_anim(_q, _p)
{
	if (!variable_global_exists("koop_an")) koop_tablas()
	var _t = global.koop_an[_q]
	_t = _t[min(global.apariencia, 3)]
	for (var _i = 0; _i < 4; _i++)
	{
		var _a = _t[_p]
		if (is_array(_a)) return _a
		switch (_p)
		{
			case KA_SALTO: _p = KA_ALETEA; break
			case KA_CAE: case KA_TEMBLOR1: case KA_TEMBLOR2: case KA_ALETEA: case KA_ALETEA_FIN: case KA_SALE: _p = KA_SALTO; break
			case KA_LEVANTA_HB: case KA_LEVANTA_BOLA: _p = KA_LEVANTA; break
			case KA_CARGA_HB: case KA_CARGA_BOLA: _p = KA_CARGA; break
			case KA_LANZA_HB: case KA_LANZA_BOLA: _p = KA_LANZA; break
			case KA_ENTRA: _p = KA_CONCHA; break
			default: _p = KA_QUIETO
		}
	}
	return _t[KA_QUIETO]
}
function kp_dura(_p)
{
	var _a = kp_anim(quien, _p)
	return _a[0]
}
function kp_cuadro(_q, _p, _t)
{
	var _a = kp_anim(_q, _p), _d = _a[0], _ts = _a[2], _fs = _a[3], _n = array_length(_ts), _i
	_t = floor(_t)
	if (_a[1]) _t = _t mod _d
	for (_i = _n - 1; _i > 0; _i--) if (_t >= _ts[_i]) break
	return _fs[_i]
}
function kp_pose(_p)
{
	if (pose == _p) exit
	pose = _p
	tp = 0
}

// ---------- Crear ----------

function kp_crear()
{
	quien = 0
	esc = 1
	vida = 3
	hitpoints = 3
	hardness = 0
	stomp = 0
	firehitpoints = 5
	direct = -1
	dibx = -1
	wings = 0
	wings_anim = 0
	paracaidas = 0
	key = 0
	swimming = 0
	modo_lava = 0
	inv = 0
	dead_h = 0
	cooldown = 0
	apilar = 0
	prevhspeed = 0
	ready = 0
	innave = 0
	big = 0
	mytopid = obj_lighting
	gravity = 0
	image_speed = 0
	est = -1
	te = 0
	pose = KA_QUIETO
	tp = 0
	vela = 1          // velocidad de la animación
	an = 10
	al = 28
	suelo = false
	techo = false
	pared = 0
	vxo = 0           // velocidad que quiere llevar
	casa = x
	espera = 0
	saltos = 0
	bloq = 0
	disp = 0
	hecho = false
	prot = 0
	otro_lado = 0
	huye = false
	gsube = 0.23
	destello = 0
	giro = 0
	cta = 0
	meta = 0
	base = 0
	acciones = 0      // Morton
	tiempo = 0
	fintas = 0
	montado = false   // Lemmy
	rb = 0
	bola_e = 0
	bola_a = 0
	apl = -1
	aplt = 0
	muerto = false
	lado = 1
	vxd = 0
	jug = noone
	mojado = false
	carga_n = 30
	hecho_roy = false
	falsas = 0
	por_techo = false
	pausa = 0
	centro = x
	fase = 0
	mask_index = spr_enemymask
}
// Medio ancho y alto del cuerpo, sin mover los pies
function kp_talla(_an, _al)
{
	y += al - _al * esc
	an = _an * esc
	al = _al * esc
	image_xscale = an / 8
	image_yscale = al / 16
}
function kp_cuerpo()
{
	var _a = 10
	if (quien == 4 || quien == 5) _a = 12
	kp_talla(_a, 28 + (montado ? 2 * rb : 0))
}
function kp_estado(_e)
{
	est = _e
	te = 0
	hecho = false
	cta = 0
	vela = 1
	giro = 0
}

// ---------- Terreno ----------

function kp_firme(_x, _y)
{
	if (e2_pisable(_x, _y)) return true
	return (collision_point(floor(_x), floor(_y), obj_slopeparent, true, true) != noone)
}
// Casillas de alto que tiene la pared de ese lado
function kp_pared(_d)
{
	var _n = 0, _px = x + _d * (an + 8), _pie = y + al
	if (!e2_solido(_px, _pie - 8)) _px = x + _d * (an + 22)
	while (_n < 10 && e2_solido(_px, _pie - 8 - 16 * _n)) _n++
	return _n
}
// ¿No hay suelo por ese lado? (columnas, casillas de hondo)
function kp_vacio(_d, _c = 3, _h = 3)
{
	if (_d != 0 && kp_pared(_d) > 0) return false   // un escalón delante no es un vacío
	for (var _i = 0; _i < _c; _i++)
		for (var _j = 0; _j < _h; _j++)
			if (kp_firme(x + _d * (an + 8 + 16 * _i), y + al + 8 + 16 * _j)) return false
	return true
}
function kp_no_vale(_d)
{
	var _alt = 3
	if (wings) _alt = 7
	if (quien == 0 && vida == 1) _alt += 1
	if (quien == 5) _alt = wings ? 4 : 2
	if (x + _d * (an + 24) < 0 || x + _d * (an + 24) > room_width) return true
	if (kp_pared(_d) > _alt) return true
	return kp_vacio(_d, mojado ? 5 : 3, wings ? 7 : 3)
}
// Mueve con paredes, suelo y techo. Gravedad positiva = hacia abajo
function kp_fisica(_g, _max)
{
	gravity = 0
	suelo = false
	techo = false
	pared = 0
	var _pie = y + al, _i, _d
	vspeed = min(vspeed + _g, _max)
	hspeed = vxo
	if (hspeed != 0)
	{
		_d = sign(hspeed)
		var _px = x + _d * (an + 0.5) + hspeed
		if (e2_solido(_px, _pie - 6) || e2_solido(_px, y + al / 2) || e2_solido(_px, y + 3) || _px < 0 || _px > room_width)
		{
			pared = _d
			hspeed = 0
		}
	}
	if (vspeed >= 0)
	{
		if (instance_exists(obj_slopeparent) && rampa_pegar()) { suelo = true; exit }
		for (_i = -4; _i <= ceil(vspeed) + 1; _i++)
		{
			var _fy = _pie + _i
			if ((e2_pisable(x - an + 3, _fy + 0.5) && !e2_pisable(x - an + 3, _fy - 0.5)) || (e2_pisable(x + an - 3, _fy + 0.5) && !e2_pisable(x + an - 3, _fy - 0.5)) || (e2_pisable(x, _fy + 0.5) && !e2_pisable(x, _fy - 0.5)))
			{
				y = floor(_fy) - al
				vspeed = 0
				suelo = true
				// Encima de algo que se mueve va con ello
				var _p = collision_point(floor(x), floor(_fy + 1), obj_physicssolid, true, true)
				if (_p == noone) _p = collision_point(floor(x), floor(_fy + 1), obj_solidtop, true, true)
				if (_p != noone) x += _p.hspeed
				exit
			}
		}
	}
	else if (e2_solido(x - an + 3, y + vspeed) || e2_solido(x + an - 3, y + vspeed) || e2_solido(x, y + vspeed))
	{
		techo = true
		vspeed = 0
	}
}

// ---------- Golpes ----------

function kp_dentro()   // en el caparazón, bajo tierra o ya golpeado: no le quitan vida
{
	return (est == KE_DANO || est == KE_ENTRA || est == KE_CONCHA || est == KE_CONCHA_SALTA || est == KE_CONCHA_RUEDA || est == KE_BAJO_TIERRA || est == KE_CAVA || est == KE_MUERE)
}
function kp_golpe(_piso)
{
	if (kp_dentro() || prot > 0 || muerto) exit
	vida--
	firehitpoints = 5 * esc
	prot = 30
	var _lado = 1
	if (instance_exists(other) && other.x > x) _lado = -1
	lado = _lado
	if (montado) kp_pierde_bola()
	if (_piso) vspeed = max(vspeed, 0)
	else vspeed = max(vspeed, -2.5)
	giro = 0
	if (vida <= 0 && global.apariencia != 3) { kp_morir(); exit }
	if (global.apariencia == 3)
	{
		kp_estado(KE_DANO)
		kp_pose(KA_DANO)
		exit
	}
	kp_a_concha()
}
function kp_a_concha()
{
	kp_talla((quien >= 4) ? 11 : 9, 16)
	kp_estado(KE_CONCHA)
	kp_pose(KA_CONCHA)
	prot = (global.apariencia == 3) ? 30 : 60
}
function kp_morir()
{
	if (muerto) exit
	muerto = true
	cond_cae(id)   // (scr_condiciones)
	kp_estado(KE_MUERE)
	kp_pose(KA_DANO)
	hspeed = 1.5 * lado
	vspeed = -3.9
	if (key == 1)
	{
		with (instance_create(x - 8, y, obj_key_appear)) vspeed = -4
		key = 0
	}
	if (wings == 1) with (instance_create(x - 9 * direct, y + 9, obj_wings_dead)) direct = 1
	wings = 0
	if (global.apariencia != 3)
	{
		var _v = instance_create(x, y + 8, obj_enem_trozo)
		_v.sprite_index = spr_koop_vara
		_v.image_index = global.apariencia * 7 + quien
		_v.image_xscale = direct * esc
		_v.image_yscale = esc
		_v.hspeed = -0.6 * lado
		_v.vspeed = -4.4
	}
}
function kp_pierde_bola()
{
	montado = false
	with (instance_create(x, y + al - 12, obj_smoke)) sprite_index = spr_spinthump
	bola_e = 0
	kp_cuerpo()
}

// ---------- Disparos ----------

function kp_disparos()
{
	switch (quien)
	{
		case 2: case 5: case 6: return 1
		case 3: return (vida >= 3) ? 1 : ((vida == 2) ? 3 : 5)
	}
	return clamp(4 - vida, 1, 3)
}
function kp_carga()
{
	if (cta == 0)
	{
		if (quien == 6) return (global.apariencia == 3) ? 1 : 10
		return 30
	}
	if (quien == 1) return 10
	if (quien == 3) return (vida == 1) ? 30 : 35 * esc
	return (vida == 1) ? 20 : 30
}
function kp_paso_disparo()
{
	if (global.apariencia == 3)
	{
		switch (quien)
		{
			case 0: return 8
			case 1: return 27
			case 2: return 33
			case 3: return 11
			case 4: return 12
			case 5: return 20
		}
		return 15
	}
	return (quien == 2) ? 12 : 3
}
function kp_magia_son()
{
	var _s = snd_SMB3_magicbean
	if (global.apariencia == 2) _s = snd_magicbean
	if (global.apariencia == 3) _s = snd_NSMBU_magic
	snd3dw_stop(_s)
	snd3dw_play(_s, 0, false)
}
function kp_bala(_tipo, _vx, _vy)
{
	var _p = global.koop_punta[quien]
	_p = _p[min(global.apariencia, 3)]
	var _b = instance_create(x + direct * _p[0] * esc, y + al - _p[1] * esc, obj_koop_bala)
	_b.tipo = _tipo
	_b.quien = quien
	_b.esc = esc
	_b.hspeed = _vx
	_b.vspeed = _vy
	_b.direct = direct
	_b.duena = id
	with (_b) kb_empezar()
	return _b
}
function kp_dispara()
{
	kp_magia_son()
	if (quien == 2)
	{
		kp_bala(1, 0.849 * direct, 0.849)
		// Como mucho 1 / 2 / 3 anillos: el más viejo se va
		var _n = 0, _viejo = noone, _yo = id
		with (obj_koop_bala) if (tipo == 1 && duena == _yo && fin == 0)
		{
			_n++
			if (_viejo == noone || te > _viejo.te) _viejo = id
		}
		if (_n > clamp(4 - vida, 1, 3) && _viejo != noone) _viejo.fin = 60
		exit
	}
	if (quien == 3) { kp_bala(2, 0.6 * direct, 0); exit }
	var _f = (direct == 1) ? 0 : 180, _a = _f, _v = 1.2, _m = instance_nearest(x, y, obj_mario), _d = 0, _i
	if (_m != noone) _a = point_direction(x, y + al / 2, _m.x, (_m.bbox_top + _m.bbox_bottom) / 2) + random_range(-10, 10)
	_d = angle_difference(_a, _f)
	if (global.apariencia == 3) _v = 1
	if (quien == 1) _v = (global.apariencia == 3) ? 1.5 : 1.65
	if (quien == 6)
	{
		// Ludwig: abanico de 3 (5 con una vida), a 30 grados
		_v = (global.apariencia == 3) ? 0.75 : 0.8
		var _n5 = (vida <= 1) ? 2 : 1
		_d = clamp(_d, -(90 - 30 * _n5), 90 - 30 * _n5)
		for (_i = -_n5; _i <= _n5; _i++) kp_bala(0, lengthdir_x(_v, _f + _d + 30 * _i), lengthdir_y(_v, _f + _d + 30 * _i))
		exit
	}
	_d = clamp(_d, -60, 60)
	kp_bala(0, lengthdir_x(_v, _f + _d), lengthdir_y(_v, _f + _d))
}

// ---------- Decidir ----------

function kp_ataca()
{
	if (saltos > 0) { saltos--; return false }
	if (bloq > 0) return false
	if (x < logica_x() - 8 || x > logica_x() + vista_w() + 8 || y > vista_y() + vista_h() || y + al < vista_y()) return false
	saltos = irandom_range(1, 2)
	if (quien == 1) saltos = (vida == 1) ? irandom_range(4, 5) : irandom_range(2, 4)
	if (quien == 6) saltos = 1
	if (quien == 5) saltos = 0
	disp = kp_disparos()
	kp_estado(KE_CARGA)
	kp_pose(montado ? KA_LEVANTA_BOLA : KA_LEVANTA)
	return true
}
function kp_espera_larga()
{
	kp_estado(KE_ESPERA)
	espera = (vida >= 3) ? irandom_range(100, 149) : ((vida == 2) ? irandom_range(80, 119) : irandom_range(60, 89))
}
function kp_a_espera()
{
	kp_estado(KE_ESPERA)
	kp_pose(KA_QUIETO)
	espera = 0
	vxo = 0
}
// Lado al que ir: hacia casa si se ha alejado; si no, al azar. 0 = por ninguno
function kp_lado(_lejos)
{
	var _d = choose(-1, 1)
	if (abs(x - casa) >= _lejos) _d = (casa > x) ? 1 : -1
	else if (huye && jug != noone) _d = (jug.x > x) ? -1 : 1
	huye = false
	if (kp_no_vale(_d))
	{
		if (kp_no_vale(-_d)) return 0
		return -_d
	}
	return _d
}
function kp_elige()
{
	var _enc = false
	switch (quien)
	{
		case 1:
			if (kp_ataca()) exit
			if (!wings)
			{
				if (kp_vacio(1, 1, 1) && kp_vacio(-1, 1, 1)) { kp_espera_larga(); exit }
				kp_estado(KE_ANDA)
				kp_pose(KA_ANDA)
				vxd = kp_lado_anda(1)
				meta = irandom_range(32, 80)
				exit
			}
			break
		case 3:
			if (!montado && !e2_solido(x, y - 8) && !e2_solido(x, y - 20))
			{
				kp_estado(KE_CREA_BOLA)
				kp_pose(KA_SALTO)
				base = y
				exit
			}
			if (kp_ataca()) exit
			if (!montado)
			{
				kp_estado(KE_ANDA)
				kp_pose(KA_ANDA)
				vxd = kp_lado_anda(1)
				meta = irandom_range(8, 32)
				exit
			}
			vxd = kp_lado_anda(1)
			if (vxd == 0) { kp_espera_larga(); exit }
			if (wings) { kp_estado(KE_BOTE); cta = 0; apl = 0; aplt = 1; exit }
			kp_estado(KE_AVISO_BOLA)
			kp_pose(KA_BOLA)
			exit
		case 4:
			if (acciones <= 0 && tiempo <= 0)
			{
				kp_estado(mojado ? KE_TEMBLOR_SUBE : KE_TEMBLOR_PRE)
				kp_pose(mojado ? KA_TEMBLOR1 : KA_PRESALTO)
				if (mojado) kp_morton_sube()
				exit
			}
			acciones--
			if (jug != noone && abs(jug.x - x) > 160) { saltos = 0; if (kp_ataca()) exit }
			break
		case 5:
			if (kp_ataca_roy()) exit
			if (kp_cavable())
			{
				kp_estado(KE_CAVA)
				kp_pose(KA_CAVA)
				exit
			}
			break
		default:
			if (kp_ataca()) exit
	}
	_enc = (kp_no_vale(1) && kp_no_vale(-1))
	if (_enc && kp_vacio(1) && kp_vacio(-1) && quien != 6) { kp_espera_larga(); saltos = 0; exit }
	kp_estado(KE_PRESALTO)
	kp_pose(KA_PRESALTO)
}
function kp_lado_anda(_c)
{
	var _d = choose(-1, 1)
	if (abs(x - casa) >= 92) _d = (casa > x) ? 1 : -1
	if (kp_pared(_d) > 1 || kp_vacio(_d, 1, 1 + montado))
	{
		if (kp_pared(-_d) > 1 || kp_vacio(-_d, 1, 1 + montado)) return 0
		return -_d
	}
	return _d
}
function kp_lanza()
{
	var _vx = 0.8, _vy = 5, _k = 0.8, _kx = 1, _d, _h
	gsube = 0.23
	if (wings) { _vx = 0.3; gsube = 0.1; _kx = 0.75 }
	switch (quien)
	{
		case 0: if (vida == 1) { _vx = wings ? 0.3 : 0.7; _vy = wings ? 5.6 : 6 } break
		case 1: _vx = 0.8; _vy = 4; gsube = 0.1875; break
		case 4:
			if (wings) { _vx = 0.9 + 0.1 * (4 - vida); _vy = (vida >= 3) ? 6.2 : ((vida == 2) ? 7.4 : 7.7); gsube = (vida >= 3) ? 0.45 : 0.5; _k = 0.86 }
			else { _vx = 0.4 + 0.3 * (4 - vida); _vy = (vida >= 3) ? 3.8 : ((vida == 2) ? 4.9 : 5.8); gsube = 0.25 + 0.05 * (4 - vida); _k = 0.85 }
			break
		case 5: _vx = 0.8; _vy = wings ? 7 : 5.5; gsube = 0.35; _k = 0.83; break
		case 6: _vx = wings ? 0.5 : 0.3; _vy = wings ? 4.4 : 4; gsube = 0.08; _k = 0.83; break
	}
	_d = kp_lado(96)
	if (_d != 0 && quien != 6 && quien != 4)
	{
		_h = kp_pared(_d)
		if (_h > 0)
		{
			var _ev = [2.1, 3, 3.2, 3.9, 4.3, 4.7, 5.1, 5.4, 5.7, 5.7]
			if (wings) _vy = _ev[_h - 1]
			else _vy = (quien == 5) ? (4 + 1.5 * (_h > 1)) : 2 + _h
		}
	}
	if (mojado) { _vy *= _k; _vx *= _kx }
	vxo = _vx * _d
	vspeed = -_vy
	kp_estado(KE_SALTO)
	kp_pose(KA_SALTO)
	suelo = false
}

// ---------- Paso ----------

function kp_empezar()
{
	casa = x
	al = 28 * esc
	an = 10 * esc
	firehitpoints = 5 * esc
	rb = (global.apariencia == 3) ? 12 : 8
	big = (esc == 2)
	dibx = direct
	kp_cuerpo()
	kp_estado(KE_CAE)
	switch (global.apariencia)
	{
		case 0: sprite_wings = spr_SMB_wings; break
		case 1: sprite_wings = spr_SMB3_wings; break
		case 2: sprite_wings = spr_wings; break
		case 3: sprite_wings = spr_NSMBU_wings_enemigos; break
	}
}
// Se vuelve hacia el jugador tras 10 pasos con él al otro lado
function kp_mirar()
{
	if (jug == noone || sign(jug.x - x) == direct || jug.x == x) { otro_lado = 0; exit }
	otro_lado++
	if (otro_lado > 10) { direct = -direct; otro_lado = 0 }
}
function kp_paso()
{
	if (est == -1) kp_empezar()
	jug = instance_nearest(x, y, obj_mario)
	mojado = e2_lento()
	if (instance_exists(obj_lava_water) && !e2_mata_liquido() && y + al > obj_lava_water.y + 8) mojado = true
	swimming = mojado
	if (y > room_height + 64) { instance_destroy(); exit }
	te++
	tp += vela
	if (prot > 0) prot--
	if (bloq > 0) bloq--
	if (tiempo > 0) tiempo--
	if (cooldown > 0) { if (cooldown == 6) destello = 0.3; cooldown-- }
	destello = max(0, destello - 0.07)
	if (apl >= 0) { aplt++; if (aplt > ((apl == 0) ? 20 : 15)) apl = -1 }
	if (wings) wings_anim += (global.apariencia == 3) ? 0.5 : 0.12
	dibx = (global.apariencia == 3) ? e2_acerca(dibx, direct, 0.15) : direct
	var _g = 0.1875, _max = 4, _d, _i, _t
	if (est == KE_MUERE)
	{
		vspeed = min(vspeed + 0.24375 * (mojado ? 0.75 : 1), 4)
		giro += (mojado ? 8.4 : 16.9) * lado
		stomp = -1
		hardness = 100
		if (y > vista_aba() + 64) instance_destroy()
		exit
	}
	if (instance_exists(obj_lava_water) && e2_mata_liquido() && y + al > obj_lava_water.y + 4)
	{
		if (global.apariencia != 0) instance_create(x, obj_lava_water.y - 26, (global.bg_level == "forest") ? obj_splash_posion : obj_splash_lava)
		stomp = -1
		hardness = 100
		muerto = true
		kp_pose(KA_DANO)
		hspeed = 0
		vspeed = 0.6
		if (y > obj_lava_water.y + 24) instance_destroy()
		exit
	}
	hardness = (kp_dentro() || prot > 0) ? 99 : 0
	stomp = (est == KE_DANO || est == KE_BAJO_TIERRA || est == KE_CAVA) ? -1 : 0
	switch (est)
	{
		case KE_CAE:
			vxo = 0
			kp_pose(KA_CAE)
			if (paracaidas) { _g = 0.1; _max = 0.4 }
			break
		case KE_ESPERA:
			vxo = 0
			kp_pose(montado ? KA_BOLA : KA_QUIETO)
			kp_mirar()
			if (espera > 0) espera--
			break
		case KE_PRESALTO: vxo = 0; break
		case KE_SALTO:
			if (vspeed < 0) _g = gsube
			if (quien == 6)
			{
				_g = mojado ? 0.12 : 0.08
				if (y < vista_y() + 16 && vspeed < 0) vspeed = clamp(vspeed * (wings ? 0.8 : 0.9), -1, -0.1)
			}
			if (quien == 4) _max = 6
			kp_mirar()
			break
		case KE_POSA: vxo = 0; break
		case KE_DANO: vxo = 0; if (vspeed < 0) vspeed = 0; break
		case KE_ENTRA: vxo = 0; break
		case KE_CONCHA: vxo = 0; break
		case KE_CONCHA_SALTA: _g = 0.1875; break
		case KE_CONCHA_RUEDA:
			cta = min(cta + 0.01, 0.06)
			if (te mod 8 == 0 && jug != noone) direct = (jug.x > x) ? 1 : -1
			vxo = e2_acerca(vxo, 3 * direct, cta)
			if (suelo && vxo != 0 && kp_vacio(sign(vxo), 2, 3)) vxo = e2_acerca(vxo, 0, 0.4)
			break
		case KE_CARGA: case KE_ATACA: vxo = 0; break
		default: _t = kp_propio(); if (_t == -1) exit; _g = global.kp_g; _max = global.kp_max
	}
	if (mojado && _g > 0 && vspeed > 0) _max = min(_max, 1.5)
	kp_fisica(_g, _max)
	// Lo que pasa después de moverse
	switch (est)
	{
		case KE_CAE:
			if (suelo)
			{
				paracaidas = 0
				kp_a_espera()
			}
			break
		case KE_ESPERA:
			if (suelo && espera <= 0) kp_elige()
			break
		case KE_PRESALTO:
			if (te >= kp_dura(KA_PRESALTO)) kp_lanza()
			break
		case KE_SALTO:
			if (techo && te < 16) bloq = 60
			if (quien == 6 && (vspeed >= 0 || techo)) { kp_ludwig_aletea(); break }
			if (suelo) { kp_estado(KE_POSA); kp_pose(KA_POSA) }
			break
		case KE_POSA:
			if (te >= kp_dura(KA_POSA)) kp_a_espera()
			break
		case KE_DANO:
			if (te >= 60)
			{
				if (vida <= 0) { kp_morir(); break }
				kp_estado(KE_ENTRA)
				kp_pose(KA_ENTRA)
				vspeed = mojado ? -2 : -4
			}
			break
		case KE_ENTRA:
			if (te >= kp_dura(KA_ENTRA)) kp_a_concha()
			break
		case KE_CONCHA:
			if (suelo)
			{
				if (cta == 0 && prevhspeed >= 1) { vspeed = -prevhspeed * 0.5 }
				espera++
				if (te == 1) espera = 0
			}
			if (te >= 100 && suelo)
			{
				if (global.apariencia == 3) { kp_estado(KE_CONCHA_RUEDA); vxo = 0 }
				else
				{
					saltos = irandom_range(1, 3)
					kp_concha_salto(true)
				}
			}
			break
		case KE_CONCHA_SALTA:
			if (pared != 0) vxo = -vxo
			if ((suelo && te > 2) || te > 120)
			{
				saltos--
				if (saltos > 0) kp_concha_salto(false)
				else kp_salir_concha()
			}
			break
		case KE_CONCHA_RUEDA:
			if (pared != 0 && suelo)
			{
				if (kp_pared(pared) <= 1) vspeed = -2.85
				else { vxo = -vxo * 0.5; direct = -direct }
			}
			if (te > 300 || (te > 60 && jug != noone && abs(jug.x - x) > 128 && sign(jug.x - x) != sign(vxo) && vxo != 0)) if (suelo) kp_salir_concha()
			break
		case KE_CARGA:
			if (tp >= kp_dura(KA_LEVANTA)) kp_pose(montado ? KA_CARGA_BOLA : KA_CARGA)
			if (te >= carga_n)
			{
				_i = cta
				kp_estado(KE_ATACA)
				cta = _i
				pose = -1
				kp_pose(montado ? KA_LANZA_BOLA : KA_LANZA)
			}
			break
		case KE_ATACA:
			if (quien == 2 && te == ((global.apariencia == 3) ? 5 : 1) && suelo) vspeed = mojado ? -3.2 : -4
			if (!hecho && te >= kp_paso_disparo())
			{
				hecho = true
				kp_dispara()
				disp--
			}
			if (te >= kp_dura(montado ? KA_LANZA_BOLA : KA_LANZA))
			{
				_i = cta + 1
				if (disp > 0)
				{
					kp_estado(KE_CARGA)
					cta = _i
					kp_pose(montado ? KA_LEVANTA_BOLA : KA_LEVANTA)
				}
				else
				{
					kp_a_espera()
					if (irandom(9) == 0) espera = irandom(19)
				}
			}
			break
		default: kp_propio_fin()
	}
	if (est == KE_CARGA && te == 0) carga_n = kp_carga()
	prevhspeed = vspeed
	sprite_index = kp_sprite(quien)
	image_index = kp_cuadro(quien, pose, tp)
}
function kp_concha_salto(_primero)
{
	var _d = choose(-1, 1), _v = 1, _dx = 64
	if (jug != noone)
	{
		_dx = abs(jug.x - x)
		if (_primero) _d = (jug.x > x) ? 1 : -1
	}
	if (_dx >= 64) _v = random_range(1, 1.2)
	else if (_dx >= 32) _v = random_range(0.8, 1)
	else _v = random_range(0.5, 0.8)
	if (kp_vacio(_d) || kp_pared(_d) > 3)
	{
		_d = -_d
		if (kp_vacio(_d) || kp_pared(_d) > 3) _d = 0
	}
	kp_estado(KE_CONCHA_SALTA)
	vxo = _d * _v * (mojado ? 0.5 : 1)
	vspeed = mojado ? -4.5 : -5
}
function kp_salir_concha()
{
	kp_cuerpo()
	kp_estado(KE_SALE)
	vxo = 0
	if (jug != noone && jug.x != x) direct = sign(jug.x - x)
	if (global.apariencia == 3) kp_pose(KA_SALE)
	else
	{
		kp_pose(KA_SALTO)
		vspeed = mojado ? -1 : -2
		if (!kp_vacio(direct, 2, 3)) vxo = (mojado ? 0.4 : 0.8) * direct
	}
	saltos = irandom_range(1, 2)
	huye = (global.apariencia == 3)
	acciones = 0
	tiempo = 0
}

// ---------- Estados propios de cada uno ----------

function kp_cavable()
{
	var _p = y + al + 4
	if (!e2_solido(x - an + 4, _p) || !e2_solido(x + an - 4, _p)) return false
	return (collision_point(floor(x), floor(_p), obj_physicssolid, true, true) == noone && collision_point(floor(x), floor(_p), obj_slopeparent, true, true) == noone)
}
function kp_ataca_roy()
{
	if (hecho_roy) { hecho_roy = false; saltos = 0; return kp_ataca() }
	return false
}
// Busca sitio para salir. Devuelve true si lo ha encontrado (x, y ya puestos)
function kp_roy_busca()
{
	var _vx = logica_x(), _vy = vista_y(), _vw = vista_w(), _vh = vista_h(), _n, _cx, _f, _k, _ok
	for (_n = 0; _n < 10; _n++)
	{
		_cx = 16 * irandom_range(ceil((_vx + 32) / 16), floor((_vx + _vw - 32) / 16))
		if (por_techo && jug != noone)
		{
			if (cta < 3) _cx = 16 * round(jug.x / 16)
			else if (cta < 12) _cx = 16 * (round(jug.x / 16) + irandom_range(-2, 2))
		}
		if (_cx < an || _cx > room_width - an) continue
		var _c = []
		for (_f = 16 * ceil((_vy + 32) / 16); _f <= _vy + _vh - 16; _f += 16)
		{
			_ok = true
			if (por_techo)
			{
				if (!e2_solido(_cx - 8, _f - 8) || !e2_solido(_cx + 8, _f - 8)) continue
				for (_k = 0; _k < 4 + esc; _k++) if (e2_solido(_cx - 8, _f + 8 + 16 * _k) || e2_solido(_cx + 8, _f + 8 + 16 * _k)) { _ok = false; break }
				if (_ok)   // y tiene que haber suelo donde caer
				{
					_ok = false
					for (_k = 4 + esc; _f + 16 * _k < room_height; _k++) if (e2_solido(_cx - 8, _f + 8 + 16 * _k) || e2_solido(_cx + 8, _f + 8 + 16 * _k)) { _ok = true; break }
				}
			}
			else
			{
				if (!e2_solido(_cx - 8, _f + 8) || !e2_solido(_cx + 8, _f + 8)) continue
				for (_k = 0; _k < 2 * esc; _k++) if (e2_solido(_cx - 8, _f - 8 - 16 * _k) || e2_solido(_cx + 8, _f - 8 - 16 * _k)) { _ok = false; break }
				if (_ok && jug != noone && abs(jug.x - _cx) < 48 && jug.bbox_bottom > _f - 64 && jug.bbox_bottom < _f + 24) _ok = false
				if (_ok && collision_point(_cx, _f + 8, obj_physicssolid, true, true) != noone) _ok = false
			}
			if (_ok) array_push(_c, _f)
		}
		if (array_length(_c) > 0)
		{
			_f = _c[irandom(array_length(_c) - 1)]
			x = _cx
			if (por_techo) y = _f
			else y = _f - al
			return true
		}
	}
	return false
}
function kp_ludwig_aletea()
{
	var _dx = 0
	if (wings) { kp_estado(KE_ALETEA_ALAS); meta = 110; cta = 350; disp = 2; centro = x; pausa = irandom_range(10, 25) }
	else
	{
		kp_estado(KE_ALETEA)
		cta = 210
		if (jug != noone && sign(jug.x - x) == direct && kp_pared(direct) == 0)
		{
			vxo = 0
			_dx = clamp(abs(jug.x - x) / 60, 0.25, 2) * direct
			meta = 160
		}
		else
		{
			vxo = 0.3 * direct
			_dx = 2 * direct
			meta = 120
		}
	}
	vxd = _dx
	base = y
	fase = 0
	vspeed = 0
	kp_pose(KA_ALETEA)
}
function kp_morton_sube()
{
	acciones = irandom_range((vida >= 3) ? 2 : 1, (vida == 1) ? 2 : 3)
	tiempo = (global.apariencia == 3) ? (180 + 50 * acciones) : (130 + 40 * acciones)
	vspeed = wings ? -7 : -6
	if (mojado) vspeed *= 0.86
	fintas = wings ? irandom((vida == 1) ? 3 : 2) : 0
	kp_estado(KE_TEMBLOR_SUBE)
	kp_pose(KA_TEMBLOR1)
	suelo = false
}
// Terremoto: los jugadores que están en el suelo se quedan aturdidos 80 pasos
function kp_terremoto()
{
	snd3dw_play(scr_snd_thwomp(), 0, false)
	if (instance_exists(obj_levelmanager)) with (obj_levelmanager) alarm[11] = 1
	if (instance_exists(obj_mario) && obj_mario.state < 2)
	{
		with (mj_cual(true)) repeat (mj_cargar())
		{
			if (gravity == 0 && vspeed == 0)
			{
				if (!instance_exists(obj_shake_mario)) instance_create(x, y + 5, obj_shake_mario)
				shake = 1
				stuntime = 80
				hspeed = 0
				disablecontrols = 1
			}
		}
	}
	instance_create(bbox_left - 8, y + al - 8, obj_smoke)
	instance_create(bbox_right - 8, y + al - 8, obj_smoke)
}
// Antes de moverse. Deja la gravedad y la caída máxima en global.kp_g / kp_max; -1 = ya está todo hecho
function kp_propio()
{
	var _d, _t, _a
	global.kp_g = 0.1875
	global.kp_max = 4
	switch (est)
	{
		case KE_SALE: break
		case KE_ANDA:
			vela = (quien == 1) ? 2 : 1
			if (vxd != 0) direct = vxd
			if (quien == 1) vxo = suelo ? e2_acerca(vxo, vxd * (wings ? 1.5 : 1), 0.02) : vxo
			else vxo = vxd * (wings ? 0.75 : 0.5)
			meta -= abs(hspeed)
			break
		case KE_ALETEA: case KE_ALETEA_ALAS:
			cta--
			meta--
			var _al = (est == KE_ALETEA_ALAS), _m = mojado ? 0.5 : 1, _am = _al ? 8 : 24
			if (_al)
			{
				vxd = direct
				if (abs(x - centro) > 48) { if (sign(x - centro) == direct) direct = -direct }
				if (pared != 0) direct = -pared
				vxo = e2_acerca(vxo, direct, 0.04)
				if (disp > 0)
				{
					pausa--
					if (pausa == 0) kp_pose(KA_LEVANTA_HB)
					if (pausa == -12) kp_pose(KA_CARGA_HB)
					if (pausa == -40) { pose = -1; kp_pose(KA_LANZA_HB) }
					if (pausa == -40 - ((global.apariencia == 3) ? 12 : 3))
					{
						kp_dispara()
						disp--
					}
					if (pausa < -40 - 28) { pausa = irandom_range(10, 25); kp_pose(KA_ALETEA) }
				}
				else if (pose != KA_ALETEA && tp > 28) kp_pose(KA_ALETEA)
			}
			else
			{
				if (pared != 0 || (direct == 1 && x > logica_x() + vista_w() - 24) || (direct == -1 && x < logica_x() + 24) || meta == 0)
				{
					direct = (pared != 0) ? -pared : -direct
					vxd = 2 * direct
					if (meta <= 0) meta = 120
				}
				vxo = e2_acerca(vxo, vxd, 0.05)
			}
			fase += (_al ? 5 : 4) * _m
			vspeed = _am * dsin(fase) - (y - base)
			if (vspeed < 0 && e2_solido(x, y + vspeed)) { vspeed = 0; base = y - _am * dsin(fase) }
			global.kp_g = 0
			break
		case KE_ALETEA_FIN:
			vxo = e2_acerca(vxo, 0, 0.2)
			break
		case KE_TEMBLOR_PRE: vxo = 0; break
		case KE_TEMBLOR_SUBE:
			vxo = 0
			if (vspeed < 0) global.kp_g = mojado ? 0.15 : (wings ? 0.195 : 0.17)
			break
		case KE_TEMBLOR_AVISA:
			vxo = 0
			vspeed = 0
			global.kp_g = 0
			giro = max(-360, -36 * te) * direct
			break
		case KE_TEMBLOR_CAE:
			vxo = 0
			global.kp_g = wings ? 0.3 : 0.45
			global.kp_max = 6
			break
		case KE_TEMBLOR: vxo = 0; break
		case KE_FINTA:
			vxo = 0
			global.kp_g = 0.3
			global.kp_max = 6
			break
		case KE_FINTA_FIN:
			vxo = 0
			global.kp_g = 0
			vspeed = -0.8
			break
		// Roy, bajo tierra
		case KE_CAVA: case KE_ASOMA: case KE_MIRA: case KE_ESCONDE: case KE_APARECE:
			vxo = 0
			break
		case KE_BAJO_TIERRA:
			hspeed = 0
			vspeed = 0
			if (te >= espera)
			{
				cta++
				if (cta mod 4 == 0) por_techo = !por_techo
				if (kp_roy_busca())
				{
					falsas--
					if (vida == 1 && falsas < 0 && !por_techo) kp_estado(KE_APARECE)
					else kp_estado(KE_ASOMA)
					pose = -1
					kp_pose((est == KE_APARECE) ? KA_APARECE : KA_ASOMA)
					prot = 6
					snd3dw_play(scr_snd_kick(), 0, false)
				}
			}
			return -1
		case KE_TECHO:
			hspeed = 0
			vspeed = 0
			kp_pose(KA_QUIETO)
			if (te >= 30) { kp_estado(KE_TECHO_CAE); giro = 180 }
			break
		case KE_TECHO_CAE:
			vxo = 0
			_t = 8
			for (_d = 0; _d < 12; _d++) if (kp_firme(x, y + al + 8 + 16 * _d)) break
			_t = max(1, sqrt(max(1, 2 * (16 * _d + 8) / 0.1875)) - vspeed / 0.1875)
			giro = max(0, giro - giro / _t)
			kp_pose(KA_TEMBLOR2)
			break
		case KE_APARECE_ALAS:
			vxo = 0
			global.kp_g = 0.1
			break
		case KE_FLOTA:
			vxo = 0
			vspeed = -0.5 * dcos(5 * te)
			global.kp_g = 0
			break
		// Lemmy y su bola
		case KE_CREA_BOLA:
			vxo = 0
			_a = (global.apariencia == 3) ? 40 : 30
			vspeed = base - ((global.apariencia == 3) ? 30 : 20) * esc * dsin(129.6 * min(te, _a) / _a) - y
			global.kp_g = 0
			hspeed = 0
			if (te > 15) bola_e = min(1, bola_e + 0.2)
			if (te >= _a)
			{
				y = base
				vspeed = 0
				al = 28 * esc
				montado = true
				bola_e = 1
				kp_cuerpo()
				apl = 0
				aplt = 0
				kp_estado(KE_CAE)
			}
			return -1
		case KE_AVISO_BOLA:
			vxo = 0
			bola_a -= 4 * vxd
			kp_mirar()
			break
		case KE_RUEDA:
			vxo = suelo ? vxd : e2_acerca(vxo, 0, 0.03)
			meta -= abs(hspeed)
			bola_a -= radtodeg(hspeed / (rb * esc))
			kp_mirar()
			break
		case KE_FRENA:
			vxo = e2_acerca(vxo, 0, 0.5)
			bola_a -= radtodeg(hspeed / (rb * esc))
			break
		case KE_BOTE:
			global.kp_g = 0.1
			bola_a -= radtodeg(hspeed / (rb * esc))
			kp_mirar()
			break
	}
	return 0
}
// Después de moverse
function kp_propio_fin()
{
	var _t, _d
	switch (est)
	{
		case KE_SALE:
			if (global.apariencia == 3)
			{
				if (te == ((quien == 2 || quien == 5) ? 30 : 20)) vspeed = mojado ? -1 : -2
				if (te >= kp_dura(KA_SALE)) kp_a_espera()
			}
			else if (suelo && te > 2) { kp_estado(KE_POSA); kp_pose(KA_POSA) }
			break
		case KE_ANDA:
			if (pared != 0 && suelo && kp_pared(pared) == 1) vspeed = mojado ? -2 : -2.5
			else if (suelo && (vxd == 0 || meta <= 0 || te > ((quien == 1) ? 60 : 120) || pared != 0 || kp_vacio(vxd, 1, 1) || abs(x - casa) > 96 && sign(x - casa) == vxd))
			{
				// No se reinicia en cada paseo: con la cuenta a cero, el siguiente turno ya dispara
				if (bloq <= 0 && saltos > 0) bloq = (vida >= 3) ? 100 : ((vida == 2) ? 80 : 60)
				kp_a_espera()
			}
			break
		case KE_ALETEA: case KE_ALETEA_ALAS:
			if (suelo && te > 4) { kp_estado(KE_POSA); kp_pose(KA_POSA); break }
			if (cta <= 0 || (est == KE_ALETEA && cta <= 169 && jug != noone && abs(jug.x - x) < 4))
			{
				if (!kp_vacio(0, 1, 12)) { kp_estado(KE_ALETEA_FIN); kp_pose(KA_ALETEA_FIN) }
			}
			break
		case KE_ALETEA_FIN:
			if (suelo) { kp_estado(KE_POSA); kp_pose(KA_POSA) }
			break
		case KE_TEMBLOR_PRE:
			if (te >= kp_dura(KA_PRESALTO)) kp_morton_sube()
			break
		case KE_TEMBLOR_SUBE:
			if (vspeed >= 0 || techo) { kp_estado(KE_TEMBLOR_AVISA); kp_pose(KA_TEMBLOR2); base = y }
			break
		case KE_TEMBLOR_AVISA:
			if (te >= 20)
			{
				vspeed = 0
				if (fintas > 0) { fintas--; kp_estado(KE_FINTA) }
				else kp_estado(KE_TEMBLOR_CAE)
				kp_pose(KA_TEMBLOR2)
			}
			break
		case KE_TEMBLOR_CAE:
			if (suelo)
			{
				kp_terremoto()
				kp_estado(KE_TEMBLOR)
				kp_pose(KA_TEMBLOR_FIN)
			}
			break
		case KE_TEMBLOR:
			if (te == ((global.apariencia == 3) ? 6 : 1)) for (_d = -1; _d <= 1; _d += 2)
			{
				_t = instance_create(x + _d * 4, y + al - 5 * esc, obj_koop_bala)
				_t.tipo = 3
				_t.quien = quien
				_t.esc = esc
				_t.direct = _d
				_t.duena = id
				with (_t) kb_empezar()
			}
			if (te >= kp_dura(KA_TEMBLOR_FIN)) kp_a_espera()
			break
		case KE_FINTA:
			if (te >= 10 || suelo) { kp_estado(KE_FINTA_FIN) }
			break
		case KE_FINTA_FIN:
			if (te >= 40 || y <= base) { vspeed = 0; kp_estado(KE_TEMBLOR_AVISA) }
			break
		case KE_CAVA:
			if (te >= kp_dura(KA_CAVA))
			{
				kp_estado(KE_BAJO_TIERRA)
				espera = 60
				falsas = 0
				if (wings) falsas = irandom((vida == 1) ? 3 : 2)
				por_techo = (irandom(2) == 0)
			}
			break
		case KE_ASOMA:
			vela = (vida >= 3) ? 1 : 1.5
			if (tp >= kp_dura(KA_ASOMA))
			{
				if (vida == 1) { kp_roy_sale(); break }
				kp_estado(KE_MIRA)
				kp_pose(KA_MIRA)
			}
			break
		case KE_MIRA:
			vela = (vida >= 3) ? 1 : 1.5
			if (tp >= kp_dura(KA_MIRA)) kp_roy_sale()
			break
		case KE_ESCONDE:
			vela = (vida >= 3) ? 1 : 1.5
			if (tp >= kp_dura(KA_ESCONDE))
			{
				kp_estado(KE_BAJO_TIERRA)
				espera = 40
				por_techo = (irandom(2) == 0)
			}
			break
		case KE_APARECE:
			kp_mirar()
			if (te >= kp_dura(KA_APARECE)) { hecho_roy = true; kp_a_espera() }
			break
		case KE_TECHO_CAE:
			if (suelo)
			{
				giro = 0
				kp_terremoto()
				kp_estado(KE_TEMBLOR)
				te = 10
				kp_pose(KA_TEMBLOR_FIN)
				hecho_roy = true
			}
			break
		case KE_APARECE_ALAS:
			if (vspeed >= 0) { kp_estado(KE_FLOTA); kp_pose(KA_LEVANTA); disp = 1; espera = irandom_range(10, 19) + 10 * (vida - 1) }
			break
		case KE_FLOTA:
			_t = espera + 15 + 5 * vida
			if (te == espera) kp_pose(KA_CARGA)
			if (te == _t) { pose = -1; kp_pose(KA_LANZA) }
			if (te == _t + kp_paso_disparo()) kp_dispara()
			if (te > _t + 25) { vspeed = 0; kp_estado(KE_SALTO); kp_pose(KA_SALTO) }
			break
		case KE_AVISO_BOLA:
			if (te >= 60)
			{
				kp_estado(KE_RUEDA)
				meta = irandom_range(32, 80)
			}
			break
		case KE_RUEDA:
			if (pared != 0 && suelo && kp_pared(pared) == 1) vspeed = -2.75
			else if (suelo && (pared != 0 || meta <= 0 || te > 120 || kp_vacio(vxd, 1, 2))) kp_estado(KE_FRENA)
			break
		case KE_FRENA:
			if (vxo == 0) kp_a_espera()
			break
		case KE_BOTE:
			if (pared != 0) vxo = -vxo
			if (suelo)
			{
				if (te == 1 || cta < 0)
				{
					cta = abs(cta) + 1
					apl = 0
					aplt = 0
					if (cta > 3) { vxo = 0; kp_a_espera(); break }
					vspeed = -2
					vxo = kp_vacio(vxd, 1, 2) ? 0 : 0.75 * vxd
				}
				else cta = -cta
			}
			break
	}
}
function kp_roy_sale()
{
	if (falsas >= 0 && wings) { kp_estado(KE_ESCONDE); kp_pose(KA_ESCONDE); exit }
	if (por_techo) { kp_estado(KE_TECHO); giro = 180; kp_pose(KA_QUIETO); exit }
	if (wings) { kp_estado(KE_APARECE_ALAS); kp_pose(KA_SALTO); vspeed = -2.8; exit }
	kp_estado(KE_APARECE)
	kp_pose(KA_APARECE)
}

// ---------- Dibujar ----------

// Aplastamiento de la bola al botar (curva de SMM2: rebote que se apaga en 20 pasos)
function kp_aplasta()
{
	if (apl < 0) return 0
	if (apl == 1) { var _u = aplt / 15; return _u - _u * _u }
	return 0.127 * exp(-3 * aplt / 20) * dsin(aplt * 45)
}
function kp_pintar(_dx, _dy, _c, _a)
{
	if (est == KE_BAJO_TIERRA) exit
	var _pie = y + al, _s = 1 + destello, _px = suave(x) + _dx, _py = _pie + _dy, _dir = dibx * esc * _s, _q = kp_aplasta(), _an = giro, _sy = esc * _s
	if (montado || est == KE_CREA_BOLA)
	{
		var _r = rb * esc, _bs = (global.apariencia == 3) ? spr_NSMBU_koop_bola : spr_koop_bola
		if (est == KE_CREA_BOLA) _r *= bola_e
		if (_r > 0)
		{
			var _suelo = (est == KE_CREA_BOLA) ? (base + 28 * esc + _dy) : _pie + _dy, _e = _r / 12
			if (global.apariencia != 3) _e = _r / 9
			if (global.apariencia == 3) draw_sprite_ext(_bs, (((-bola_a) mod 360 + 360) mod 360) div 30, _px, _suelo - _r * (1 - _q), _e * (1 + _q), _e * (1 - _q), 0, _c, _a)
			else draw_sprite_ext(_bs, global.apariencia, _px, _suelo - _r * (1 - _q), _e * (1 + _q), _e * (1 - _q), bola_a, _c, _a)
		}
		if (montado) _py -= 2 * _r * (1 - _q)
	}
	if (est == KE_TECHO || ((est == KE_ASOMA || est == KE_MIRA || est == KE_ESCONDE) && por_techo))
	{
		_py = y + _dy
		_an = 0
		_sy = -_sy
	}
	if (est == KE_CAVA && global.apariencia != 3)
	{
		// Se encoge mientras se hunde
		_sy *= clamp(1 - (te - 29) / 15, 0, 1)
	}
	if (_an != 0)
	{
		// Gira por el centro del cuerpo
		var _h = 14 * esc
		_px += lengthdir_x(_h, _an - 90)
		_py += lengthdir_y(_h, _an - 90) - _h
	}
	draw_sprite_ext(sprite_index, image_index, _px, _py, _dir, _sy, _an, _c, _a)
}
function kp_dibujar()
{
	kp_pintar(0, 0, c_white, 1)
	if (est == KE_BAJO_TIERRA) exit
	if (wings == 1 && est != KE_ASOMA && est != KE_MIRA && est != KE_ESCONDE && est != KE_CAVA) draw_sprite_ext(sprite_wings, wings_anim, x - 12 * direct * esc, y - 10 * esc, direct * esc, esc, 0, c_white, 1)
	if (paracaidas == 1) draw_sprite_ext(spr_paracaidas, global.apariencia, x, y, esc, esc, 0, c_white, 1)
}

// ---------- Lo que lanzan ----------
// tipo: 0 magia (fuego en NSMBU) 1 anillo de Wendy 2 bola de Lemmy 3 fuego de Morton

function kb_crear()
{
	tipo = 0
	quien = 0
	esc = 1
	direct = 1
	duena = noone
	te = 0
	fin = 0
	image_speed = 0
	gravity = 0
	px0 = x
	py0 = y
	fuera = 0
	rec = 0
	apl = -1
	cayendo = false
	sprite_index = spr_koop_magia
	mask_index = spr_koop_magia
}
function kb_empezar()
{
	var _w = 3, _h = 6
	if (global.apariencia == 3) { _w = 8; _h = 8 }
	if (tipo == 1) { _w = (global.apariencia == 3) ? 20 : 15; _h = _w }
	if (tipo == 2) { _w = 20; _h = 20 }
	if (tipo == 3) { _w = 16; _h = 16; fx = direct; fy = 0; ix = 0; iy = 1 }
	image_xscale = _w * esc / 16
	image_yscale = _h * esc / 16
	px0 = x
	py0 = y
}
function kb_paso()
{
	te++
	var _m = e2_lento() ? 0.5 : 1, _r = 8 * esc, _fuera = (x < logica_x() - 32 || x > logica_x() + vista_w() + 32 || y < vista_y() - 48 || y > vista_y() + vista_h() + 48)
	fuera = _fuera ? fuera + 1 : 0
	if (fin > 0) { fin--; if (fin == 0) { instance_destroy(); exit } }
	switch (tipo)
	{
		case 0:
			if (fuera > 1) instance_destroy()
			break
		case 1:   // rebota siempre a 45 grados
			_r = 8 * esc
			if (e2_solido(x + sign(hspeed) * (_r + 1), y)) hspeed = -hspeed
			if (vspeed > 0 && (e2_pisable(x, y + _r + 1) || collision_point(floor(x), floor(y + _r + 1), obj_slopeparent, true, true) != noone)) vspeed = -vspeed
			else if (vspeed < 0 && e2_solido(x, y - _r - 1)) vspeed = -vspeed
			if (te > 1200 || fuera > 120) instance_destroy()
			break
		case 2:   // bota sin parar
			if (fuera > 30) { instance_destroy(); exit }
			if (cayendo) { vspeed = min(vspeed + 0.24375, 4); break }
			vspeed = min(vspeed + 0.1, 4)
			_r = ((global.apariencia == 3) ? 12 : 7.9) * esc
			if (apl >= 0) { apl++; if (apl > 20) apl = -1 }
			if (e2_solido(x + direct * (_r + 1), y)) { cayendo = true; hspeed = -0.1 * direct; vspeed = -1; hurt = 0; break }
			if (vspeed < 0 && e2_solido(x, y - _r + vspeed)) vspeed = 0
			if (vspeed > 0)
			{
				for (var _i = 0; _i <= ceil(vspeed); _i++)
				{
					if (e2_pisable(x, y + _r + _i) || collision_point(floor(x), floor(y + _r + _i), obj_slopeparent, true, true) != noone)
					{
						y += _i
						vspeed = (esc == 2) ? -3.8 : -3.3
						if (_m < 1) vspeed *= 0.6
						apl = 0
						break
					}
				}
			}
			image_angle -= radtodeg(hspeed / _r)
			break
		case 3:   // por el suelo, sube paredes y dobla las esquinas
			_r = 4 * esc
			if (e2_solido(x + fx * (_r + 1), y + fy * (_r + 1)))
			{
				var _nx = -ix, _ny = -iy
				ix = fx
				iy = fy
				fx = _nx
				fy = _ny
				if (e2_solido(x + fx * (_r + 1), y + fy * (_r + 1)) && e2_solido(x - fx * (_r + 1), y - fy * (_r + 1))) { instance_destroy(); exit }
			}
			else if (!e2_pisable(x + ix * (_r + 3), y + iy * (_r + 3)))
			{
				if (e2_solido(x + ix * (_r + 3) - fx * 5, y + iy * (_r + 3) - fy * 5))
				{
					x += fx * (_r - 1) + ix * (_r + 2)
					y += fy * (_r - 1) + iy * (_r + 2)
					var _ox = fx, _oy = fy
					fx = ix
					fy = iy
					ix = -_ox
					iy = -_oy
				}
			}
			hspeed = 1.5 * _m * fx
			vspeed = 1.5 * _m * fy
			rec += 1.5 * _m
			if (rec > 500 || fuera > 120) instance_destroy()
			break
	}
}
function kb_pintar(_dx, _dy, _c, _a)
{
	var _n = (global.apariencia == 3), _x = x + _dx, _y = y + _dy, _i, _d, _e
	if (fin > 0 && (fin div 4) mod 2 == 0) exit
	switch (tipo)
	{
		case 0:
			if (_n)
			{
				draw_sprite_ext(spr_koop_fuego, quien * 4 + (te div 4) mod 4, _x, _y, esc, esc, -te * 12 * sign(hspeed), _c, _a)
				exit
			}
			// Tres piezas que crecen en los primeros 64 píxeles
			var _v = point_distance(0, 0, hspeed, vspeed), _rec = point_distance(px0, py0, x, y)
			for (_i = 2; _i >= 0; _i--)
			{
				_d = _rec - 10 * _i * esc
				if (_d < 0 || _v == 0) continue
				_e = esc * lerp(1 / 3, 1, min(1, _d / 64))
				draw_sprite_ext(spr_koop_magia, global.apariencia * 7 + quien, _x - 10 * _i * esc * hspeed / _v, _y - 10 * _i * esc * vspeed / _v, _e, _e, 0, _c, _a)
			}
			break
		case 1:
			if (_n) draw_sprite_ext(spr_NSMBU_koop_anillo, (te div 3) mod 8, _x, _y, esc, esc, 0, _c, _a)
			else draw_sprite_ext(spr_koop_anillo, global.apariencia * 3 + (te div 4) mod 3, _x, _y, esc, esc, 0, _c, _a)
			break
		case 2:
			_e = 0
			if (apl >= 0) _e = 0.127 * exp(-3 * apl / 20) * dsin(apl * 45)
			if (_n) draw_sprite_ext(spr_NSMBU_koop_bola, (((-image_angle) mod 360 + 360) mod 360) div 30, _x, _y, esc * (1 + _e) * 0.67, esc * (1 - _e) * 0.67, 0, _c, _a)
			else draw_sprite_ext(spr_koop_bola, global.apariencia, _x, _y, esc * (1 + _e), esc * (1 - _e), image_angle, _c, _a)
			break
		case 3:
			draw_sprite_ext(spr_koop_llama, min(global.apariencia, 2) * 3 + (te div 5) mod 2, _x - ix * 4 * esc, _y - iy * 4 * esc, -direct * esc, esc, point_direction(0, 0, fx, fy) + ((direct == 1) ? 0 : 180), _c, _a)
			break
	}
}

// ---------- En el editor ----------

function kp_res_paso()
{
	var _e = (elem >= 10) ? 2 : 1
	image_index = quien * 4 + global.apariencia
	image_xscale = _e
	image_yscale = _e
	grid_selected = spr_grid_selected_32x32
	w_sprite = spr_wings_editor
	wings_x = 24 * _e
	wings_y = 6
	para_x = 8 * _e
	para_y = 14
}
function kp_res_pinta(_x, _y, _c, _a)
{
	var _e = (elem >= 10) ? 2 : 1
	draw_sprite_ext(kp_sprite(quien), kp_cuadro(quien, KA_QUIETO, (drag == 1) ? current_time * 0.06 : 0), _x + 16 * _e, _y + 32 * _e, -_e * s_scalex, _e * s_scaley, rotacion, _c, _a)
}
function kp_res_dibujar()
{
	bal_ini()
	if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0) || outside_view()) { bal_fin(); exit }
	if (drag == 1) rejilla_pinta(grid_selected, drop_lock, x, y, 1, 1, 0, c_white, 1)
	else if (mouse_up == 1) rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	if (paracaidas == 1) draw_sprite_ext(p_sprite, global.apariencia, x_draw + para_x, y_draw - para_y, s_scalex, s_scaley, 1, c_white, m_alpha)
	kp_res_pinta(x_draw, y_draw, c_white, m_alpha)
	if (wings == 1) draw_sprite_ext(w_sprite, global.apariencia, x_draw + wings_x, y_draw - wings_y, s_scalex, s_scaley, 1, c_white, m_alpha)
	bal_fin()
}
function kp_res_ventana()
{
	with (instance_create(x + ((elem >= 10) ? 32 : 16), y + 9, obj_ventana))
	{
		id_object = other.id
		s_contorno_1 = other.wings
		s_paracaidas = other.paracaidas
		s_hongo_1 = (other.elem >= 10)
		sprite_index = spr_windows_3
		number = 3
	}
}
function koopalings_jugar()
{
	with (obj_koop_res)
	{
		visible = false
		var _e = (elem >= 10) ? 2 : 1, _k = instance_create(x + 16 * _e, y + 4 * _e, obj_koopaling)
		_k.quien = quien
		_k.esc = _e
		_k.wings = wings
		_k.paracaidas = paracaidas
		_k.key = key
	}
}
function koopalings_borrar()
{
	with (obj_koopaling) instance_destroy()
	with (obj_koop_bala) instance_destroy()
}
