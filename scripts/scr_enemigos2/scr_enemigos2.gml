// Spike Top y pez hueso, con las medidas y estados del código de SMM2 (60 pasos por segundo).
//   elem del recurso: +1 azul (solo Spike Top), +10 grande
//   x = centro, y = arriba (como los demás enemigos); esc = 1 o 2 si es grande

// ---------- Comunes ----------

// Nombre propio del objeto: ¿hay algo macizo en ese punto?
function e2_solido(_x, _y)
{
	_x = floor(_x)
	_y = floor(_y)
	if (collision_point(_x, _y, obj_solid, true, true) != noone) return true
	if (collision_point(_x, _y, obj_physicssolid, true, true) != noone) return true
	if (collision_point(_x, _y, obj_solidphy, true, true) != noone) return true
	return (collision_point(_x, _y, obj_bullebill_base, true, true) != noone)
}
// Para pisar valen también las plataformas que se atraviesan desde abajo
function e2_pisable(_x, _y)
{
	if (e2_solido(_x, _y)) return true
	return (collision_point(floor(_x), floor(_y), obj_solidtop, true, true) != noone)
}
// Fondo submarino, y cielo y nave de noche: todo va a cámara lenta
function e2_lento()
{
	return (global.bg_level == "underwater" || (global.modo_noche == 1 && (global.bg_level == "sky" || global.bg_level == "airship")))
}
function e2_mata_liquido()
{
	if (global.bg_level == "castle") return true
	return (global.modo_noche == 1 && (global.bg_level == "forest" || global.bg_level == "mountain"))
}
function e2_acerca(_v, _a, _p)
{
	if (_v < _a) return min(_v + _p, _a)
	return max(_v - _p, _a)
}
// Gira un ángulo hacia otro por el lado corto
function e2_gira(_v, _a, _p)
{
	var _d = angle_difference(_a, _v)
	if (abs(_d) <= _p) return _a
	return _v + sign(_d) * _p
}
function e2_base(_elem)
{
	esc = (_elem >= 10) ? 2 : 1
	mask_index = spr_enemymask
	image_xscale = esc
	image_yscale = esc
	image_speed = 0
	edible = 0
	inup = 0
	draw_invert = 0
	innave = 0
	ready = 0
	apilar = 0
	swimming = 0
	modo_lava = 0
	dead_h = 0
	big = (esc == 2) ? 1 : 0
	gravity = 0
	est = -1
	te = 0
	cd = 0
	ang = 0
	anim = 0
	wings_anim = 0
	mytopid = obj_lighting
	key = 0
	cankill = 0
	x0 = x
	y0 = y
	switch (global.apariencia)
	{
		case 0: sprite_wings = spr_SMB_wings; break
		case 1: sprite_wings = spr_SMB3_wings; break
		case 2: sprite_wings = spr_wings; break
		case 3: sprite_wings = spr_NSMBU_wings_enemigos; break
	}
}
// Muere cayendo y girando
function e2_muere(_spr, _img)
{
	var _m = instance_create(x, y + 8 * esc, obj_enemy_dead)
	_m.sprite_index = _spr
	_m.image_index = _img
	_m.image_speed = 0
	_m.girar = 1
	_m.scale = esc
	_m.direct = 1
	var _d = 1
	if (other.hspeed < 0 || (other.hspeed == 0 && other.x > x)) _d = -1
	_m.hspeed = _d
	if (dead_h == 1) _m.hspeed = 0
	instance_destroy()
}
// Al caer en lava o veneno
function e2_lava(_spr, _img)
{
	if (!instance_exists(obj_lava_water) || !e2_mata_liquido()) return false
	if (y + 8 * esc < obj_lava_water.y - 12) return false
	if (global.apariencia != 0) instance_create(x, obj_lava_water.y - 26, (global.bg_level == "forest") ? obj_splash_posion : obj_splash_lava)
	var _l = instance_create(x, y + 8 * esc, obj_enemyparent_lava)
	_l.sprite_index = _spr
	_l.image_index = _img
	_l.image_speed = 0
	_l.direct = direct
	instance_destroy()
	return true
}

