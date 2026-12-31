// Sonidos pegados a un enemigo, a un objeto o al jugador.
// En el editor el sonido (obj_*_snd_res) sigue a su dueño: elem = 1 (se guarda con el nivel) y pega = la instancia.
// Jugando suenan al matar al enemigo, al romper lo que se rompe o al golpear lo que no. En el jugador no hacen nada.

// Desde el arranque: instance_create lo mira siempre
global.pega_l = []
global.pega_modo = 0
global.pega_vs = 0
global.pega_tubo = false
function pegado_init()
{
	global.pega_l = []       // los que hay en esta partida (pegado_empezar)
	global.pega_modo = 0     // 0 nada, 1 creando el nivel, 2 jugando
	global.pega_vs = 0       // velocidad vertical del jugador en el paso anterior
}
// Bloques que no hacen nada: ni se pega ni se puede dejar un sonido encima
function pegado_macizo(_o)
{
	switch (_o)
	{
		case obj_pipebase_res:
		case obj_base_res:
		case obj_rock_res:
		case obj_cinta_res:
		case obj_cinta_on_res:
		case obj_pinchos_res:
		case obj_spikeblock_res:
		case obj_balancin_res:
		case obj_serpiente_res:
		case obj_tubot_res:
			return true
	}
	return false
}
function pegado_tapado(_x, _y)
{
	var _si = false
	with (obj_parent_resource)
	{
		if (!pegado_macizo(object_index)) continue
		if (bbox_left > _x + 11 || bbox_right < _x + 4 || bbox_top > _y + 11 || bbox_bottom < _y + 4) continue
		_si = true
	}
	return _si
}
// (self = sonido) Su sitio en el dueño: si es grande, siempre su casilla de abajo a la derecha
function pegado_sitio()
{
	if (pega.bbox_right - pega.bbox_left > 20) pega_dx = floor((pega.bbox_right - 4) / 16) * 16 - pega.x
	if (pega.bbox_bottom - pega.bbox_top > 20) pega_dy = floor((pega.bbox_bottom - 4) / 16) * 16 - pega.y
}
// Aquí no se puede pegar (terreno, y lo que ni se rompe ni se golpea)
function pegado_no(_o)
{
	if (_o == obj_resource_empty || _o == obj_ground || _o == obj_slopes || _o == obj_ground_slope || _o == obj_slopesa) return true
	if (_o == obj_semisolid_platform1 || _o == obj_mushroom_platform_res || _o == obj_rails_res || _o == obj_arrow_res) return true
	if (pegado_macizo(_o)) return true
	return (_o == obj_parent_sounds || object_is_ancestor(_o, obj_parent_sounds))
}
// El objeto (o el jugador) que hay en esa casilla, o noone
function pegado_dueno(_x, _y)
{
	var _r = noone, _a = 9999999
	with (obj_parent_resource)
	{
		if (pegado_no(object_index)) continue
		if (bbox_left > _x + 11 || bbox_right < _x + 4 || bbox_top > _y + 11 || bbox_bottom < _y + 4) continue
		var _s = (bbox_right - bbox_left + 1) * (bbox_bottom - bbox_top + 1)
		if (_s < _a) { _a = _s; _r = id }
	}
	if (_r == noone)
	{
		with (obj_mario_editor)
		{
			if (bbox_left > _x + 11 || bbox_right < _x + 4 || bbox_top > _y + 11 || bbox_bottom < _y + 4) continue
			_r = id
		}
	}
	return _r
}
// El sonido que lleva pegado (o noone)
function pegado_de(_d)
{
	var _r = noone
	if (_d == noone) return _r
	with (obj_parent_sounds) if (elem == 1 && pega == _d) _r = id
	return _r
}
// Pega este sonido (_s) a lo que haya en su casilla; si no hay nada se queda suelto
function pegado_poner(_s)
{
	if (_s == noone || !instance_exists(_s)) exit
	if (!object_is_ancestor(_s.object_index, obj_parent_sounds)) exit
	with (_s)
	{
		var _d = pegado_dueno(x, y), _otro = pegado_de(_d)
		pega = noone
		elem = 0
		if (_d != noone && (_otro == noone || _otro == id))
		{
			pega = _d
			pega_j = (_d.object_index == obj_mario_editor)
			elem = 1
			pega_dx = x - _d.x
			pega_dy = y - _d.y
			pegado_sitio()
			pega_falta = 0
			depth = -9   // delante del jugador, que va a -8
			laller = -9
		}
		else
		{
			depth = -7
			laller = -7
		}
	}
}
// Cada paso, en el editor (obj_parent_sounds Step_2)
function pegado_seguir()
{
	if (elem != 1)
	{
		if (pega_mask) { pega_mask = false; mask_index = -1; exception = 0 }
		exit
	}
	if (obj_levelmanager.editor != 1 || drag == 1 || alarm[0] >= 0) exit
	if (pega == noone)   // recién cargado: su dueño es el que está en su casilla
	{
		pega_falta++
		if (pega_falta < 3) exit
		var _f = pega_falta
		pegado_poner(id)
		if (pega == noone && _f < 40) { elem = 1; pega_falta = _f }
		exit
	}
	if (!instance_exists(pega) && pega_j)   // el muñeco del jugador se crea de nuevo al volver de jugar
	{
		if (instance_exists(obj_mario_editor)) pega = instance_find(obj_mario_editor, 0)
		exit
	}
	if (!instance_exists(pega))
	{
		instance_activate_object(pega)   // puede estar dormido por quedar fuera de la pantalla
		pega_falta++
		if (pega_falta < 4) exit
		// lo han borrado o ha cambiado de forma (pequeño / grande)
		pegado_poner(id)
		if (pega == noone) instance_destroy()
		exit
	}
	pega_falta = 0
	pegado_sitio()
	x = pega.x + pega_dx
	y = pega.y + pega_dy
	x_draw = pega.x_draw + pega_dx
	y_draw = pega.y_draw + pega_dy
	x_start = x
	y_start = y
	// Con el menú de sonidos cerrado no estorba al colocar cosas; y no se duerme, para poder seguir al dueño
	exception = 1
	pega_mask = true
	mask_index = (obj_levelmanager.editor_sonidos == 1) ? -1 : spr_sin_choque
}
// Con el menú de sonidos cerrado su máscara está fuera del nivel: que no lo borre el "fuera de la sala"
function pegado_seguro()
{
	if (elem != 1) return false
	return object_is_ancestor(object_index, obj_parent_sounds)
}
// Clic en el editor con el menú de sonidos abierto (obj_cursor Mouse_53): coger el sonido pegado o pegar el elegido
function pegado_clic()
{
	if (obj_levelmanager.editor_sonidos != 1 || global.cursor != 0 || global.editor_activity != 1) return false
	if (obj_cursor.dont_move != 0 && obj_cursor.dont_move != 2) return false
	if (global.resource_create == 1 || instance_exists(obj_edit_menu)) return false
	var _x = floor(mouse_x / 16) * 16, _y = floor(mouse_y / 16) * 16
	var _d = pegado_dueno(_x, _y)
	if (_d == noone) return false
	if (instance_position(mouse_x, mouse_y, obj_parent_sounds) != noone) return false   // se coge él solo
	var _s = pegado_de(_d)
	if (_s != noone)
	{
		with (_s)
		{
			x = _x
			y = _y
			x_draw = x
			y_draw = y
			event_perform(ev_mouse, ev_left_press)
		}
		return true
	}
	if (global.select_resource == obj_resource_empty || !object_is_ancestor(global.select_resource, obj_parent_sounds)) return false
	global.resource_create = 1
	with (obj_cursor) event_user(1)
	return true
}
// Con el menú de sonidos abierto, el clic en el jugador es para su sonido y no para moverlo (obj_mario_editor Mouse_4)
function pegado_jugador()
{
	if (obj_levelmanager.editor_sonidos != 1) return false
	if (pegado_de(id) != noone) return true
	return (global.select_resource != obj_resource_empty && object_is_ancestor(global.select_resource, obj_parent_sounds))
}

