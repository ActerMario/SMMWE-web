// Balancín y bloque serpiente de Super Mario Maker 2.
//   obj_balancin_res:  elem = largo en casillas (3 a 15)
//   obj_serpiente_res: elem = largo (3 a 12) + 100 si es la rápida; ruta = camino desde la cabeza (R, L, U, D)
#macro BALANCIN_MAX 45
#macro SERP_RUTA_MAX 120

// ---------- Balancín ----------

function balancin_sprite()
{
	switch (global.apariencia)
	{
		case 0: return spr_SMB_balancin
		case 1: return spr_SMB3_balancin
		case 3: return spr_NSMBU_balancin
	}
	return spr_balancin
}

// _n casillas de largo, girado _a grados sobre su eje (_x, _y)
function balancin_pinta(_n, _x, _y, _a, _al, _eje = 13)
{
	var _s = balancin_sprite()
	draw_sprite_ext(_s, clamp(_n, 3, 15) - 3, _x, _y, 1, 1, _a, c_white, _al)
	draw_sprite_ext(_s, _eje, _x, _y, 1, 1, 0, c_white, _al)
}

// Altura de la tabla en la columna _px, si cae entre _y0 e _y1 (o -1). Deja en global.bal_quien cuál es
function balancin_superficie(_px, _y0, _y1)
{
	var _r = -1, _q = noone
	with (obj_balancin)
	{
		var _c = dcos(ang), _s = dsin(ang)
		var _u = (_px - x + 8 * _s) / _c
		if (abs(_u) > ancho / 2) continue
		var _h = y - _u * _s - 8 * _c
		if (_h < _y0 || _h > _y1 + 1) continue
		if (_r < 0 || _h < _r) { _r = _h; _q = id }
	}
	global.bal_quien = _q
	return _r
}

// Lo que pesa cada cosa (self), como en SMM2: todos pesan 2, y Mario suma lo que lleva en la mano y su Yoshi
function balancin_peso()
{
	if (object_index == obj_mario || object_is_ancestor(object_index, obj_mario))
		return 2 + ((global.yoshi > 0) ? 2 : 0) + ((holding != 0) ? 2 : 0)
	return 2
}

// La física es la del código de SMM2: vel es la velocidad (píxeles por fotograma) a 8 píxeles del eje, positiva
// cuando baja la derecha, y el tope de la punta es de 2 píxeles por fotograma, sea cual sea el largo.

// (self = quien se apoya) Su peso empuja la tabla _b hacia su lado. Un culazo la hace girar de golpe.
// Devuelve true si la tabla lo lanza por los aires
function balancin_cargar(_b, _px, _vs)
{
	var _d = _px - _b.x
	if (_b.lanza != 0 && sign(_d) == -_b.lanza)
	{
		vspeed = -(abs(_b.vel) + (abs(_d) + 180) / 188 * 5)
		gravity = 0.3
		return true
	}
	if (_vs > 0 && object_index == obj_mario && groundpount != 0) balancin_golpazo(_b, _px)
	_b.par += balancin_peso() * _d
	// En un raíl se lleva a quien tenga encima
	if (_b.mov_x != 0 && !place_meeting(x + _b.mov_x, y, obj_solid)) x += _b.mov_x
	return false
}

// Un culazo o un Thwomp: la tabla gira de golpe y lanza lo que haya al otro lado
function balancin_golpazo(_b, _px)
{
	if (_px > _b.x && _b.ang > -BALANCIN_MAX) _b.golpe_d++
	if (_px < _b.x && _b.ang < BALANCIN_MAX) _b.golpe_i++
}

// Gira lo que toca este fotograma. Al llegar al tope rebota un poco (_f)
function balancin_girar(_f)
{
	var _antes = ang, _g = darccos(clamp(1 - vel * vel / 128, -1, 1))
	ang += (vel > 0) ? -_g : _g
	if (abs(ang) >= BALANCIN_MAX)
	{
		ang = BALANCIN_MAX * sign(ang)
		if (_antes != ang) vel = -vel * _f
		else if (sign(vel) == -sign(ang)) vel = 0
		lanza = 0
	}
	image_angle = ang
}

