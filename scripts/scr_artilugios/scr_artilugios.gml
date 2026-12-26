// Cinta transportadora, panel turbo, bloques de pinchos de colores y botones N / infinitos.
// Lo que distingue a cada uno en el editor va en el campo elem de obj_parent_resource (se guarda en el nivel):
//   obj_spikeblock_res: color (0 rojo, 1 azul, 2 verde, 3 rosa, 4 amarillo)
//   obj_pswitch_res:    unidades = botón (0 P, 1 N roja, 2 N verde) y +10 si es infinito
//   enemigos:           elementales (ver scr_elementales)

// ---------- Cinta transportadora ----------

// Sitio libre al lado (_d: 1 derecha, -1 izquierda) para que la cinta empuje (self = lo empujado)
function cinta_libre(_d, _v)
{
	var _x1 = (_d > 0) ? bbox_right : (bbox_left - _v)
	var _x2 = (_d > 0) ? (bbox_right + _v) : bbox_left
	var _y1 = bbox_top + 4, _y2 = max(bbox_bottom - 4 - rampa_pie(), _y1)
	if (collision_rectangle(_x1, _y1, _x2, _y2, obj_solid, 1, 1)) return false
	if (collision_rectangle(_x1, _y1, _x2, _y2, obj_cannon, 1, 1)) return false
	if (collision_rectangle(_x1, _y1, _x2, _y2, obj_bullebill_base, 1, 1)) return false
	if (collision_rectangle(_x1, _y1, _x2, _y2, (_d > 0) ? obj_onewaygate_left : obj_onewaygate_right, 1, 1)) return false
	return true
}

// Mario encima de una cinta (self = obj_mario / obj_marioU)
function cinta_paso()
{
	if (!instance_exists(obj_cinta_parent) || vspeed < 0 || instance_exists(obj_deadmario)) exit
	var _c = collision_rectangle(bbox_left, (bbox_bottom + 1), bbox_right, (bbox_bottom + 2), obj_cinta_parent, 0, 0)
	if (_c == noone || _c.image_speed == 0 || bbox_bottom > (_c.y + 4)) exit
	var _d = -sign(_c.image_speed), _v = abs(_c.image_speed)
	if (cinta_libre(_d, _v))
		x += (_d * _v)
}

// Enemigos, caparazones y objetos encima de esta cinta (self = obj_cinta / obj_cinta_switch)
function cinta_llevar()
{
	if (image_speed == 0 || instance_exists(obj_deadmario) || !instance_exists(obj_mario)) exit
	var _tipos = [obj_physicsparent, obj_key]
	for (var _t = 0; _t < 2; _t++)
	{
		if (!instance_exists(_tipos[_t])) continue
		var _l = ds_list_create()
		var _n = collision_rectangle_list(x, (y - 3), (x + (size_x * 16) - 1), (y - 1), _tipos[_t], 0, 1, _l, false)
		for (var _i = 0; _i < _n; _i++)
		{
			var _q = _l[| _i]
			var _d = -sign(image_speed), _v = abs(image_speed), _yy = y
			with (_q)
			{
				if (vspeed == 0 && gravity == 0 && bbox_bottom <= (_yy + 1) && object_index != obj_grinder && (!variable_instance_exists(id, "held") || held == 0) && cinta_libre(_d, _v))
					x += (_d * _v)
			}
		}
		ds_list_destroy(_l)
	}
}

// ---------- Panel turbo ----------
#macro TURBO_VEL 5

function turbo_sprite()
{
	switch (global.apariencia)
	{
		case 0: return spr_SMB_dashpanel
		case 1: return spr_SMB3_dashpanel
		case 3: return spr_NSMBU_dashpanel
	}
	return spr_dashpanel
}

// Mario encima de un panel turbo: sale lanzado hacia donde corre (o mira) con el medidor P lleno
function turbo_paso()
{
	if (!instance_exists(obj_dashpanel) || vspeed < 0 || instance_exists(obj_deadmario)) exit
	var _p = collision_rectangle(bbox_left, (bbox_bottom + 1), bbox_right, (bbox_bottom + 2), obj_dashpanel, 0, 0)
	if (_p == noone || bbox_bottom > (_p.y + 4)) exit
	var _d = (abs(hspeed) > 0.3) ? sign(hspeed) : direct
	if (_d == 0) _d = 1
	hspeed = (TURBO_VEL * _d)
	if (_p.luz <= 0)
	{
		snd3dw_stop(snd_panel_turbo)
		snd3dw_play(snd_panel_turbo, 0, false)
	}
	_p.luz = 24
	with (obj_levelmanager)
	{
		if (pmeter < 6)
		{
			pmeter = 6
			alarm[7] = -1
			alarm[8] = 300
			alarm[9] = 7
			if (global.apariencia == 1)
				snd3dw_play(snd_pmeter, 1, true)
		}
	}
}