// ---- Jugando ----

// Principio de scr_edit_to_play: qué sonidos van pegados y a quién
function pegado_empezar()
{
	global.pega_l = []
	global.pega_modo = 0
	with (obj_parent_sounds)
	{
		if (elem != 1) continue
		if (pega == noone || !instance_exists(pega)) pegado_poner(id)
		// (el del jugador, si no está su muñeco, tampoco hace nada)
		array_push(global.pega_l, {res: pega, snd: id, son: noone, inst: noone, nuevo: noone, nuevo_t: -9, lx: 0, ly: 0, visto: false, espera: 0, tocado: false, frena: 0, ini: false, hecho: false})
	}
	if (array_length(global.pega_l) > 0) global.pega_modo = 1
}
// instance_create: apunta lo que sale de cada objeto del editor y, jugando, en qué se convierte cada enemigo
function pegado_nace(_de, _n)
{
	var _l = global.pega_l
	for (var _i = 0; _i < array_length(_l); _i++)
	{
		var _p = _l[_i]
		if (global.pega_modo == 1)
		{
			if (_p.snd == _de) { if (_p.son == noone) _p.son = _n }
			else if (_p.res == _de && _p.inst == noone) _p.inst = _n
		}
		else if (_p.inst == _de && pegado_sigue_vivo(_n.object_index))
		{
			_p.nuevo = _n
			_p.nuevo_t = current_time
		}
	}
}
// Lo que deja al desaparecer sigue siendo él (caparazón, enemigo pequeño, bloque que gira…)
function pegado_sigue_vivo(_o)
{
	if (_o == obj_flipblock_anim || _o == obj_flipblock || _o == obj_donut || _o == obj_coin) return true   // (moneda: ladrillo con el P)
	return (object_is_ancestor(_o, obj_enemyparent) || object_is_ancestor(_o, obj_enemyparent_held) || object_is_ancestor(_o, obj_bossparent))
}
// Final de scr_edit_to_play
function pegado_listos()
{
	if (global.pega_modo != 1) exit
	var _l = global.pega_l, _q = []
	for (var _i = 0; _i < array_length(_l); _i++)
	{
		var _p = _l[_i]
		if (_p.son == noone || !instance_exists(_p.son)) continue
		if (_p.inst == noone && _p.res != noone && _p.res.object_index != obj_mario_editor) continue   // no sale nada de él: se queda como sonido normal
		_p.son.x = -5000
		_p.son.y = -5000
		if (_p.inst != noone) array_push(_q, _p)
	}
	global.pega_l = _q
	global.pega_modo = (array_length(_q) > 0) ? 2 : 0
	global.pega_vs = 0
}
function pegado_despertar()
{
	if (global.pega_modo != 2) exit
	for (var _i = 0; _i < array_length(global.pega_l); _i++) instance_activate_object(global.pega_l[_i].son)
}
function pegado_suena(_p)
{
	var _s = _p.son
	if (_s == noone || !instance_exists(_s) || instance_exists(obj_player_goal_parent)) exit
	// los de música no se pisan entre ellos
	if (_s.object_index == obj_boss_or && (global.boss_music != 0 || global.ef_repeat != 0 || instance_exists(obj_efecto_musica))) exit
	if (_s.object_index == obj_bonus_or && (global.bonus_music != 0 || instance_exists(obj_efecto_musica))) exit
	if (_s.object_index == obj_n64_or && (global.n64_music != 0 || global.ef_repeat != 0 || instance_exists(obj_efecto_musica))) exit
	with (_s)
	{
		x = _p.lx - 8
		y = _p.ly - 8
		event_user(0)
		x = -5000
		y = -5000
	}
}
// Objetos que se activan: 1 = se está usando ahora, 0 = no, -1 = no es de estos
function pegado_uso(_o, _ob, _entra)
{
	switch (_ob)
	{
		case obj_base:   // Coinbase y Keybase: al abrirse. Vacía es un bloque sin más
			if (_o.tipo < 0) return -1
			return (_o.fin > 0) ? 1 : 0
		case obj_spring:   // muelle: al impulsar
			return (_o.ready2 == 2) ? 1 : 0
		case obj_pswitch:
			return (_o.press == 1 || _o.pisado > 0) ? 1 : 0
		case obj_door:
		case obj_door_lock:
		case obj_door_switch:   // puertas: al entrar
			return (_o.image_speed > 0 && instance_exists(obj_doormario)) ? 1 : 0
		case obj_tuberia:   // tubería: al entrar por ella
			if (!_entra) return 0
			var _w = instance_find(obj_player_warp, 0)
			return (_w.x > _o.bbox_left - 20 && _w.x < _o.bbox_right + 20 && _w.y > _o.bbox_top - 28 && _w.y < _o.bbox_bottom + 28) ? 1 : 0
		case obj_checkpoint:
			return (global.checkpointroom == room && global.checkpoint_x == _o.x && global.checkpoint_y == _o.y && global.checkpoint_zona == global.zona) ? 1 : 0
		case obj_bumper:
			return (_o.ready > 0) ? 1 : 0
		case obj_bouncycloud:
			if (global.apariencia == 3) return (_o.sprite == spr_NSMBU_bouncycloud_b) ? 1 : 0
			return (_o.ready > 0) ? 1 : 0
		case obj_donut:   // al caerse
			return (_o.gravity > 0) ? 1 : 0
	}
	return -1
}
// Cada paso jugando (obj_levelmanager Step_2)
function pegado_paso()
{
	if (global.pega_modo != 2 || instance_exists(obj_menu_pausa)) exit
	// entrando por una puerta o una tubería no hay obj_mario
	var _tubo = instance_exists(obj_player_warp), _entra = (_tubo && !global.pega_tubo)
	global.pega_tubo = _tubo
	if (!instance_exists(obj_mario) && !_tubo && !instance_exists(obj_doormario)) exit
	var _l = global.pega_l, _m = instance_exists(obj_mario) ? instance_find(obj_mario, 0) : noone, _vs = 0
	if (_m != noone) _vs = _m.vspeed
	var _x1 = vista_x() - 100, _x2 = vista_x() + vista_w() + 100
	for (var _i = array_length(_l) - 1; _i >= 0; _i--)
	{
		var _p = _l[_i], _o = _p.inst
		if (_p.frena > 0) _p.frena--
		if (instance_exists(_o))
		{
			_p.visto = true
			_p.espera = 0
			_p.lx = (_o.bbox_left + _o.bbox_right + 1) / 2
			_p.ly = (_o.bbox_top + _o.bbox_bottom + 1) / 2
			var _ob = _o.object_index, _da = false, _uso = pegado_uso(_o, _ob, _entra)
			if (_uso >= 0) _da = (_uso == 1)   // tiene su propia forma de activarse
			else if (_ob == obj_flipblock || _ob == obj_flipblock_anim) _da = false   // se rompe: suena al romperse
			else if (object_is_ancestor(_ob, obj_blockparent)) _da = (_o.ready == 1)
			else if (_m != noone && (object_is_ancestor(_ob, obj_solid) || object_is_ancestor(_ob, obj_physicssolid)))
			{
				// cabezazo del jugador
				_da = (global.pega_vs < 0 && _vs >= 0 && _m.bbox_top >= _o.bbox_bottom - 2 && _m.bbox_top <= _o.bbox_bottom + 5 && _m.bbox_right > _o.bbox_left + 1 && _m.bbox_left < _o.bbox_right - 1)
			}
			if (!_p.ini)
			{
				_p.ini = true
				_p.tocado = _da   // ya estaba así al empezar (un punto de control)
			}
			if (_da && !_p.tocado && _p.frena == 0)
			{
				_p.frena = 12
				// al abrirse o pisarse desaparecen solos: que no suenen otra vez
				if (_ob == obj_base || _ob == obj_donut || (_ob == obj_pswitch && _o.press == 1)) _p.hecho = true
				pegado_suena(_p)
			}
			_p.tocado = _da
			continue
		}
		// Ya no está: o se ha transformado, o lo han matado / roto, o duerme fuera de la pantalla
		if (_p.nuevo != noone && current_time - _p.nuevo_t < 120 && instance_exists(_p.nuevo))
		{
			if (_p.nuevo.object_index == obj_flipblock_anim) pegado_suena(_p)
			_p.inst = _p.nuevo
			_p.hecho = false
			_p.nuevo = noone
			continue
		}
		var _cerca = (_p.lx > _x1 && _p.lx < _x2)
		if (_p.visto)
		{
			_p.visto = false
			if (_cerca)
			{
				if (!_p.hecho && _p.ly < room_height && _p.ly > -80) pegado_suena(_p)   // caerse por un hoyo no cuenta
				array_delete(_l, _i, 1)
			}
		}
		else if (_cerca)
		{
			_p.espera++
			if (_p.espera > 60) array_delete(_l, _i, 1)   // desapareció mientras no se le veía
		}
	}
	global.pega_vs = _vs
	if (array_length(_l) == 0) global.pega_modo = 0
}