function balancin_paso()
{
	var _n = ancho / 16
	en_riel = false
	if (variable_instance_exists(id, "rl_suelto")) en_riel = !rl_suelto
	var _k = en_riel ? 0.6 : 1   // en un raíl cuesta más moverla
	mov_x = x - x_ant
	x_ant = x
	eje_t++
	if (golpe_d + golpe_i > 0)
	{
		vel = 0
		if (golpe_d != golpe_i)
		{
			lanza = (golpe_d > golpe_i) ? 1 : -1
			vel = lanza * 7.2 / (_n + 3) * _k
		}
	}
	golpe_d = 0
	golpe_i = 0
	if (lanza != 0)
	{
		par = 0
		balancin_girar(0.25)
		exit
	}
	var _a = 0
	if (abs(par) >= 15)   // casi en el centro no se inclina
	{
		_a = par / (_n * _n * 384) * _k
		if (abs(_a) < 0.0015) _a = 0.0015 * sign(par)
	}
	par = 0
	if (_a == 0) vel *= 0.95
	else vel = clamp(vel + _a, -2 / _n * _k, 2 / _n * _k)
	balancin_girar((_n + 3) / 36)
	if (_a != 0) exit
	// Sin peso vuelve poco a poco a ponerse recta
	if (abs(vel) < 0.00075 && abs(ang) < 0.125) { vel = 0; exit }
	vel += sign(ang) * max(0.001, min(abs(ang) / 25, 1) * 0.0025) * _k
}

// El dibujo del eje: en un raíl va girando, con la velocidad de cada estilo
function balancin_eje()
{
	if (!en_riel) return 13
	var _c = 10
	if (global.apariencia == 0) _c = 15
	if (global.apariencia == 3) _c = 2
	return 14 + (eje_t div _c) mod 8
}

// Editor: un tirador en cada extremo, como en SMM2 (poder_girar: 1 el derecho, 2 el izquierdo)
function balancin_ed_paso()
{
	image_xscale = elem
	image_yscale = 1
	if (poder_girar == 0) exit
	if (mouse_check_button(mb_left) && obj_levelmanager.editor == 1)
	{
		var _c = floor(mouse_x / 16) * 16
		var _n = clamp((poder_girar == 2) ? (x - _c) / 16 + elem : (_c - x) / 16 + 1, 3, 15)
		if (_n != elem && (poder_girar == 1 || _n < elem || x >= 16))
		{
			if (poder_girar == 2)   // la punta derecha se queda donde está
			{
				x -= 16 * sign(_n - elem)
				x_draw = x
			}
			elem += sign(_n - elem)
			snd3dw_stop(snd_rieles)
			snd3dw_play(snd_rieles, 0, false)
		}
	}
	else
	{
		poder_girar = 0
		obj_cursor.move_tuberia = 0
		snd3dw_play(snd_colocar_objectos, 0, false)
	}
}

// ¿Se puede tocar ahora un tirador del editor?
function tirador_puede()
{
	return (obj_levelmanager.editor == 1 && obj_levelmanager.editor_sonidos == 0 && global.resource_create == 0 && global.editor_activity == 1 && global.cursor == 0 && global.resource_block == 0
		&& obj_editormanager.expand_open == 0 && obj_editormanager.zoom == 0 && instance_exists(obj_cursor) && obj_cursor.dont_move == 0 && scr_insideview() && !instance_exists(obj_ventana))
}

// ---------- Bloque serpiente ----------

function serp_sprite()
{
	switch (global.apariencia)
	{
		case 0: return spr_SMB_serpiente
		case 1: return spr_SMB3_serpiente
		case 3: return spr_NSMBU_serpiente
	}
	return spr_serpiente
}

function serp_dx(_c)
{
	if (_c == "R") return 1
	if (_c == "L") return -1
	return 0
}
function serp_dy(_c)
{
	if (_c == "D") return 1
	if (_c == "U") return -1
	return 0
}

// Casillas del recorrido entero: primero las del cuerpo (de la cola a la cabeza) y luego las del camino
function serp_celdas(_x, _y, _n, _ruta)
{
	var _l = []
	for (var _i = 0; _i < _n; _i++) array_push(_l, [_x + 16 * _i, _y])
	var _px = _x + 16 * (_n - 1), _py = _y
	for (var _i = 1; _i <= string_length(_ruta); _i++)
	{
		var _c = string_char_at(_ruta, _i)
		_px += 16 * serp_dx(_c)
		_py += 16 * serp_dy(_c)
		array_push(_l, [_px, _py])
	}
	return _l
}

