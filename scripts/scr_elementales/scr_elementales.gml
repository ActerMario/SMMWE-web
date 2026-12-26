// Elementales de los enemigos (3.6.0): en el editor se sueltan encima del enemigo un Podoboo (fuego), un
// bloque de hielo, un bloque de roca, un torbellino (aire) o una estrella (energía); cada vez sube un nivel.
// Van juntos en el campo elem del enemigo: fuego + hielo*10 + roca*100 + aire*100000 + energía*1000000

function elem_parte(_e, _k)
{
	switch (_k)
	{
		case 0: return (_e mod 10)
		case 1: return ((_e div 10) mod 10)
		case 2: return ((_e div 100) mod 1000)
		case 3: return ((_e div 100000) mod 10)
		case 4: return ((_e div 1000000) mod 10)
	}
	return 0
}

function elem_peso(_k)
{
	switch (_k)
	{
		case 1: return 10
		case 2: return 100
		case 3: return 100000
		case 4: return 1000000
	}
	return 1
}

// Qué elemento es un objeto del editor (-1: ninguno)
function elem_de(_o)
{
	switch (_o)
	{
		case obj_podoboo_res: return 0
		case obj_ice_res: return 1
		case obj_rock_res: return 2
		case obj_torbellino_res: return 3
		case obj_star_res: return 4
	}
	return -1
}

function elem_es_thwomp(_o)
{
	return (_o == obj_thwomp_res || _o == obj_thwomp_rojo_res || _o == obj_thwomp_hielo_res || _o == obj_thwomp_morado_res)
}

// Cuántos niveles del elemento _k admite un objeto del editor (0: no lo admite). Los mismos que la 3.6.0
function elem_niveles(_o, _k)
{
	if (elem_es_thwomp(_o))
	{
		if (_k == 2) return 0
		return (_k == 4) ? 2 : 1
	}
	switch (_o)
	{
		case obj_rocangrejo_res:
		case obj_pplant_res:
			if (_k == 4) return 0
			break
		case obj_monty_res:
		case obj_spike_res:
		case obj_goomba_res:
		case obj_goombrat_res:
		case obj_goomba_b_res:
		case obj_goombrat_b_res:
		case obj_koopa_res:
		case obj_koopa_red_res:
		case obj_koopa_b_res:
		case obj_koopa_red_b_res:
		case obj_cheepcheep_res:
		case obj_cheepcheep2_res:
			break
		default:
			return 0
	}
	switch (_k)
	{
		case 2: return 6
		case 3: return 1
		case 4: return 2
	}
	return 4
}

// Enemigo del editor al que se le puede meter lo que se arrastra (self = el elemento)
function elem_destino()
{
	var _k = elem_de(object_index)
	if (_k < 0) return noone
	var _l = ds_list_create(), _r = noone
	var _n = collision_rectangle_list(x + 4, y + 4, x + 11, y + 11, obj_parent_resource, false, true, _l, false)
	for (var _i = 0; _i < _n; _i++)
	{
		var _q = _l[| _i]
		if (!elem_es_thwomp(_q.object_index) && _q.drag == 0 && elem_niveles(_q.object_index, _k) > 0) _r = _q
	}
	ds_list_destroy(_l)
	return _r
}

// Mete el elemento (self) en _d; true si lo admite (y self ya no existe)
function elem_meter(_d)
{
	var _k = elem_de(object_index)
	if (_k < 0 || !instance_exists(_d) || elem_es_thwomp(_d.object_index) || elem_niveles(_d.object_index, _k) <= 0) return false
	with (_d)
		elem_subir(_k)
	instance_destroy()
	return true
}

function elem_soltar_encima()
{
	var _d = elem_destino()
	if (_d == noone) return false
	return elem_meter(_d)
}