// ¿Hay algo que no sea un sonido en la casilla del ratón? Encima de un sonido se puede construir, pero solo si lo demás está
// libre: antes no se miraba y, con el botón apretado, se ponía un bloque nuevo en cada fotograma (parpadeaba y se amontonaban)
function casilla_ocupada()
{
	var _x = floor(mouse_x / 16) * 16, _y = floor(mouse_y / 16) * 16, _l = ds_list_create(), _r = false
	var _n = collision_rectangle_list(_x, _y, _x + 15, _y + 15, obj_parent_resource, true, true, _l, false)
	for (var i = 0; i < _n; i++)
	{
		var _q = _l[| i]
		if (!object_is_ancestor(_q.object_index, obj_parent_sounds)) { _r = true; break }
	}
	ds_list_destroy(_l)
	return _r
}

// (self = lo que se lleva en la mano) ¿Tropieza con algo en ese sitio? Los sonidos sueltos no cuentan: no se ven fuera de su
// modo y no dejaban soltar nada encima, sin que se supiera por qué
function pieza_tropieza(_x, _y)
{
	if (!place_meeting(_x, _y, obj_parent_resource)) return false
	if (!place_meeting(_x, _y, obj_parent_sounds)) return true
	var _l = ds_list_create(), _r = false, _n = instance_place_list(_x, _y, obj_parent_resource, _l, false)
	for (var i = 0; i < _n; i++)
	{
		var _q = _l[| i]
		if (!object_is_ancestor(_q.object_index, obj_parent_sounds)) { _r = true; break }
	}
	ds_list_destroy(_l)
	return _r
}