// (self = obj_serpiente) Pone los bloques en su sitio según lo avanzado (px)
function serp_poner()
{
	var _k = px div 16, _f = px mod 16, _n = largo
	var _ult = array_length(celdas) - 1
	for (var _j = 1; _j < _n; _j++)
	{
		var _c = celdas[min(_k + _j, _ult)]
		pz[_j] = [_c[0], _c[1]]
	}
	var _a = celdas[_k], _b = celdas[min(_k + 1, _ult)]
	pz[0] = [_a[0] + sign(_b[0] - _a[0]) * _f, _a[1] + sign(_b[1] - _a[1]) * _f]
	_a = celdas[min(_k + _n - 1, _ult)]
	_b = celdas[min(_k + _n, _ult)]
	dir_x = sign(_b[0] - _a[0])
	dir_y = sign(_b[1] - _a[1])
	pz[_n] = [_a[0] + dir_x * _f, _a[1] + dir_y * _f]
	for (var _j = 0; _j <= _n; _j++)
	{
		var _q = bloq[_j]
		if (!instance_exists(_q)) continue
		_q.x = floor(pz[_j][0])
		_q.y = floor(pz[_j][1])
	}
}

function serp_empezar()
{
	estado = 0
	px = 0
	t = 0
	bloq = []
	pz = []
	cae = array_create(largo + 1, 0)
	for (var _j = 0; _j <= largo; _j++)
	{
		array_push(bloq, instance_create(x, y, obj_serpiente_bloque))
		array_push(pz, [x, y])
	}
	serp_poner()
}

function serp_soltar()
{
	for (var _j = 0; _j < array_length(bloq); _j++)
	{
		instance_activate_object(bloq[_j])
		if (instance_exists(bloq[_j])) with (bloq[_j]) instance_destroy()
	}
	bloq = []
}

// ¿Hay un jugador de pie encima de algún bloque?
function serp_pisada()
{
	for (var _j = 0; _j <= largo; _j++)
	{
		var _bx = pz[_j][0], _by = pz[_j][1], _si = false
		with (obj_mario)
			if (vspeed >= 0 && bbox_right >= _bx && bbox_left <= _bx + 15 && bbox_bottom >= _by - 3 && bbox_bottom <= _by + 1) _si = true
		if (_si) return true
	}
	return false
}

// (self = quien está al lado) La cabeza en (_hx, _hy) lo aparta hacia donde avanza; a los de encima los sube
function serp_empuja(_hx, _hy, _dx, _dy)
{
	if (bbox_right < _hx || bbox_left > _hx + 15 || bbox_bottom < _hy - 2 || bbox_top > _hy + 15) exit
	if (_dy < 0)
	{
		if (bbox_bottom > _hy + 7 || vspeed < 0) exit
		var _m = _hy - 1 - bbox_bottom
		if (_m < 0 && collision_rectangle(bbox_left + 1, bbox_top + _m, bbox_right - 1, bbox_top, obj_solid, 1, 1)) exit
		y += _m
		vspeed = 0
	}
	else if (_dy > 0)
	{
		if (bbox_top > _hy + 8) y += (_hy + 16 - bbox_top)
	}
	else if (bbox_bottom > _hy + 2)
	{
		var _m = (_dx > 0) ? (_hx + 16 - bbox_left) : (_hx - 1 - bbox_right)
		if (abs(_m) > 8) exit
		if (!collision_rectangle((_dx > 0) ? bbox_right : (bbox_left + _m), bbox_top + 2, (_dx > 0) ? (bbox_right + _m) : bbox_left, bbox_bottom - 4, obj_solid, 1, 1))
			x += _m
	}
}

function serp_paso()
{
	switch (estado)
	{
		case 0:
			if (instance_exists(obj_mario) && !instance_exists(obj_deadmario) && serp_pisada())
			{
				estado = 1
				snd3dw_play(snd_rieles, 0, false)
			}
			break
		case 1:
			px += rapida ? 1 : 0.5   // lo mismo que en SMM2
			var _fin = (array_length(celdas) - largo) * 16
			// La cola baja con quien lleve encima
			var _cy = floor(pz[0][1]), _cx = floor(pz[0][0])
			if (px >= _fin)
			{
				px = _fin
				estado = 2
				t = 0
			}
			serp_poner()
			var _baja = floor(pz[0][1]) - _cy
			if (_baja > 0)
				with (obj_mario)
					if (vspeed >= 0 && bbox_right >= _cx && bbox_left <= _cx + 15 && abs(bbox_bottom + 1 - _cy) <= 2) y += _baja
			var _hx = floor(pz[largo][0]), _hy = floor(pz[largo][1]), _dx = dir_x, _dy = dir_y
			if (_dx != 0 || _dy != 0)
			{
				with (obj_mario) serp_empuja(_hx, _hy, _dx, _dy)
				with (obj_physicsparent) serp_empuja(_hx, _hy, _dx, _dy)
			}
			break
		case 2:   // al final del camino tiembla y se van cayendo los bloques, desde la cola
			t++
			if (t < 60) break
			var _quedan = 0
			for (var _j = 0; _j <= largo; _j++)
			{
				var _y = pz[_j][1] + cae[_j]
				if (_y > room_height + 32) continue
				_quedan++
				if (t < 60 + 10 * min(_j, largo - 1)) continue
				cae[_j] += 3
				_y += 3
				var _q = bloq[_j]
				if (!instance_exists(_q)) continue
				_q.y = _y
				if (_y > room_height || collision_rectangle(_q.x + 1, _y + 8, _q.x + 14, _y + 15, obj_mario, false, true) != noone)
					with (_q) instance_destroy()
			}
			if (_quedan == 0)
			{
				estado = 3
				t = 0
				serp_soltar()
			}
			break
		case 3:   // vuelve a salir cuando su sitio no se ve
			t++
			if (t > 90 && (x + 16 * largo < logica_x() - 16 || x > logica_x() + vista_w() + 16 || y + 16 < vista_y() - 16 || y > vista_y() + vista_h() + 16))
				serp_empezar()
			break
	}
}