// Sube un nivel del elemento _k (self = enemigo del editor), con el sonido y el humo de la 3.6.0
function elem_subir(_k)
{
	var _v = elem_parte(elem, _k), _n = _v
	switch (_k)
	{
		case 0:
			_n = (_v >= 4) ? 1 : (_v + 1)
			snd3dw_play(scr_snd_fire_element(), 0, false)
			with (instance_create(x + 8, y, obj_smoke))
			{
				sprite_index = (_n > 2) ? spr_splash_lava_purple : spr_splash_lava
				image_speed = 0.21
			}
			break
		case 1:
			_n = (_v >= 4) ? 1 : (_v + 1)
			snd3dw_play(snd_NSMBU_snowball, 0, false)
			if (_n > 2) snd3dw_play(snd_SMB3_estalactita_break, 0, false)
			with (instance_create(x + 8, y + 8, obj_smoke))
				sprite_index = spr_sparkletrail
			break
		case 2:
			switch (_v)
			{
				case 2: _n = 5; break
				case 5: _n = 10; break
				case 10: _n = 20; break
				case 20: _n = 50; break
				case 50: _n = 100; break
				default: _n = 2
			}
			snd3dw_play(scr_snd_break(), 0, false)
			with (instance_create(x + 8, y - 4, obj_rock_life))
			{
				switch (_n)
				{
					case 5: image_index = 1; break
					case 10: image_index = 2; break
					case 20: image_index = 3; break
					case 50: image_index = 4; break
					case 100: image_index = 5; break
				}
			}
			break
		case 3:
			_n = 1
			wings = 0   // alas y aire no pueden ir juntos
			snd3dw_play(snd_atack_leaf, 0, false)
			instance_create(x, y, obj_smoke)
			break
		case 4:
			_n = (_v == 1) ? 2 : 1
			snd3dw_play(snd_energy_element, 0, false)
			art_humo(0)
			break
	}
	elem += (_n - _v) * elem_peso(_k)
}

// ---------- Dibujo en el editor ----------

function elem_sprite(_k)
{
	switch (_k)
	{
		case 0: return [spr_podoboo_res, global.apariencia]
		case 1:
			switch (global.apariencia)
			{
				case 0: return [spr_SMB_blockice, 0]
				case 1: return [spr_SMB3_block_ice, 0]
				case 3: return [spr_NSMBU_block_ice, 0]
			}
			return [spr_block_ice, 0]
		case 2:
			switch (global.apariencia)
			{
				case 0: return [spr_SMB_block_rock, 0]
				case 1: return [spr_SMB3_block_rock, 0]
				case 3: return [spr_NSMBU_block_rock, 0]
			}
			return [spr_block_rock, 0]
		case 3:
			switch (global.apariencia)
			{
				case 0: return [spr_SMB_torbellino, 0]
				case 1: return [spr_SMB3_torbellino, 0]
				case 3: return [spr_NSMBU_torbellino, 0]
			}
			return [spr_torbellino, 0]
	}
	return [spr_star_res, global.apariencia]
}

// Dibuja un sprite con su esquina de arriba a la izquierda en _x, _y
function elem_pinta(_k, _x, _y, _esc, _alpha)
{
	var _s = elem_sprite(_k)
	draw_sprite_ext(_s[0], _s[1], _x + sprite_get_xoffset(_s[0]) * _esc, _y + sprite_get_yoffset(_s[0]) * _esc, _esc, _esc, 0, c_white, _alpha)
}

// Marcas de los elementos que lleva un enemigo del editor (al final de su Draw)
function elem_res_dibujar()
{
	if (elem == 0) exit
	if (wings == 1 && elem_parte(elem, 3) > 0) elem -= elem_peso(3)   // alas y aire no pueden ir juntos
	var _r = elem_parte(elem, 2)
	if (_r > 0)
	{
		gpu_set_fog(true, make_colour_rgb(150, 112, 72), 0, 1)
		draw_sprite_ext(sprite_index, image_index, x_draw + crece_dx(), y_draw + crece_dy(), s_scalex, s_scaley, rotacion, c_white, (_r >= 50) ? 0.6 : 0.42)
		gpu_set_fog(false, c_white, 0, 1)
	}
	if (elem_parte(elem, 0) > 0) elem_pinta(0, x_draw - 3, y_draw - 3, 0.5, 1)
	if (elem_parte(elem, 1) > 0) elem_pinta(1, x_draw + 11, y_draw - 3, 0.5, 1)
	if (elem_parte(elem, 3) > 0) elem_pinta(3, x_draw - 3, y_draw + 11, 0.5, 1)
	var _e = elem_parte(elem, 4)
	if (_e > 0)
		draw_sprite_ext((_e >= 2) ? spr_energy_lvl2_element : spr_energy_element, (current_time div 90) mod 8, x_draw + 8, y_draw + 6, 0.75, 0.75, 0, c_white, 1)
}