// ---------- Spike Top ----------
// sup: 0 pared a su derecha, 1 pared a su izquierda, 2 techo, 3 suelo. direct no cambia al doblar una esquina
#macro ST_CAE 0
#macro ST_ANDA 1
#macro ST_DENTRO 2
#macro ST_FUERA 3
#macro ST_PEGA 4
#macro ST_VUELA 5

function st_sprite() { return (global.apariencia == 3) ? spr_NSMBU_spiketop : spr_spiketop }
function st_img(_azul, _vuela)
{
	if (global.apariencia == 3) return _azul * 18 + (floor(anim) mod 18)
	if (_vuela) return global.apariencia * 6 + _azul * 3
	return global.apariencia * 6 + _azul * 3 + 1 + (floor(anim) mod 2)
}
function st_ang(_s)
{
	switch (_s)
	{
		case 0: return 90
		case 1: return -90
		case 2: return 180
	}
	return 0
}
function st_crear()
{
	wings = 0
	paracaidas = 0
	e2_base(0)
	hardness = 6     // ni el fuego ni las flechas le hacen nada
	stomp = 1        // pisarlo hace daño
	direct = -1
	azul = 0
	sup = 3
	lanzado = 0
	ox = x
	oy = y
}
// Al empezar a jugar, según lo que tenga al lado
function st_empezar()
{
	var _c = 8 * esc, _cy = y + _c
	vel = azul ? 0.75 : 0.5
	x0 = x
	y0 = y
	sup = 3
	if (wings == 1) { est = ST_VUELA; exit }
	est = ST_CAE
	if (paracaidas == 1) exit
	if (e2_pisable(x, y + 2 * _c + 0.5)) { est = ST_ANDA; exit }
	if (e2_solido(x, y - 0.5)) { sup = 2; direct = -direct }
	else if (e2_solido(x + _c + 0.5, _cy)) { sup = 0; direct = 1 }
	else if (e2_solido(x - _c - 0.5, _cy)) { sup = 1; direct = -1 }
	else exit
	ang = st_ang(sup)
	est = ST_ANDA
}
function st_vuelta()
{
	if (cd > 0) exit
	direct = -direct
	cd = 8
}
function st_caer()
{
	est = ST_CAE
	te = 0
	sup = 3
	hspeed = 0
	vspeed = 0
	lanzado = 0
}
function st_paso()
{
	if (est == -1) st_empezar()
	if (y > room_height + 32) { instance_destroy(); exit }
	if (e2_lava(sprite_index, image_index)) exit
	var _h = 8 * esc, _g = e2_lento() ? 1.5 : 3, _cx = x, _cy = y + _h
	if (cd > 0) cd--
	te++
	anim += (global.apariencia == 3) ? 0.5 : vel * 0.25
	// Un trampolín (o un golpe) lo ha lanzado
	if (est != ST_CAE && est != ST_VUELA && vspeed < -1.5)
	{
		est = ST_CAE
		te = 0
		lanzado = 1
		sup = 3
		hspeed = 0.5 * direct
	}
	switch (est)
	{
		case ST_ANDA: st_andar(_cx, _cy, _h, _g); break
		case ST_DENTRO:   // esquina hacia dentro: parado, girando 90 grados
			hspeed = 0
			vspeed = 0
			ang += direct * _g
			if (te * _g >= 90)
			{
				ang = st_ang(sup)
				est = ST_ANDA
				te = 0
			}
			break
		case ST_FUERA:   // dobla el borde en arco
			hspeed = 0
			vspeed = 0
			var _a = st_ang(sup0), _th = min(90, te * _g), _s = dsin(_th), _c = 1 - dcos(_th)
			var _fx = direct * dcos(_a), _fy = -direct * dsin(_a), _ix = dsin(_a), _iy = dcos(_a)
			if (!e2_pisable(ox + _ix * (_h + 4) - _fx * 3.5, oy + _iy * (_h + 4) - _fy * 3.5)) { st_caer(); break }
			x = ox + _fx * _h * _s + _ix * (_h + 1) * _c
			y = oy + _fy * _h * _s + _iy * (_h + 1) * _c - _h
			ang = _a - direct * _th
			if (_th >= 90)
			{
				x = round(x)
				y = round(y)
				ang = st_ang(sup)
				est = ST_ANDA
				te = 0
				cd = 8
			}
			break
		case ST_PEGA:   // se endereza contra lo que ha tocado
			hspeed = 0
			vspeed = 0
			ang = e2_gira(ang, st_ang(sup), ((sup == 2) ? 80 : 15) * _g / 3)
			if (abs(angle_difference(ang, st_ang(sup))) < 0.1)
			{
				ang = st_ang(sup)
				est = ST_ANDA
				te = 0
			}
			break
		case ST_VUELA:
			wings_anim += (global.apariencia == 3) ? 0.5 : 0.12
			ang = 0
			vspeed = clamp(vspeed + ((y > y0 - 4) ? -0.004 : 0.004), -0.18, 0.18)
			hspeed = e2_acerca(hspeed, vel * direct, max(0.03 * abs(hspeed), 0.02))
			if (e2_solido(_cx + direct * (_h + 0.5), _cy)) { st_vuelta(); hspeed = vel * direct }
			break
		default: st_cae(_cx, _cy, _h, _g)
	}
	sprite_index = st_sprite()
	image_index = st_img(azul, est == ST_VUELA)
}
function st_andar(_cx, _cy, _h, _g)
{
	hspeed = 0
	vspeed = 0
	gravity = 0
	// En una cuesta sigue el suelo
	if (sup == 3 && instance_exists(obj_slopeparent) && rampa_pegar())
	{
		var _c = rampa_cuesta()
		ang = e2_gira(ang, -_c * 45, _g)
		if (e2_solido(_cx + direct * (_h + 0.5), y + _h - 4)) st_vuelta()
		hspeed = vel * direct
		exit
	}
	var _a = st_ang(sup), _fx = round(direct * dcos(_a)), _fy = round(-direct * dsin(_a)), _ix = round(dsin(_a)), _iy = round(dcos(_a))
	ang = e2_gira(ang, _a, _g)
	// Pared delante
	var _px = _cx + _fx * (_h + 0.5), _py = _cy + _fy * (_h + 0.5)
	if (e2_solido(_px + _ix, _py + _iy))
	{
		var _in = [3, 2]   // [hacia la izquierda, hacia la derecha]
		if (sup == 1) _in = [2, 3]
		if (sup == 2) _in = [0, 1]
		if (sup == 3) _in = [1, 0]
		sup = _in[direct == 1 ? 1 : 0]
		ang = _a
		est = ST_DENTRO
		te = 0
		if (_fx != 0) x = round(x)
		else y = round(y)
		exit
	}
	if (e2_solido(_px - _ix * (_h - 2), _py - _iy * (_h - 2)) || e2_solido(_px + _ix * (_h - 2), _py + _iy * (_h - 2))) st_vuelta()
	// ¿Sigue habiendo superficie bajo el centro?
	var _s = 99, _k, _vx = 0, _vy = 0
	for (_k = -3; _k <= 2; _k++)
	{
		var _sx = _cx + _ix * (_h + 0.5 + _k), _sy = _cy + _iy * (_h + 0.5 + _k), _hay = false
		if (sup == 3) _hay = e2_pisable(_sx, _sy)
		else _hay = e2_solido(_sx, _sy)
		if (_hay) { _s = _k; break }
	}
	if (_s == 99)
	{
		var _bx = _cx + _ix * (_h + 4) - _fx * 3.5, _by = _cy + _iy * (_h + 4) - _fy * 3.5
		if (!e2_solido(_bx, _by))
		{
			// Plataforma de las finas: se da la vuelta. Si ya no hay nada, cae
			if (sup == 3 && (e2_pisable(_cx - _fx * 6, _cy + _h + 0.5) || e2_pisable(_cx + _fx * 6, _cy + _h + 0.5))) st_vuelta()
			else { st_caer(); exit }
		}
		else if (e2_solido(_cx + _ix * (_h + 1), _cy + _iy * (_h + 1)) || e2_solido(_cx + _ix * _h * 1.5, _cy + _iy * _h * 1.5) || e2_solido(_cx + _ix * _h * 1.9, _cy + _iy * _h * 1.9)) st_vuelta()
		else if (cd == 0)
		{
			// Justo en el borde
			ox = _cx
			oy = _cy
			for (_k = 0; _k < 16; _k++)
			{
				if (e2_solido(ox + _ix * (_h + 0.5), oy + _iy * (_h + 0.5))) break
				ox -= _fx * 0.25
				oy -= _fy * 0.25
			}
			if (_fx != 0) ox = round(ox)
			else oy = round(oy)
			var _out = [2, 3]
			if (sup == 1) _out = [3, 2]
			if (sup == 2) _out = [1, 0]
			if (sup == 3) _out = [0, 1]
			sup0 = sup
			sup = _out[direct == 1 ? 1 : 0]
			est = ST_FUERA
			te = 0
			exit
		}
	}
	else
	{
		if (_s != 0) { x += _ix * _s; y += _iy * _s }
		// Encima de algo que se mueve va con ello
		var _p = collision_point(floor(_cx + _ix * (_h + 1)), floor(_cy + _iy * (_h + 1)), obj_physicssolid, true, true)
		if (_p == noone && sup == 3) _p = collision_point(floor(_cx), floor(_cy + _h + 1), obj_solidtop, true, true)
		if (_p != noone) { _vx = _p.hspeed; _vy = _p.vspeed }
	}
	_fx = direct * dcos(_a)
	_fy = -direct * dsin(_a)
	hspeed = _fx * vel + _vx
	vspeed = _fy * vel + _vy
}
function st_cae(_cx, _cy, _h, _g)
{
	ang = e2_gira(ang, 0, 5 * _g)
	if (paracaidas == 1)
	{
		gravity = 0.1
		vspeed = min(vspeed, 0.4)
	}
	else
	{
		gravity = 0.1875
		vspeed = min(vspeed, 4 - 0.1875)
	}
	// Techo y paredes: solo si iba lanzado
	if (vspeed < 0 && e2_solido(_cx, _cy - _h + vspeed - 0.5))
	{
		gravity = 0
		vspeed = 0
		if (lanzado)
		{
			for (var _i = 0; _i < 8 && !e2_solido(x, y - 0.5); _i++) y--
			sup = 2
			direct = -direct
			est = ST_PEGA
			te = 0
			exit
		}
	}
	if (lanzado && hspeed != 0 && e2_solido(_cx + sign(hspeed) * (_h + 0.5), _cy))
	{
		sup = (hspeed > 0) ? 0 : 1
		x = round(x)
		gravity = 0
		est = ST_PEGA
		te = 0
		exit
	}
	if (vspeed >= 0)
	{
		if (instance_exists(obj_slopeparent) && rampa_pegar()) { st_llega(); exit }
		for (var _d = 0; _d <= ceil(vspeed) + 1; _d++)
		{
			var _fy = _cy + _h + 0.5 + _d
			if ((e2_pisable(_cx - 5, _fy) || e2_pisable(_cx + 5, _fy)) && !e2_pisable(_cx - 5, _fy - 3) && !e2_pisable(_cx + 5, _fy - 3))
			{
				y = floor(y + _d)
				st_llega()
				exit
			}
		}
	}
}
function st_llega()
{
	gravity = 0
	vspeed = 0
	hspeed = 0
	paracaidas = 0
	lanzado = 0
	sup = 3
	te = 0
	est = (abs(angle_difference(ang, 0)) < 1) ? ST_ANDA : ST_PEGA
}
function st_dibujar()
{
	var _cy = y + 8 * esc
	draw_sprite_ext(sprite_index, image_index, suave(x), _cy, direct * esc, esc, ang, c_white, 1)
	if (wings == 1) draw_sprite_ext(sprite_wings, wings_anim, x - 9 * direct * esc, y - 18 * esc, direct * esc, esc, 0, c_white, 1)
	if (paracaidas == 1) draw_sprite_ext(spr_paracaidas, global.apariencia, x, y, esc, esc, 0, c_white, 1)
}
// ---------- Pez hueso ----------
#macro PH_CAE 0
#macro PH_NADA 1
#macro PH_GIRA 2
#macro PH_ATACA 3
#macro PH_FLOTA 4
#macro PH_BUCEA 5
#macro PH_SUPERF 6
#macro PH_SALTA 7