function serp_dibujar()
{
	if (estado == 3) exit
	var _s = serp_sprite(), _b = rapida ? 2 : 0, _dx = 0
	if (estado == 2 && t >= 15)
	{
		if (t < 60)
		{
			if (t mod 4 == 0) _dx = 1
			if (t mod 4 == 2) _dx = -1
		}
	}
	// La cola y la cabeza, que son las que se mueven, por delante de los demás
	for (var _j = 1; _j < largo; _j++)
		draw_sprite(_s, _b, pz[_j][0] + _dx, pz[_j][1] + cae[_j])
	draw_sprite(_s, _b, pz[0][0] + _dx, pz[0][1] + cae[0])
	draw_sprite(_s, _b, pz[largo][0] + _dx, pz[largo][1] + cae[largo])
}

// (self = obj_serpiente_res) El cuerpo, el camino y la punta de la flecha
function serp_ed_dibujar()
{
	var _n = elem mod 100, _s = serp_sprite(), _b = (elem >= 100) ? 2 : 0
	var _l = serp_celdas(x_draw, y_draw, _n, ruta), _m = array_length(_l), _f = _l[_m - 1]
	for (var _i = 0; _i < _n; _i++)
		draw_sprite_ext(_s, _b, _l[_i][0], _l[_i][1], 1, 1, 0, c_white, m_alpha)
	// Una casilla con flecha por paso; una de cada diez es blanca, y la última lleva un punto
	for (var _i = _n; _i < _m - 1; _i++)
		draw_sprite_ext(spr_serp_camino, string_pos(string_char_at(ruta, _i - _n + 2), "RULD") - 1 + (((_i - _n + 1) mod 10 == 0) ? 4 : 0), _l[_i][0], _l[_i][1], 1, 1, 0, c_white, m_alpha)
	if (_m > _n && poder_girar != 2)
		draw_sprite_ext(spr_serp_camino, 8, _f[0], _f[1], 1, 1, 0, c_white, m_alpha)
	if (drag != 0) exit
	if (poder_girar == 2)
	{
		var _an = _l[_m - 2]
		for (var _d = 0; _d < 4; _d++)
		{
			var _c = string_char_at("RULD", _d + 1)
			var _ax = _f[0] + 16 * serp_dx(_c), _ay = _f[1] + 16 * serp_dy(_c)
			if (_ax != _an[0] || _ay != _an[1]) draw_sprite(spr_serp_camino, 9 + _d, _ax, _ay)
		}
		draw_sprite(spr_serp_camino, 13, _f[0], _f[1])
	}
	else if (tirador_puede() && mouse_x >= _f[0] && mouse_x < _f[0] + 16 && mouse_y >= _f[1] && mouse_y < _f[1] + 16)
	{
		draw_set_alpha(0.35)
		draw_rectangle_colour(_f[0], _f[1], _f[0] + 15, _f[1] + 15, make_colour_rgb(120, 200, 255), make_colour_rgb(120, 200, 255), make_colour_rgb(120, 200, 255), make_colour_rgb(120, 200, 255), false)
		draw_set_alpha(1)
	}
	if (mouse_up == 1 || poder_girar == 1)
		draw_sprite(spr_move_semisolid, (poder_girar == 1) ? floor(anim) : 0, x, y)
}

// La serpiente cuyo tirador del camino está bajo el ratón (o la que ya se está dibujando), o noone
function serp_tirador()
{
	if (!instance_exists(obj_serpiente_res)) return noone
	var _r = noone
	with (obj_serpiente_res)
	{
		if (poder_girar != 0) _r = id
		else if (_r == noone && drag == 0)
		{
			var _l = serp_celdas(x, y, elem mod 100, ruta), _c = _l[array_length(_l) - 1]
			if (mouse_x >= _c[0] && mouse_x < _c[0] + 16 && mouse_y >= _c[1] && mouse_y < _c[1] + 16) _r = id
		}
	}
	return _r
}