// Recordatorio (3.6.0): al dejar apretado un enemigo que admite elementales, a dos casillas a la derecha
// salen los que admite, con el número de niveles de cada uno. Lo dibuja la ventana (self = obj_ventana)
function elem_recordatorio()
{
	if (id_object == obj_lighting || !instance_exists(id_object)) exit
	var _o = id_object.object_index, _l = []
	for (var _k = 0; _k < 5; _k++)
		if (elem_niveles(_o, _k) > 0) array_push(_l, _k)
	var _n = array_length(_l)
	if (_n == 0) exit
	var _anc = elem_es_thwomp(_o) ? 32 : 16
	var _cam = view_get_camera(0), _vx = camera_get_view_x(_cam), _vy = camera_get_view_y(_cam)
	var _a = 0.6 * clamp(anim, 0, 1)
	var _bx = id_object.x, _by = id_object.y + (_anc - 16) / 2
	var _px = _bx + _anc + 16, _d = 1
	if (_px + 16 > _vx + camera_get_view_width(_cam)) { _px = _bx - 32; _d = -1 }
	var _py = _by - (_n div 2) * 16
	_py = clamp(_py, _vy + 2, _vy + camera_get_view_height(_cam) - _n * 16 - 2)
	// Las dos cadenas de guiones hacia arriba y hacia abajo
	var _x0 = (_d == 1) ? (_bx + _anc + 1) : (_bx - 1), _yc = _by + 8
	for (var _s = -1; _s <= 1; _s += 2)
		for (var _g = 0; _g < 3; _g++)
		{
			var _x1 = _x0 + _d * _g * 5, _y1 = _yc + _s * (4 + _g * 5)
			draw_set_alpha(_a)
			draw_line_width_colour(_x1, _y1, _x1 + _d * 3, _y1 + _s * 3, 3, make_colour_rgb(70, 80, 92), make_colour_rgb(70, 80, 92))
			draw_line_width_colour(_x1, _y1, _x1 + _d * 3, _y1 + _s * 3, 1, c_white, c_white)
		}
	draw_set_alpha(1)
	switch global.apariencia
	{
		case 0: draw_set_font(global.wdigits_SMB); break
		case 1: draw_set_font(global.wdigits_SMB3); break
		default: draw_set_font(global.wdigits)
	}
	draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
	for (var _i = 0; _i < _n; _i++)
	{
		elem_pinta(_l[_i], _px, _py + _i * 16, 1, _a)
		draw_set_alpha(clamp(anim, 0, 1))
		draw_text(_px + 2, _py + _i * 16 + 6, string(elem_niveles(_o, _l[_i])))
		draw_set_alpha(1)
	}
}

// Ventana de los Thwomps: normal, rojo, de hielo y morado (con el recordatorio al lado)
function thwomp_ventana()
{
	with (instance_create((x + 16), (y + 9), obj_ventana))
	{
		id_object = other.id
		sprite_index = spr_windows_4
		number = 18
	}
}

function thwomp_ventana_botones()
{
	if (!instance_exists(id_object)) exit
	var _l = [obj_thwomp_res, obj_thwomp_rojo_res, obj_thwomp_hielo_res, obj_thwomp_morado_res]
	for (var _k = 0; _k < 4; _k++)
	{
		var _b = instance_create(x - 117 + _k * 25, (y - 39), obj_window_button)
		_b.id_object = id_object
		_b.icono = object_get_sprite(_l[_k])
		_b.icono_f = global.apariencia
		_b.icono_e = 0.6
		_b.image_index = (id_object.object_index == _l[_k]) ? 1 : 0
		_b.transform = _k
	}
}

function thwomp_ventana_elegir(_k)
{
	var _l = [obj_thwomp_res, obj_thwomp_rojo_res, obj_thwomp_hielo_res, obj_thwomp_morado_res]
	thwomp_res_convertir(_l[clamp(_k, 0, 3)])
}

// Enemigo sin ventana propia: solo el recordatorio
function elem_ventana_sola()
{
	with (instance_create((x + 8), (y + 9), obj_ventana))
	{
		id_object = other.id
		sprite_index = -1
		number = 19
	}
}