// ---------- Bloques de pinchos de colores ----------
#macro PINCHO_CICLO 1750
#macro PINCHO_AVISO 600

function pincho_sprite()
{
	switch (global.apariencia)
	{
		case 0: return spr_SMB_spikeblock
		case 1: return spr_SMB3_spikeblock
		case 3: return spr_NSMBU_spikeblock
	}
	return spr_spikeblock
}

// ¿Tiene los pinchos fuera? Rojo/azul y verde/rosa van con los interruptores; el amarillo, solo
function pincho_fuera(_c)
{
	switch (_c)
	{
		case 0: return (global.onoffblock == 0)
		case 1: return (global.onoffblock != 0)
		case 2: return (global.onoffblock2 == 0)
		case 3: return (global.onoffblock2 != 0)
	}
	return ((((current_time - global.pincho_t0) div PINCHO_CICLO) mod 2) == 0)
}

// El amarillo avisa antes de sacarlos: el último ratito de estar escondidos se queda a medias, sin hacer daño
function pincho_avisa(_c)
{
	if (_c != 4) return false
	var _t = (current_time - global.pincho_t0) mod (PINCHO_CICLO * 2)
	return (_t >= (PINCHO_CICLO * 2 - PINCHO_AVISO))
}

// Con los pinchos fuera hace daño por los cuatro lados (self = obj_spikeblock)
function pincho_danar()
{
	var _x1 = bbox_left - 2, _y1 = bbox_top - 2, _x2 = bbox_right + 2, _y2 = bbox_bottom + 5
	with (obj_mario)
	{
		if (bbox_right < _x1 || bbox_left > _x2 || bbox_bottom < _y1 || bbox_top > _y2) continue
		if (global.yoshi > 0 && bbox_bottom <= (_y1 + 6)) continue            // con Yoshi o el zapato se puede pisar
		if (instance_exists(obj_helmet) && bbox_top >= (_y2 - 8)) continue    // con casco, desde abajo no
		event_user(0)
	}
}

function pincho_ventana()
{
	with (instance_create((x + 8), (y + 9), obj_ventana))
	{
		id_object = other.id
		sprite_index = spr_riel_ventana
		number = 16
	}
}

function pincho_ventana_botones()
{
	if (!instance_exists(id_object)) exit
	for (var _k = 0; _k < 5; _k++)
	{
		var _b = instance_create(x - 142 + _k * 25, y - 39, obj_window_button)
		_b.id_object = id_object
		_b.index_object = 251 + _k
		_b.image_index = (id_object.elem == _k) ? 1 : 0
		_b.transform = _k
	}
}

function pincho_cambiar(_c)
{
	art_humo(1)
	global.pincho_color = _c
	elem = _c
	with (obj_card_item)
	{
		if (obj == obj_spikeblock_res)
			obj_draw = 251 + _c
	}
}

function art_humo(_dx)
{
	with (instance_create(x + _dx * 8, y + _dx * 8, obj_smoke))
	{
		sprite_index = spr_effect_transform
		image_speed = 0.3
	}
}

// ---------- Botones N e infinitos (obj_pswitch con elem) ----------

function boton_sprite()
{
	switch (global.apariencia)
	{
		case 0: return spr_SMB_nswitch
		case 1: return spr_SMB3_nswitch
		case 3: return spr_NSMBU_nswitch
	}
	return spr_nswitch
}

// Fotograma: 0-3 N roja/verde/azul/rosa, 4-7 infinito, 8-15 los mismos más claros (los infinitos parpadean)
function boton_fotograma(_e, _jugando)
{
	var _b = _e mod 10, _inf = (_e >= 10), _c = 2
	if (_b == 1) _c = (_jugando && global.onoffblock != 0) ? 2 : 0
	else if (_b == 2) _c = (_jugando && global.onoffblock2 != 0) ? 3 : 1
	var _f = _c + (_inf ? 4 : 0)
	if (_inf && _jugando && ((current_time div 250) mod 2) == 1) _f += 8
	return _f
}