function ph_sprite() { return (global.apariencia == 3) ? spr_NSMBU_pezhueso : spr_pezhueso }
function ph_img()
{
	if (global.apariencia != 3) return global.apariencia * 4 + (muerde ? 2 : 0) + (floor(anim) mod 2)
	if (!muerde) return floor(anim) mod 12
	if (est == PH_ATACA && fase == 0) return 12 + min(10, te div 1)
	return 23 + (floor(anim) mod 9)
}
function ph_crear()
{
	wings = 0
	paracaidas = 0
	e2_base(0)
	hardness = 6
	stomp = 0
	direct = -1
	rumbo = 180
	rap = 0
	fase = 0
	muerde = false
	fuera = 0
	hondo = 0
	incl = 0
}
// Línea por la que asoma (arriba del pez); en el fondo submarino no hay
function ph_linea()
{
	if (!instance_exists(obj_lava_water)) return -100000
	var _b = 4
	if (global.bg_level == "castle" || global.bg_level == "forest") _b = 16
	return obj_lava_water.y + _b * esc - 16 * esc
}
function ph_mario_dentro(_m)
{
	if (e2_lento()) return true
	if (!instance_exists(obj_lava_water)) return false
	return (_m.bbox_top + 8 > obj_lava_water.y)
}
function ph_estado(_e)
{
	est = _e
	te = 0
	fase = 0
	muerde = false
	gravity = 0
}
function ph_paso()
{
	var _k = (wings == 1) ? 1.25 : 1, _h = 8 * esc, _lin = ph_linea(), _m = instance_nearest(x, y, obj_mario)
	if (est == -1)
	{
		x0 = x
		rumbo = (direct == 1) ? 0 : 180
		ph_estado(PH_CAE)
		if (e2_lento() || (instance_exists(obj_lava_water) && y > obj_lava_water.y + 32 - 16)) ph_estado(PH_NADA)
	}
	if (y > room_height + 32) { instance_destroy(); exit }
	te++
	anim += (est == PH_ATACA || est == PH_SALTA) ? 0.25 : 0.125
	if (global.apariencia == 3) anim += 0.25
	if (wings == 1) wings_anim += (global.apariencia == 3) ? 0.5 : 0.12
	var _dentro = (_m != noone && ph_mario_dentro(_m)), _cy = y + _h, _mx = x, _my = _cy
	if (_m != noone)
	{
		_mx = _m.x
		_my = (_m.bbox_top + _m.bbox_bottom) / 2
	}
	// Bajo el agua no se sale por arriba
	if (est >= PH_NADA && est <= PH_BUCEA && y < _lin) y = min(_lin, y + 2.5)
	switch (est)
	{
		case PH_NADA:
			rap = e2_acerca(rap, 1.25 * _k, 0.25 * _k)
			if (cd > 0) cd--
			if (_dentro)
			{
				fuera = 0
				var _a = point_direction(x, _cy, _mx, _my)
				rumbo = e2_gira(rumbo, _a, 2)
				if (cd == 0 && sign(_mx - x) == -direct && abs(_mx - x) > 2) { ph_girar(); break }
				if (abs(angle_difference(_a, rumbo)) < 1.8 && point_distance(x, _cy, _mx, _my) < 64 + 8 * (esc - 1)) { ph_estado(PH_ATACA); break }
			}
			else
			{
				rumbo = e2_gira(rumbo, (direct == 1) ? 0 : 180, 2)
				if (!e2_lento()) fuera++
				if (fuera > 60 && abs(y - _lin) < 24) { fuera = 0; ph_estado(PH_FLOTA); break }
				if (!e2_lento() && fuera > 60) rumbo = e2_gira(rumbo, 90, 4)   // sube a buscarlo
			}
			if ((direct == -1 && x < _h) || (direct == 1 && x > room_width - _h) || e2_solido(x + direct * (_h + 1), _cy)) { if (cd == 0) ph_girar() }
			break
		case PH_GIRA:   // media vuelta: 12 pasos aún con el rumbo de antes
			if (te >= 12)
			{
				rumbo = 180 - rumbo
				ph_estado(PH_NADA)
				cd = 5
			}
			break
		case PH_ATACA:
			if (fase == 0)   // frena apuntando
			{
				rap = max(0, rap - 0.75)
				if (te >= 10) { fase = 1; te = 0; muerde = true }
			}
			else if (fase == 1)   // embiste en línea recta
			{
				rap = e2_acerca(rap, 2 * _k, 0.75)
				if (te >= 60) { fase = 2; muerde = false }
			}
			else
			{
				rap = max(0, rap - 0.75)
				if (rap == 0) { ph_estado(PH_NADA); cd = 5 }
			}
			break
		case PH_FLOTA:
			rap = e2_acerca(rap, 1.875, 0.075)
			rumbo = e2_gira(rumbo, (direct == 1) ? 30 : 150, 2)
			if (te >= 30 && y <= _lin + 4) { ph_estado(PH_SUPERF); hspeed = rap * direct }
			break
		case PH_BUCEA:
			rap = e2_acerca(rap, 1.25, 0.075)
			rumbo = e2_gira(rumbo, (direct == 1) ? -45 : 225, 2)
			if (te >= 40) { ph_estado(PH_NADA); cd = 5 }
			break
		case PH_SUPERF: ph_superficie(_k, _h, _lin, _m); break
		case PH_SALTA: ph_salto(_k, _h, _lin); break
		default:   // fuera del agua, cayendo
			gravity = 0.1875
			vspeed = min(vspeed, 4 - 0.1875)
			if (paracaidas == 1) vspeed = min(vspeed, 0.4)
			if (instance_exists(obj_lava_water) && y >= _lin)
			{
				paracaidas = 0
				vspeed = 0
				ph_estado(PH_SUPERF)
			}
			else if (vspeed >= 0 && (e2_pisable(x, y + 2 * _h + 0.5) || e2_pisable(x, y + 2 * _h + vspeed + 0.5)))
			{
				gravity = 0
				vspeed = 0
				paracaidas = 0
				for (var _i = 0; _i < 5 && !e2_pisable(x, y + 2 * _h + 0.5); _i++) y++
				y = floor(y)
			}
	}
	if (est >= PH_NADA && est <= PH_BUCEA)
	{
		hspeed = lengthdir_x(rap, rumbo)
		vspeed = lengthdir_y(rap, rumbo)
		if (hspeed != 0 && e2_solido(x + sign(hspeed) * (_h + 1), _cy)) hspeed = 0
		if (vspeed != 0 && e2_solido(x, _cy + sign(vspeed) * (_h + 1))) vspeed = 0
		incl = angle_difference(rumbo, (direct == 1) ? 0 : 180)
	}
	ang = incl
	sprite_index = ph_sprite()
	image_index = ph_img()
}
function ph_girar()
{
	direct = -direct
	est = PH_GIRA
	te = 0
	muerde = false
}
function ph_superficie(_k, _h, _lin, _m)
{
	gravity = 0
	incl = e2_acerca(incl, 0, 5)
	hspeed = e2_acerca(hspeed, 1.25 * direct * _k, 0.075 * _k)
	// Sube y baja con la marea
	var _p = 0.75
	if (instance_exists(obj_lava_water)) _p += abs(obj_lava_water.vspeed)
	vspeed = clamp(_lin - y, -_p, _p)
	if (cd > 0) cd--
	if (e2_solido(x + direct * (_h + 1), y + _h))
	{
		hspeed *= -0.5
		direct = -direct
		cd = 20
	}
	else if (cd == 0 && ((direct == -1 && (x < _h || x < x0 - 160)) || (direct == 1 && (x > room_width - _h || x > x0 + 160))))
	{
		direct = -direct
		cd = 20
	}
	if (_m == noone || !instance_exists(obj_lava_water)) exit
	var _n = obj_lava_water.y
	if (_m.bbox_bottom > _n + 16) hondo++
	else hondo = 0
	if (hondo > 60)
	{
		hondo = 0
		if (_m.x != x) direct = sign(_m.x - x)
		rap = abs(hspeed)
		rumbo = (direct == 1) ? 0 : 180
		ph_estado(PH_BUCEA)
		exit
	}
	var _al = (wings == 1)
	if (cd == 0 && abs(_m.x - (x + direct * (16 * esc + 28))) < (_al ? 48 : 28) && _m.bbox_bottom < _n + 16 && _m.bbox_bottom > _n - (_al ? 112 : 64))
	{
		ph_estado(PH_SALTA)
		vspeed = 0
	}
}
function ph_salto(_k, _h, _lin)
{
	hspeed = e2_acerca(hspeed, 0.9375 * direct * _k, 0.075)
	if (e2_solido(x + direct * (_h + 1), y + _h)) { direct = -direct; hspeed = -hspeed }
	if (fase == 0)   // 30 pasos de aviso: se inclina y se hunde un poco
	{
		incl = e2_acerca(incl, 40 * direct, 1)
		gravity = 0.0375
		if (te >= 30) { fase = 1; te = 0; gravity = 0; vspeed = 0; snd3dw_play(snd_kick, 0, false) }
	}
	else if (fase == 1)
	{
		vspeed = max(vspeed - 0.75, -4 * _k)
		if (vspeed <= -4 * _k) { fase = 2; muerde = true }
	}
	else
	{
		gravity = (fase == 3) ? 0.15 : 0.1875
		vspeed = min(vspeed, 4 - gravity)
		incl = e2_acerca(incl, 0, 5)
		if (wings == 1 && fase == 2 && vspeed > 0.5) { fase = 3; te = 0 }   // con alas, otro impulso
		if (fase == 3 && te < 8) vspeed = max(vspeed - 0.45, -1.5625)
		if (vspeed > 0 && y > _lin + 16)
		{
			vspeed = 0
			ph_estado(PH_SUPERF)
		}
	}
}
function ph_romper()
{
	var _b = min(global.apariencia, 3) * 3
	for (var _i = 0; _i < 3; _i++)
	{
		var _t = instance_create(x + direct * (7 - 7 * _i) * esc, y + 8 * esc, obj_enem_trozo)
		_t.image_index = _b + _i
		_t.image_xscale = direct * esc
		_t.image_yscale = esc
		_t.hspeed = direct * (0.8 - 0.8 * _i)
		_t.vspeed = -2.2 - 0.4 * (_i == 1)
	}
	instance_destroy()
}
function ph_dibujar()
{
	draw_sprite_ext(sprite_index, image_index, suave(x), y + 8 * esc, direct * esc, esc, ang, c_white, 1)
	if (wings == 1) draw_sprite_ext(sprite_wings, wings_anim, x - 9 * direct * esc, y - 18 * esc, direct * esc, esc, 0, c_white, 1)
	if (paracaidas == 1) draw_sprite_ext(spr_paracaidas, global.apariencia, x, y, esc, esc, 0, c_white, 1)
}