// ---------- Jugando ----------

// Al crear el enemigo de la partida (self = enemigo)
function elem_poner(_e)
{
	if (_e == 0) exit
	elem = _e
	el_fuego = elem_parte(_e, 0)
	el_hielo = elem_parte(_e, 1)
	elem_roca = elem_parte(_e, 2)
	el_aire = elem_parte(_e, 3)
	el_energia = elem_parte(_e, 4)
	el_tf = 75
	el_th = 40
	el_golpe = 0
	el_anim = random(10)
	el_sube = 0
	if (el_aire > 0) wings = 0
	if (!instance_exists(obj_elemental))
		instance_create_depth(x, y, -200, obj_elemental)
}

function elem_tiene()
{
	return (variable_instance_exists(id, "elem") && variable_instance_exists(id, "elem_roca"))
}

// Al recibir un golpe mortal (principio de Other_10 / Other_11): true si la roca lo aguanta
function elem_aguanta()
{
	if (!elem_tiene() || elem_roca <= 0) return false
	if (el_golpe <= 0)
	{
		elem_roca -= 1
		el_golpe = 12
		snd3dw_stop(scr_snd_break())
		snd3dw_play(scr_snd_break(), 0, false)
		for (var _i = 0; _i < 4; _i++)
			with (instance_create(x + ((_i mod 2) ? 5 : -5), y + 8, obj_shard))
			{
				hspeed = ((_i mod 2) ? 1 : -1) * (1 + (_i div 2) * 0.5)
				vspeed = -2 - (_i div 2)
				gravity = 0.25
			}
	}
	return true
}

// Mario salta encima de un enemigo de roca: rebota y le quita uno (también con salto giratorio y Yoshi)
function elem_pisar(_m)
{
	if (!elem_tiene() || elem_roca <= 0 || _m.invincible == -1 || _m.vspeed < 0) return false
	if (_m.bbox_bottom >= ((bbox_top - vspeed) + 8)) return false
	with (_m)
		event_user(1)
	elem_aguanta()
	return true
}

function elem_mario_lado()
{
	var _m = instance_nearest(x, y, obj_mario)
	return (_m != noone && _m.x < x) ? -1 : 1
}

// Cada paso de un enemigo con elementales (self = enemigo; lo llama obj_elemental)
function elem_paso()
{
	if (el_golpe > 0) el_golpe--
	el_anim += 0.24
	if (outside_view()) exit
	var _quieta = (object_index == obj_jumppiranha)
	// Energía: más rápido
	if (el_energia > 0 && !_quieta && hspeed != 0)
	{
		var _v = ((object_index == obj_monty_chase) ? 1.5 : 0.5) * (1 + el_energia)
		if (object_index == obj_monty_chase) _v = 1.5 + el_energia * 0.75
		if (swimming == 1) _v = 0.3 + el_energia * 0.3
		if (abs(hspeed) < _v)
			hspeed = sign(hspeed) * _v
	}
	// Aire: flota encima de un torbellino, subiendo y bajando
	if (el_aire > 0 && (!_quieta || inup == 0))
	{
		gravity = 0
		var _suelo = collision_rectangle(bbox_left, bbox_bottom, bbox_right, (bbox_bottom + 40), obj_solidtop, 0, 1)
		if (_suelo)
			vspeed = -0.5
		else
			vspeed = 0.18
		if (vspeed < 0 && collision_rectangle(bbox_left, (bbox_top - 2), bbox_right, bbox_top, obj_solid, 1, 1))
			vspeed = 0
		if (hspeed == 0 && !_quieta && object_index != obj_spike && object_index != obj_rocangrejo)
			hspeed = 0.5 * direct
	}
	var _cx = (bbox_left + bbox_right) / 2, _cy = (bbox_top + bbox_bottom) / 2
	// Fuego: bolas (1 y 2) o llamaradas (3 y 4) hacia Mario
	if (el_fuego > 0)
	{
		el_tf--
		if (el_tf <= 0)
		{
			var _d = elem_mario_lado()
			switch (el_fuego)
			{
				case 1: el_tf = 75; break
				case 2: el_tf = 40; break
				case 3: el_tf = 80; break
				default: el_tf = 50
			}
			if (el_fuego < 3)
			{
				with (instance_create((_cx + _d * 6), (_cy - 4), obj_fireball_bro))
				{
					hspeed = 2.5 * _d
					direct = _d
				}
			}
			else
			{
				var _snd = (global.apariencia == 3) ? snd_NSMBU_bowser_fire : snd_SMB3_bowser_fire
				snd3dw_stop(_snd)
				snd3dw_play(_snd, 0, false)
				with (instance_create((_cx + _d * 8), (_cy - 4), (global.apariencia == 3) ? obj_NSMBU_bowser_fire : obj_bowser_fire))
				{
					hspeed = 2 * _d
					vspeed = 0
					direct = _d
				}
			}
		}
	}
	// Hielo: bolas de nieve (1 y 2) o carámbanos que caen encima de Mario (3 y 4)
	if (el_hielo > 0)
	{
		el_th--
		if (el_th <= 0)
		{
			if (el_hielo < 3)
			{
				var _d2 = elem_mario_lado()
				el_th = (el_hielo == 1) ? 80 : 40
				snd3dw_stop(snd_NSMBU_snowball)
				snd3dw_play(snd_NSMBU_snowball, 0, false)
				with (instance_create((_cx + _d2 * 6), (_cy - 4), obj_snowball_bro))
					hspeed = 2.4 * _d2
			}
			else
			{
				var _m = instance_nearest(x, y, obj_mario)
				if (_m != noone && _m.y > y && abs(_m.x - _cx) < 32)
				{
					el_th = 120
					snd3dw_stop(snd_NSMBU_snowball_freeze)
					snd3dw_play(snd_NSMBU_snowball_freeze, 0, false)
					elem_carambano(_cx, bbox_bottom + 2, el_hielo == 4)
				}
			}
		}
	}
}