function boton_carta(_e)
{
	switch (_e)
	{
		case 1: return 256
		case 2: return 257
		case 10: return 258
		case 11: return 259
		case 12: return 260
	}
	return 117
}

// Cambia un interruptor on/off (rojo/azul o verde/rosa) aunque no haya bloques ON/OFF en el nivel
function onoff_cambiar(_verde)
{
	switch global.apariencia
	{
		case 0: snd3dw_play(snd_SMB_switch, 0, false); break
		case 1: snd3dw_play(snd_SMB3_switch, 0, false); break
		case 2: snd3dw_play(snd_warning, 0, false); break
		case 3: snd3dw_play(snd_NSMBU_switch, 0, false); break
	}
	if (_verde)
		global.onoffblock2 = (global.onoffblock2 == 0) ? 1 : 0
	else
		global.onoffblock = (global.onoffblock == 0) ? 1 : 0
	with (obj_onoffblock)
	{
		sprite_index = onoff_sprite(verde, verde ? global.onoffblock2 : global.onoffblock)
		enable = 1
		alarm[4] = 5
	}
}

// Pisado o golpeado (self = obj_pswitch). Devuelve true si es N o infinito (el P normal sigue como siempre)
function boton_pulsar()
{
	if (elem == 0) return false
	var _inf = (elem >= 10), _b = elem mod 10
	if (_inf)
	{
		// Mientras siga alguien encima no vuelve a contar
		var _ya = (pisado > 0)
		pisado = 6
		if (_ya) return true
	}
	if (global.apariencia == 3)
	{
		with (instance_create(x, y, obj_smoke))
			sprite_index = spr_NSMBU_ppress_anim
	}
	if (_b == 0)
	{
		snd3dw_play(scr_snd_pwarning(), 0, false)
		with (obj_levelmanager)
		{
			pwarning = 0
			alarm[10] = 600
			event_user(1)
		}
	}
	else
		onoff_cambiar(_b == 2)
	if (!_inf)
	{
		with (instance_create(x, y, obj_pswitch_press))
		{
			sprite_index = boton_sprite()
			image_index = 16 + ((_b == 2) ? 1 : 0)
		}
		instance_destroy()
	}
	return true
}

function boton_ventana()
{
	with (instance_create((x + 8), (y + 9), obj_ventana))
	{
		id_object = other.id
		sprite_index = spr_windows_4
		s_contorno_1 = other.wings
		number = 17
	}
}

// Alas, infinito y los otros dos botones (los que no es ahora mismo)
function boton_ventana_botones()
{
	if (!instance_exists(id_object)) exit
	var _e = id_object.elem, _b = _e mod 10, _w = instance_create((x - 117), (y - 39), obj_button_wings)
	_w.id_object = id_object
	_w.s_index = 1
	_w.s_contorno = s_contorno_1
	var _i = instance_create((x - 92), (y - 39), obj_window_button)
	_i.id_object = id_object
	_i.icono = spr_icono_infinito
	_i.image_index = (_e >= 10) ? 1 : 0
	_i.transform = 9
	var _px = x - 67
	for (var _k = 0; _k < 3; _k++)
	{
		if (_k == _b) continue
		var _n = instance_create(_px, (y - 39), obj_window_button)
		_n.id_object = id_object
		_n.index_object = boton_carta(_k)
		_n.transform = _k
		_px += 25
	}
}

function boton_cambiar(_t)
{
	art_humo(0)
	if (_t == 9)
		elem = (elem >= 10) ? (elem - 10) : (elem + 10)
	else
		elem = _t + ((elem >= 10) ? 10 : 0)
	global.boton_elem = elem
	with (obj_card_item)
	{
		if (obj == obj_pswitch_res)
			obj_draw = boton_carta(global.boton_elem)
	}
}

// Al empezar a jugar
function artilugios_jugar()
{
	global.pincho_t0 = current_time
	if (!instance_exists(obj_niebla))
		instance_create_depth(x, y, -12, obj_niebla)
	with (obj_dashpanel_res)
	{
		visible = false
		instance_create(x, y, obj_dashpanel)
	}
	with (obj_spikeblock_res)
	{
		visible = false
		with (instance_create(x, y, obj_spikeblock))
			color = other.elem
	}
}

// Al volver al editor
function artilugios_borrar()
{
	with (obj_dashpanel) instance_destroy()
	with (obj_spikeblock) instance_destroy()
	with (obj_elemental) instance_destroy()
	with (obj_niebla) instance_destroy()
}