// Al pulsar (obj_cursor): true si el clic es para un tirador de serpiente y no para poner un objeto
function serp_clic(_pulsa)
{
	var _s = serp_tirador()
	if (_s == noone) return false
	if (_s.poder_girar != 0) return true
	if (!tirador_puede()) return false
	if (_pulsa)
	{
		_s.poder_girar = 2
		obj_cursor.move_tuberia = 1
	}
	return true
}

function serp_ed_paso()
{
	image_xscale = elem mod 100
	image_yscale = 1
	if (poder_girar == 0) { anim = 0; exit }
	anim += 0.06
	if (!mouse_check_button(mb_left) || obj_levelmanager.editor == 0)
	{
		poder_girar = 0
		obj_cursor.move_tuberia = 0
		snd3dw_play(snd_colocar_objectos, 0, false)
		exit
	}
	var _mx = floor(mouse_x / 16), _my = floor(mouse_y / 16), _cambia = false
	if (poder_girar == 1)   // largo, desde la cola
	{
		var _d = sign(x / 16 - _mx), _n = elem mod 100
		if ((_d > 0 && _n < 12 && x >= 16) || (_d < 0 && _n > 3))
		{
			x -= 16 * _d
			x_draw = x
			elem += _d
			_cambia = true
		}
	}
	else
	{
		for (var _i = 0; _i < 12; _i++)
		{
			var _l = serp_celdas(x, y, elem mod 100, ruta), _m = array_length(_l), _c = _l[_m - 1]
			var _dx = _mx - _c[0] / 16, _dy = _my - _c[1] / 16
			if (_dx == 0 && _dy == 0) break
			var _p = ""
			if (abs(_dx) >= abs(_dy)) _p = (_dx > 0) ? "R" : "L"
			else _p = (_dy > 0) ? "D" : "U"
			var _nx = _c[0] + 16 * serp_dx(_p), _ny = _c[1] + 16 * serp_dy(_p), _an = _l[_m - 2]
			if (_nx == _an[0] && _ny == _an[1])
			{
				if (string_length(ruta) <= 1) break   // no se puede meter en su propio cuerpo
				ruta = string_copy(ruta, 1, string_length(ruta) - 1)
			}
			else
			{
				if (string_length(ruta) >= SERP_RUTA_MAX || _nx < 0 || _ny < 0 || _nx >= room_width || _ny >= room_height) break
				ruta += _p
			}
			_cambia = true
		}
	}
	if (_cambia)
	{
		snd3dw_stop(snd_rieles)
		snd3dw_play(snd_rieles, 0, false)
	}
}

// Dejarla apretada: normal o rápida
function serp_ventana()
{
	with (instance_create((x + 8), (y + 9), obj_ventana))
	{
		id_object = other.id
		sprite_index = spr_windows_2
		number = 20
	}
}

function serp_ventana_botones()
{
	if (!instance_exists(id_object)) exit
	for (var _k = 0; _k < 2; _k++)
	{
		var _b = instance_create(x - 67 + _k * 25, y - 39, obj_window_button)
		_b.id_object = id_object
		_b.index_object = 171 + _k
		_b.image_index = ((id_object.elem >= 100) == (_k == 1)) ? 1 : 0
		_b.transform = _k
	}
}

function serp_cambiar(_k)
{
	art_humo(0)
	global.serp_rapida = _k
	elem = (elem mod 100) + 100 * _k
	with (obj_card_item)
	{
		if (obj == obj_serpiente_res)
			obj_draw = 171 + _k
	}
}

// ---------- Al jugar y al volver ----------

function balancin_jugar()
{
	global.bal_quien = noone
	with (obj_balancin_res)
	{
		visible = false
		with (instance_create_depth(x + elem * 8, y + 8, 5, obj_balancin))
		{
			ancho = other.elem * 16
			image_xscale = other.elem
		}
	}
	with (obj_serpiente_res)
	{
		visible = false
		with (instance_create_depth(x, y, 4, obj_serpiente))
		{
			largo = other.elem mod 100
			rapida = (other.elem >= 100)
			celdas = serp_celdas(x, y, largo, other.ruta)
			serp_empezar()
		}
	}
}

function balancin_borrar()
{
	with (obj_balancin) instance_destroy()
	with (obj_serpiente)
	{
		serp_soltar()
		instance_destroy()
	}
	with (obj_serpiente_bloque) instance_destroy()
}