function elem_carambano(_x, _y, _grande)
{
	with (instance_create(_x, _y, _grande ? obj_icicle : obj_mini_icicle))
	{
		no_vuelve = 1   // este no reaparece
		rot = 1
		caer = 1        // tiembla un momento y se cae
		alarm[0] = 14
	}
}

// Encima de los enemigos: torbellino, tinte de roca y energía (Draw de obj_elemental)
function elem_dibujar()
{
	if (el_aire > 0)
	{
		var _t = (global.apariencia == 3) ? spr_NSMBU_mini_bortice : spr_mini_bortice
		draw_sprite(_t, floor(el_anim) mod sprite_get_number(_t), x, (bbox_bottom + 16))
	}
	if (elem_roca > 0 || el_golpe > 0)
	{
		var _a = (elem_roca >= 50) ? 0.6 : 0.42
		if (el_golpe > 0) _a = ((el_golpe div 2) mod 2) ? 0.9 : 0.2
		gpu_set_fog(true, (el_golpe > 0) ? c_white : make_colour_rgb(150, 112, 72), 0, 1)
		if (object_index == obj_jumppiranha)
		{
			switch inup
			{
				case 1: draw_sprite_ext(sprite_index, image_index, x, (y + 16), 1, -1, 0, c_white, _a); break
				case 2: draw_sprite_ext(sprite_index, image_index, (x + 8), (y + 8), 1, 1, 270, c_white, _a); break
				case 3: draw_sprite_ext(sprite_index, image_index, (x - 8), (y + 8), 1, 1, 90, c_white, _a); break
				default: draw_sprite_ext(sprite_index, image_index, x, y, 1, 1, 0, c_white, _a)
			}
		}
		else
			draw_sprite_ext(sprite_index, image_index, suave(x), y, (object_index == obj_rocangrejo) ? 1 : direct, 1, image_angle, c_white, _a)
		gpu_set_fog(false, c_white, 0, 1)
	}
	if (el_energia > 0)
		draw_sprite((el_energia >= 2) ? spr_energy_lvl2_element : spr_energy_element, floor(el_anim * 1.5) mod 8, (x - 8), (bbox_top - 12))
}

// (el Draw de obj_parent_resource lo usan todos los objetos: solo los enemigos con elementales)
function elem_res_dibujar_si()
{
	if (elem != 0 && elem_niveles(object_index, 0) > 0)
		elem_res_dibujar()
}