// ---------- En el editor ----------

function e2_res_macizo(_x, _y)
{
	if (collision_point(_x, _y, obj_ground, false, true) != noone) return true
	if (collision_point(_x, _y, obj_ground2, false, true) != noone) return true
	return (collision_point(_x, _y, obj_parent_resource_block, false, true) != noone)
}
// Hacia dónde va a quedar pegado (el mismo orden que al jugar)
function st_res_sup()
{
	var _t = (elem >= 10) ? 32 : 16, _m = _t / 2
	if (wings == 1 || paracaidas == 1 || e2_res_macizo(x + _m, y + _t + 4)) return 3
	if (e2_res_macizo(x + _m, y - 4)) return 2
	if (e2_res_macizo(x + _t + 4, y + _m)) return 0
	if (e2_res_macizo(x - 4, y + _m)) return 1
	return 3
}
function e2_res_paso(_pez)
{
	var _e = (elem >= 10) ? 2 : 1
	if (_pez) image_index = global.apariencia   // (1 pez hueso, 2 Skipsqueak)
	else
	{
		image_index = global.apariencia * 2 + (elem mod 10)
		sup = (drag == 1) ? 3 : st_res_sup()
	}
	image_xscale = _e
	image_yscale = _e
	grid_selected = (_e == 2) ? spr_grid_selected_32x32 : spr_grid_selected_16x16
	w_sprite = (_e == 2) ? spr_wings_editor_big : spr_wings_editor
	wings_x = (_e == 2) ? 20 : 17
	wings_y = (_e == 2) ? -8 : 18
	para_x = (_e == 2) ? 8 : 0
	para_y = (_e == 2) ? 8 : 16
}
function e2_res_pinta(_pez, _x, _y, _c, _a)
{
	if (_pez == 2) { sk_res_pinta(_x, _y, _c, _a); exit }
	var _e = (elem >= 10) ? 2 : 1, _f = -1, _an = 0, _s, _i
	if (_pez)
	{
		_s = ph_sprite()
		_i = (global.apariencia == 3) ? 0 : global.apariencia * 4
	}
	else
	{
		_s = st_sprite()
		_i = (global.apariencia == 3) ? (elem mod 10) * 18 : global.apariencia * 6 + (elem mod 10) * 3 + 1
		_an = st_ang(sup)
		if (sup == 2 || sup == 0) _f = 1
	}
	draw_sprite_ext(_s, _i, _x + 8 * _e, _y + 8 * _e, _f * _e * s_scalex, _e * s_scaley, _an + rotacion, _c, _a)
}
function e2_res_dibujar(_pez)
{
	bal_ini()
	if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0) || outside_view()) { bal_fin(); exit }
	if (drag == 1) rejilla_pinta(grid_selected, drop_lock, x, y, 1, 1, 0, c_white, 1)
	else if (mouse_up == 1) rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	if (paracaidas == 1) draw_sprite_ext(p_sprite, global.apariencia, x_draw + para_x, y_draw - para_y, s_scalex, s_scaley, 1, c_white, m_alpha)
	e2_res_pinta(_pez, x_draw, y_draw, c_white, m_alpha)
	if (wings == 1) draw_sprite_ext(w_sprite, global.apariencia, x_draw + wings_x, y_draw - wings_y, s_scalex, s_scaley, 1, c_white, m_alpha)
	bal_fin()
}
// Ventanita del Spike Top: el otro color, seta, alas y paracaídas
function st_ventana_botones()
{
	if (!instance_exists(id_object)) exit
	var _n = instance_create(x - 117, y - 39, obj_window_button), _w
	_n.id_object = id_object
	if (id_object.object_index == obj_pyonchu_res) _n.index_object = ((id_object.elem mod 10) == 1) ? 262 : 264
	else
	{
		_n.icono = spr_spiketop_res
		_n.icono_f = global.apariencia * 2 + 1 - (id_object.elem mod 10)
	}
	for (var _i = 0; _i < 3; _i++)
	{
		_w = instance_create(x - 92 + 25 * _i, y - 39, obj_button_wings)
		_w.id_object = id_object
		_w.s_index = _i
		if (_i == 0) _w.s_contorno = s_hongo_1
		else if (_i == 1) _w.s_contorno = s_contorno_1
		else _w.s_contorno = s_paracaidas
	}
}
// Tamaño: la seta de la ventanita
function e2_res_tamano()
{
	if (elem >= 10)
	{
		snd3dw_play(scr_snd_powerdown(), 0, false)
		elem -= 10
	}
	else
	{
		snd3dw_play(scr_snd_powerup(), 0, false)
		elem += 10
	}
	art_humo(0)
}

// ---------- Al jugar y al volver ----------

function enemigos2_jugar()
{
	with (obj_spiketop_res)
	{
		visible = false
		var _g = (elem >= 10), _n = instance_create(x + (_g ? 16 : 8), y, obj_spiketop)
		with (_n) e2_base(other.elem)
		_n.azul = elem mod 10
		_n.wings = wings
		_n.paracaidas = paracaidas
	}
	with (obj_pezhueso_res)
	{
		visible = false
		var _g2 = (elem >= 10), _n2 = instance_create(x + (_g2 ? 16 : 8), y, obj_pezhueso)
		with (_n2) e2_base(other.elem)
		_n2.wings = wings
		_n2.paracaidas = paracaidas
	}
}
function enemigos2_borrar()
{
	with (obj_spiketop) instance_destroy()
	with (obj_pezhueso) instance_destroy()
	with (obj_enem_trozo) instance_destroy()
}
