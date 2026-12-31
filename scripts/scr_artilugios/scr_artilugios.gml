// Cinta transportadora, panel turbo, bloques de pinchos de colores y botones N / infinitos.
// Lo que distingue a cada uno en el editor va en el campo elem de obj_parent_resource (se guarda en el nivel):
//   obj_spikeblock_res: color (0 rojo, 1 azul, 2 verde, 3 rosa, 4 amarillo)
//   obj_pswitch_res:    unidades = botón (0 P, 1 N roja, 2 N verde, 3 bloque P) y +10 si es infinito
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
	if (_c == noone)
	{
		// Las inclinadas
		var _yo = id, _en = noone
		with (obj_cinta_parent)
		{
			if (inc == 0 || _en != noone) continue
			var _ci = id, _si = false
			with (_yo) _si = cinta_inc_sobre(_ci)
			if (_si) _en = id
		}
		_c = _en
	}
	if (_c == noone || _c.image_speed == 0 || (_c.inc == 0 && bbox_bottom > (_c.y + 4))) exit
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
		var _ya = y - 3, _yb = y - 1, _este = id, _in = inc
		if (inc != 0)
		{
			_ya = min(y, y - 16 * inc * (size_x - 2)) - 3
			_yb = max(y, y - 16 * inc * (size_x - 2)) + 1
		}
		var _n = collision_rectangle_list(x, _ya, (x + (size_x * 16) - 1), _yb, _tipos[_t], 0, 1, _l, false)
		for (var _i = 0; _i < _n; _i++)
		{
			var _q = _l[| _i]
			var _d = -sign(image_speed), _v = abs(image_speed), _yy = y
			with (_q)
			{
				if (vspeed == 0 && gravity == 0 && ((_in == 0 && bbox_bottom <= (_yy + 1)) || (_in != 0 && cinta_inc_sobre(_este))) && object_index != obj_grinder && (!variable_instance_exists(id, "held") || held == 0) && cinta_libre(_d, _v))
					x += (_d * _v)
			}
		}
		ds_list_destroy(_l)
	}
}

// ---------- Cinta inclinada ----------
// Sube o baja una casilla por cada pieza de en medio. Se guarda en el alto de la cinta (size_y), que antes no se
// usaba: 3 = recta, 4 = sube a la derecha "/", 5 = baja a la derecha "\". La posición es la de la punta izquierda.
function cinta_inc(_sy)
{
	if (_sy == 4) return 1
	if (_sy == 5) return -1
	return 0
}
// Dibujo de la inclinada (_v: 0 normal, 1 roja, 2 azul). Fotogramas de cada sentido ("\" y luego "/"):
// 3 piezas x 8 de animación, y 4 flechas del editor x 3 piezas
function cinta_inc_spr(_v)
{
	var _osc = (global.bg_level == "castle"), _noc = (global.bg_level == "underground" || global.bg_level == "ghost" || global.modo_noche == 1)
	switch (global.apariencia)
	{
		case 1:
			if (_v == 1) return spr_SMB3_cinta_inc_on
			if (_v == 2) return spr_SMB3_cinta_inc_off
			if (_osc) return spr_SMB3_cinta_inc_dark
			if (_noc) return spr_SMB3_cinta_inc_night
			return spr_SMB3_cinta_inc
		case 2:
			if (_v == 1) return spr_cinta_inc_on
			if (_v == 2) return spr_cinta_inc_off
			return spr_cinta_inc
		case 3:
			if (_v == 1) return spr_NSMBU_cinta_inc_on
			if (_v == 2) return spr_NSMBU_cinta_inc_off
			return spr_NSMBU_cinta_inc
	}
	if (_v == 1) return spr_SMB_cinta_inc_on
	if (_v == 2) return spr_SMB_cinta_inc_off
	if (_osc) return spr_SMB_cinta_inc_dark
	if (_noc) return spr_SMB_cinta_inc_night
	return spr_SMB_cinta_inc
}
// _f: fotograma de la animación, o -1 - flecha (0 izquierda, 1 izquierda rápida, 2 derecha, 3 derecha rápida)
function cinta_inc_pinta(_s, _inc, _n, _x, _y, _f, _col, _al)
{
	var _b = (_inc == 1) ? 36 : 0
	for (var _i = 0; _i < _n; _i++)
	{
		var _p = 1, _t = _i - 1
		if (_i == 0) { _p = 0; _t = 0 }
		else if (_i == _n - 1) { _p = 2; _t = _n - 3 }
		var _yy = _y + 16 * _t
		if (_inc == 1) _yy = _y - 16 - 16 * _t
		var _k = _b + _p * 8 + (floor(_f + 80) mod 8)
		if (_f < 0) _k = _b + 24 + (-1 - _f) * 3 + _p
		draw_sprite_ext(_s, _k, _x + _i * 16, _yy, 1, 1, 0, _col, _al)
	}
}
// (self = obj_cinta / obj_cinta_switch) Jugando: la punta izquierda es ella misma; las rampas, su parte de abajo y la otra punta van aparte
function cinta_inc_montar(_sy)
{
	inc = cinta_inc(_sy)
	inc_pz = []
	if (inc == 0) exit
	image_xscale = 1
	for (var _i = 1; _i < size_x - 1; _i++)
	{
		var _dy = (inc == 1) ? (-16 * _i) : (16 * (_i - 1))
		var _r = instance_create_depth(x + 16 * _i, y + _dy, 5, (inc == 1) ? obj_sloperight : obj_slopeleft)
		array_push(inc_pz, [_r, 16 * _i, _dy])
		_r = instance_create_depth(x + 16 * _i, y + _dy + 16, 5, obj_modelsolid)
		_r.sprite_index = spr_square
		_r.mask_index = spr_square
		_r.image_yscale = 0.5
		_r.visible = false
		array_push(inc_pz, [_r, 16 * _i, _dy + 16])
	}
	var _fy = -16 * inc * (size_x - 2)
	var _q = instance_create_depth(x + 16 * (size_x - 1), y + _fy, 5, obj_modelsolid)
	_q.sprite_index = spr_square
	_q.mask_index = spr_square
	_q.visible = false
	array_push(inc_pz, [_q, 16 * (size_x - 1), _fy])
}
// Si la cinta va por un raíl, sus piezas van con ella
function cinta_inc_seguir()
{
	if (inc == 0) exit
	for (var _i = 0; _i < array_length(inc_pz); _i++)
	{
		var _z = inc_pz[_i], _q = _z[0]
		if (!instance_exists(_q)) continue
		_q.x = x + _z[1]
		_q.y = y + _z[2]
	}
}
// (self = quien va encima) ¿Está apoyado en la cinta inclinada _c?
function cinta_inc_sobre(_c)
{
	var _n = _c.size_x, _x2 = _c.x + 16 * _n - 1
	if (bbox_right < _c.x || bbox_left > _x2) return false
	var _d = clamp(clamp((bbox_left + bbox_right) / 2, _c.x, _x2) - _c.x - 16, 0, 16 * (_n - 2))
	var _h = bbox_bottom + 1 - (_c.y - _c.inc * _d)   // (antes de pegarse a la rampa, los pies van hasta 3 px por encima)
	return (_h >= -6 && _h <= 6)
}
// (self = cinta del editor) Su silueta para chocar y para tocarla
function cinta_masc()
{
	var _i = cinta_inc(size_y)
	if (_i == 0)
	{
		mask_index = spr_square
		image_xscale = size_x
		exit
	}
	image_xscale = 1
	mask_index = asset_get_index("spr_cinta_masc" + ((_i == 1) ? "1_" : "0_") + string(clamp(size_x, 3, 10)))
}
// Alto de la punta derecha
function cinta_fin_y()
{
	return y - 16 * cinta_inc(size_y) * (size_x - 2)
}
// Centro de la flecha de dirección
function cinta_flecha_y()
{
	if (riel_flecha_propia_x() == x + 8) return y + 8
	return (y + cinta_fin_y()) / 2 + 8
}
function cinta_ed_rejilla(_k, _x, _y)
{
	var _i = cinta_inc(size_y)
	if (_i == 0)
	{
		rejilla_pinta(grid_selected, _k, _x, _y, size_x, 1, 0, c_white, 1)
		exit
	}
	for (var _c = 0; _c < size_x; _c++)
	{
		var _t = clamp(_c - 1, 0, size_x - 2), _h = 2
		if (_c == 0) _h = 1
		if (_c == size_x - 1) { _t = size_x - 2; _h = 1 }
		var _yy = _y + 16 * _t
		if (_i == 1) _yy = _y - 16 * (_t + _h - 1)
		rejilla_pinta(grid_selected, _k, _x + 16 * _c, _yy, 1, _h, 0, c_white, 1)
	}
}
// (self = cinta del editor, al pulsarla) Los tiradores de las dos puntas. Devuelve si ha cogido uno
function cinta_ed_coger()
{
	var _p = 0, _fy = cinta_fin_y()
	if (mouse_x > x + 16 * size_x - 16 && mouse_x < x + 16 * size_x && mouse_y > _fy && mouse_y < _fy + 16) _p = 1
	else if (mouse_x > x && mouse_x < x + 16 && mouse_y > y && mouse_y < y + 16 && riel_flecha_propia_x() != x + 8) _p = 2
	if (_p == 0) return false
	if (poder_girar == 0)
	{
		snd3dw_play(snd_change_arrow, 0, false)
		draw_p = _p
		obj_cursor.move_tuberia = 1
		poder_girar = 1
	}
	return true
}
// ¿Se ha pulsado en la flecha? (se cambia al soltar, si no se ha movido la cinta)
function cinta_ed_flecha()
{
	var _x = riel_flecha_propia_x(), _y = cinta_flecha_y()
	flecha_toque = (mouse_x > _x - 8 && mouse_x < _x + 8 && mouse_y > _y - 8 && mouse_y < _y + 8)
	flecha_x = x
	flecha_y = y
}
function cinta_ed_flecha_paso()
{
	if (!flecha_toque || mouse_check_button(mb_left)) exit
	flecha_toque = false
	if (x != flecha_x || y != flecha_y || instance_exists(obj_ventana)) exit
	snd3dw_play(snd_change_arrow, 0, false)
	if (direct_t == 3) direct_t = 1
	else direct_t = 3
}
// Tirando de una punta: a lo largo la alarga o la acorta y arriba o abajo la inclina
function cinta_ed_tirar(_max)
{
	if (draw_p == 0) exit
	if (mouse_check_button(mb_left))
	{
		if (obj_editormanager.expand_open != 0) exit
		var _cx = floor(mouse_x / 16) * 16, _cy = floor(mouse_y / 16) * 16
		var _n = size_x, _nx = x, _ny = y, _xr = x + 16 * size_x, _yr = cinta_fin_y(), _d
		if (draw_p == 1)
		{
			_n += sign(clamp((_cx - x) / 16 + 1, 3, _max) - _n)
			_d = (_cy - y) / 16
		}
		else
		{
			_n += sign(clamp((_xr - _cx) / 16, 3, _max) - _n)
			_d = (_yr - _cy) / 16
		}
		var _k = 0
		if (abs(_d) * 2 > _n - 2) _k = -sign(_d)
		if (draw_p == 2)
		{
			_nx = _xr - 16 * _n
			_ny = _yr + 16 * _k * (_n - 2)
		}
		var _f = _ny - 16 * _k * (_n - 2)
		if (_n == size_x && _k == cinta_inc(size_y)) exit
		if (_nx < 0 || _nx + 16 * _n > room_width || _ny < 0 || _f < 0 || _ny >= room_height || _f >= room_height) exit
		snd3dw_stop(snd_rieles)
		snd3dw_play(snd_rieles, 0, false)
		size_x = _n
		size_y = 3
		if (_k == 1) size_y = 4
		if (_k == -1) size_y = 5
		x = _nx
		y = _ny
		x_draw = x
		y_draw = y
		x_start = x
		y_start = y
		cinta_masc()
	}
	else if (obj_levelmanager.editor == 1)
	{
		poder_girar = 0
		draw_p = 0
		obj_cursor.move_tuberia = 0
		pos_cal = 1
		alarm[5] = 15
		snd3dw_play(snd_colocar_objectos, 0, false)
	}
}

// ---------- Balanceo de lo que se lleva en la mano (editor) ----------
// Todo el rato de un lado a otro y siempre igual, se mueva mucho, poco o nada (medido en la 5.0.0: 13 grados, 0,42 s)
global.bal_a = 0
global.bal_t = -1   // cuándo se ha pulsado
global.bal_e = 1
global.bal_on = false
function bal_paso()
{
	if (!mouse_check_button(mb_left))
	{
		global.bal_t = -1
		global.bal_a = 0
		global.bal_e = 1
		exit
	}
	if (global.bal_t < 0) global.bal_t = current_time
	var _t = current_time - global.bal_t
	global.bal_a = 13 * sin(_t * 2 * pi / 420)
	global.bal_e = global.hd ? 1 + 0.2 * min(1, _t / 100) : 1   // en HD crece un poco al cogerlo, como en la 5.0.0
}
// (self = el objeto) Antes y después de dibujarlo
function bal_ini()
{
	if (global.bal_on || outside_view()) exit
	var _g = max(1, bbox_right - bbox_left, bbox_bottom - bbox_top), _a = 0, _e = 1
	if (drag == 1 && global.bal_t >= 0)
	{
		_a = global.bal_a * min(1, 36 / _g)
		_e = 1 + (global.bal_e - 1) * min(1, 36 / _g)
	}
	_e *= puesto_escala()
	if (_a == 0 && _e == 1) exit
	var _x = (bbox_left + bbox_right) / 2, _y = (bbox_top + bbox_bottom) / 2
	// Cogido, el dibujo va con el ratón (x_draw) y no con la casilla: gira sobre su propio centro
	if (variable_instance_exists(id, "x_draw") && variable_instance_exists(id, "y_draw")) { _x += x_draw - x; _y += y_draw - y }
	global.bal_on = true
	matrix_set(matrix_world, matrix_multiply(matrix_build(-_x, -_y, 0, 0, 0, 0, 1, 1, 1), matrix_build(_x, _y, 0, 0, 0, _a, _e, _e, 1)))
}
function bal_fin()
{
	if (!global.bal_on) exit
	global.bal_on = false
	matrix_set(matrix_world, matrix_build_identity())
}
// Al poner un objeto (solo en HD), como en la 5.0.0, medido en sus vídeos: al tocar nace pequeño y cada fotograma crece
// un 40 % de lo que le falta; al soltar encoge a 0,87, se pasa a 1,08 y se queda en su sitio.
// (self = el objeto) _que: 1 nace, 2 se suelta. Devuelve si lo hace (sin HD, la animación de siempre)
function puesto_anima(_que)
{
	if (!global.hd) return false
	puesto_q = _que
	puesto_t = current_time
	puesto_s = (object_index == obj_ground)   // el suelo nace y ya está, sin rebote (como en la 5.0.0)
	if (_que == 1) global.puesto_ult = id
	return true
}
// Al borrar (solo en HD), como en la 5.0.0: se aplasta contra el suelo, un 40 % de lo que le queda en cada fotograma.
// (self = el objeto, justo antes de destruirse)
global.borrados = []
function borra_anima()
{
	if (!global.hd || !visible || sprite_index < 0 || outside_view()) exit
	if (array_length(global.borrados) > 80) exit
	var _x = x, _y = y, _r = 0
	if (variable_instance_exists(id, "x_draw") && variable_instance_exists(id, "y_draw")) { _x = x_draw; _y = y_draw }
	if (variable_instance_exists(id, "rotacion")) _r = rotacion
	// Lo que se dibuja con varias piezas (tubos, setas, puentes...) se aplasta entero: se saca una foto de cómo está
	if (borra_compuesto())
	{
		var _w = ceil(vista_w()) + 2, _h = ceil(vista_h()) + 2, _vx = floor(vista_x()), _vy = floor(vista_y()), _s = surface_create(_w * 2, _h * 2), _p = bbox_bottom + 1
		if (object_index == obj_tubot_res) for (var _i = 0; _i < array_length(pz); _i++) _p = max(_p, pz[_i][4] + pz[_i][6])
		surface_set_target(_s)
		draw_clear_alpha(c_black, 0)
		matrix_set(matrix_world, matrix_build(-_vx * 2, -_vy * 2, 0, 0, 0, 0, 2, 2, 1))
		global.bal_on = true   // (que no se balancee)
		drag = 0; mouse_up = 0; draw_p = 0; sobre = 0; poder_girar = 0
		event_perform(ev_draw, 0)
		global.bal_on = false
		matrix_set(matrix_world, matrix_build_identity())
		surface_reset_target()
		array_push(global.borrados, { s: -1, sf: _s, px: _vx, py: _vy, pie: _p + _y - y, t: current_time })
		exit
	}
	array_push(global.borrados, { s: sprite_index, i: image_index, px: _x, py: _y, r: _r, ex: image_xscale, ey: image_yscale, pie: bbox_bottom + 1 + _y - y, t: current_time })
}
function borra_compuesto()
{
	switch (object_index)
	{
		case obj_tubot_res: case obj_mushroom_platform_res: case obj_puente_res: case obj_vine_res: case obj_tuberia_res:
		case obj_platform_res: case obj_platform_blue_res: case obj_cinta_res: case obj_cinta_on_res: case obj_serpiente_res:
		case obj_balancin_res: case obj_pokey_res: case obj_firebar_res: case obj_bullebill_base_res: case obj_bullebill_base_red_res:
		case obj_semisolid_platform1:
			return true
	}
	return false
}
function borrados_dibuja()
{
	var _l = global.borrados, _q = 0
	if (array_length(_l) == 0) exit
	for (var _k = 0; _k < array_length(_l); _k++)
	{
		var _b = _l[_k], _n = (current_time - _b.t) * 0.06
		if (_n > 10)
		{
			_q++
			if (_b.s == -1) { if (surface_exists(_b.sf)) surface_free(_b.sf) }
			continue
		}
		var _e = power(0.6, _n + 1)
		matrix_set(matrix_world, matrix_build(0, _b.pie * (1 - _e), 0, 0, 0, 0, 1, _e, 1))
		if (_b.s == -1) { if (surface_exists(_b.sf)) draw_surface_ext(_b.sf, _b.px, _b.py, 0.5, 0.5, 0, c_white, 1) }
		else draw_sprite_ext(_b.s, _b.i, _b.px, _b.py, _b.ex, _b.ey, _b.r, c_white, 1)
	}
	matrix_set(matrix_world, matrix_build_identity())
	if (_q == array_length(_l)) global.borrados = []
}
function puesto_escala()
{
	if (!variable_instance_exists(id, "puesto_q")) return 1
	if (puesto_q == 0) return 1
	var _n = (current_time - puesto_t) * 0.06
	if (puesto_q == 1)
	{
		if (_n < 10 && !mouse_check_button(mb_left)) puesto_s = true   // clic rápido: ya no rebota después de nacer
		if (_n < 10) return 1 - power(0.6, _n + 1)
		if (mouse_check_button(mb_left) && global.puesto_ult == id && drag == 0) return 1
		// Al soltar, el rebote (solo el último que se ha puesto, no toda una fila)
		if (global.puesto_ult == id && drag == 0 && !puesto_s) { puesto_q = 2; puesto_t = current_time }
		else puesto_q = 0
		return 1
	}
	var _l = [1, 0.94, 0.89, 0.87, 0.89, 1, 1.08, 1.05, 1.03, 1.02, 1.01, 1], _i = floor(_n)
	if (_i >= 11) { puesto_q = 0; return 1 }
	return lerp(_l[_i], _l[_i + 1], _n - _i)
}
// La casilla de debajo no se balancea
function rejilla_pinta(_s, _k, _x, _y, _ex, _ey, _r, _c, _al)
{
	if (!global.bal_on)
	{
		draw_sprite_ext(_s, _k, _x, _y, _ex, _ey, _r, _c, _al)
		exit
	}
	var _m = matrix_get(matrix_world)
	matrix_set(matrix_world, matrix_build_identity())
	draw_sprite_ext(_s, _k, _x, _y, _ex, _ey, _r, _c, _al)
	matrix_set(matrix_world, _m)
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

// Bloque P (elem 3): se golpea por debajo como un bloque ? y hace lo del botón P. Al jugar es un obj_onoffblock
// con verde = 2 (de un uso) o 3 (infinito): así vale con conchas, bolas, el casco...
function bloque_p_sprite()
{
	switch (global.apariencia)
	{
		case 0: return spr_SMB_pboton
		case 1: return spr_SMB3_pboton
		case 3: return spr_NSMBU_pboton
	}
	return spr_pboton
}
function bloque_p_golpe()   // (self = el bloque)
{
	snd3dw_play(scr_snd_pwarning(), 0, false)
	with (obj_levelmanager)
	{
		pwarning = 0
		alarm[10] = 600
		event_user(1)
	}
}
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

// Fotograma: 0-3 N roja/verde/azul/rosa, 4-7 infinito, 8-15 los mismos más claros (ya no se usan)
function boton_fotograma(_e, _jugando)
{
	var _b = _e mod 10, _inf = (_e >= 10), _c = 2
	if (_b == 1) _c = (_jugando && global.onoffblock != 0) ? 2 : 0
	else if (_b == 2) _c = (_jugando && global.onoffblock2 != 0) ? 3 : 1
	return _c + (_inf ? 4 : 0)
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
		case 3: return 267
		case 13: return 268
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
	with (obj_onoffblock) if (verde < 2)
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
		var _ya = (pisado > 0 || hundido > 0)
		pisado = 6
		if (_ya) return true
		hundido = 10   // se aplasta como el normal y vuelve a subir
		hundido_f = 16 + (boton_fotograma(elem, true) mod 4)
	}
	if (global.apariencia == 3)
	{
		with (instance_create(x, y, obj_smoke))
			sprite_index = spr_NSMBU_ppress_anim
	}
	if (_b == 0)
	{
		if (_inf) cond_suma(45)   // (scr_condiciones)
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
		sprite_index = (other.elem mod 10 == 3) ? spr_windows_4 : spr_riel_ventana   // (el bloque P no lleva alas)
		s_contorno_1 = other.wings
		number = 17
	}
}

// Alas, infinito y los otros tres botones (los que no es ahora mismo), en el orden de la 5.0.0
function boton_ventana_botones()
{
	if (!instance_exists(id_object)) exit
	var _e = id_object.elem, _b = _e mod 10
	var _px = x - ((_b == 3) ? 117 : 142), _ord = [0, 3, 1, 2]
	if (_b != 3)
	{
		var _w = instance_create(_px, (y - 39), obj_button_wings)
		_w.id_object = id_object
		_w.s_index = 1
		_w.s_contorno = s_contorno_1
		_px += 25
	}
	var _i = instance_create(_px, (y - 39), obj_window_button)
	_i.id_object = id_object
	_i.icono = spr_icono_infinito
	_i.image_index = (_e >= 10) ? 1 : 0
	_i.transform = 9
	_px += 25
	for (var _q = 0; _q < 4; _q++)
	{
		var _k = _ord[_q]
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
	if (elem mod 10 == 3) wings = 0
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
	balancin_jugar()
	enemigos2_jugar()
	ideas_jugar()
	tubot_jugar()
	koopalings_jugar()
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
	balancin_borrar()
	enemigos2_borrar()
	ideas_borrar()
	tubot_borrar()
	koopalings_borrar()
	with (obj_dashpanel) instance_destroy()
	with (obj_spikeblock) instance_destroy()
	with (obj_elemental) instance_destroy()
	with (obj_niebla) instance_destroy()
}

// (self = el objeto del editor) Cogido con la mano, el goomba camina con su sprite de jugar. true si lo ha dibujado
function anda_cogido()
{
	if (!global.hd || drag != 1) return false
	var _s = -1, _a = global.apariencia, _g = 1
	switch (object_index)
	{
		case obj_goomba_res:
			if (_a == 0) _s = spr_SMB_goomba
			if (_a == 1) _s = spr_SMB3_goomba
			if (_a == 2) _s = spr_galoomba
			if (_a == 3) _s = spr_NSMBU_goomba
			break
		case obj_goombrat_res:
			if (_a == 0) _s = spr_SMB_goomba2
			if (_a == 1) _s = spr_SMB3_goomba2
			if (_a == 2) _s = spr_galoomba2
			if (_a == 3) _s = spr_NSMBU_goombrat
			break
		case obj_goomba_b_res:
			_g = 2
			if (_a == 0) _s = spr_SMB_goomba_b
			if (_a == 1) _s = spr_SMB3_goomba_b
			if (_a == 2) _s = spr_galoomba_b
			if (_a == 3) _s = spr_NSMBU_goomba_b
			break
		case obj_goombrat_b_res:
			_g = 2
			if (_a == 0) _s = spr_SMB_goomba2_b
			if (_a == 1) _s = spr_SMB3_goomba2_b
			if (_a == 2) _s = spr_galoomba2_b
			if (_a == 3) _s = spr_NSMBU_goombrat_b
			break
	}
	if (_s < 0) return false
	// el mismo ritmo que jugando: 9 dibujos por segundo (30 en NSMBU)
	var _f = floor(current_time * (_a == 3 ? 0.03 : 0.009)) mod sprite_get_number(_s)
	// (los de jugar miran a la derecha y los del editor a la izquierda)
	draw_sprite_ext(_s, _f, x_draw + 8 * _g * s_scalex, y_draw, -s_scalex, s_scaley, rotacion, c_white, m_alpha)
	return true
}

// ---- Coger una carta de la barra de arriba y soltarla en el nivel (también se puede elegir y poner, como siempre) ----
global.carta_saca = noone
global.carta_saca_x = 0
global.carta_saca_y = 0
global.carta_va = false
function carta_saca_paso()   // (self = obj_cursor)
{
	var _c = global.carta_saca
	if (_c == noone) exit
	if (!instance_exists(_c) || !instance_exists(obj_creation_preview) || !instance_exists(obj_editormanager) || instance_exists(obj_rueda_sonidos) || instance_exists(obj_panel_circle) || obj_levelmanager.editor != 1)
	{
		global.carta_saca = noone
		global.carta_va = false
		exit
	}
	var _mx = mouse_x - camera_get_view_x(view_get_camera(0)), _my = mouse_y - camera_get_view_y(view_get_camera(0))
	if (!global.carta_va && _my > 31 - global.vdy && point_distance(_mx, _my, global.carta_saca_x, global.carta_saca_y) > 6)
	{
		global.carta_va = true
		if (_c.active == 0 && _c.disabled == 0)   // al apretar una que ya estaba elegida se había soltado
		{
			with (obj_card_item) active = 0
			_c.active = 1
			_c.cont = 1
			global.select_resource = _c.obj
			snd3dw_stop(snd_item_deselect)
		}
		snd3dw_play(snd_drag, 0, false)
	}
	if (mouse_check_button(mb_left)) exit
	var _va = global.carta_va, _o = global.select_resource
	global.carta_saca = noone
	global.carta_va = false
	if (!_va || _o == obj_resource_empty || _o == obj_rails_res || obj_editormanager.zoom != 0) exit
	if (dont_move == 1 || mouse_x < 0 || mouse_y < 0 || mouse_x >= room_width || mouse_y >= room_height) exit
	with (obj_creation_preview) event_perform(ev_step, ev_step_begin)
	global.resource_create = 0
	if (obj_levelmanager.editor_sonidos == 1) event_perform(ev_mouse, ev_global_left_press)
	else
	{
		var _x = floor(mouse_x / 16) * 16, _y = floor(mouse_y / 16) * 16, _suelo = (_o == obj_ground || _o == obj_slopes)
		if (collision_rectangle(_x, _y, _x + 15, _y + 15, obj_groundparent, 1, 1) || collision_rectangle(_x, _y, _x + 15, _y + 15, obj_arrow_lock, 0, 1) || collision_rectangle(_x, _y, _x + 15, _y + 15, obj_mario_editor, 1, 1) || (_suelo && collision_rectangle(_x, _y, _x + 15, _y + 15, obj_parent_resource, 1, 1)))
		{
			snd3dw_stop(snd_wrong)
			snd3dw_play(snd_wrong, 0, false)
			exit
		}
		// Encima de un bloque se mete dentro, igual que al arrastrar algo que ya está puesto
		global.resource_create = 1
		event_user(1)
	}
	global.resource_create = 0
}
function carta_saca_dibuja()   // lo que se lleva en la mano
{
	if (!global.carta_va || global.select_resource == obj_resource_empty) exit
	// el dibujo de su carta, que ya es el de la apariencia de ahora
	var _c = global.carta_saca
	if (!instance_exists(_c) || !sprite_exists(_c.sprite_card)) exit
	draw_sprite_ext(_c.sprite_card, _c.obj_draw, raton_x() - 11 + sprite_get_xoffset(_c.sprite_card), raton_y() - 17 + sprite_get_yoffset(_c.sprite_card), 1, 1, 0, c_white, 0.9)
}

// ---------- Cubeta: rellena de golpe el hueco en el que se pulsa ----------
// Desde la casilla pulsada se extiende por las vacías que se tocan, hasta lo que haya puesto o el borde de la pantalla.
// Solo con lo que se pinta arrastrando (una casilla cada uno)
global.cubeta = 0   // lo que se está rellenando: { o, l: casillas, i }
function cubeta_sirve(_o)
{
	var _l = [obj_ground, obj_block_res, obj_rock_res, obj_ice_res, obj_onoffplatform_res, obj_onoffplatform_blue_res, obj_onoffplatform_verde_res, obj_onoffplatform_rosa_res, obj_pblock_res, obj_pblock2_res, obj_qblock_res, obj_block_hidden_res, obj_pinchos_res, obj_coin_res]
	for (var _i = 0; _i < array_length(_l); _i++) if (_l[_i] == _o) return true
	return false
}
function cubeta_libre(_x, _y, _o, _rieles)
{
	if (collision_rectangle(_x + 1, _y + 1, _x + 14, _y + 14, obj_parent_resource, false, true) != noone) return false
	if (collision_rectangle(_x + 1, _y + 1, _x + 14, _y + 14, obj_groundparent, false, true) != noone) return false
	if (collision_rectangle(_x + 1, _y + 1, _x + 14, _y + 14, obj_mario_editor, false, true) != noone) return false
	if (collision_rectangle(_x + 1, _y + 1, _x + 14, _y + 14, obj_arrow_lock, false, true) != noone) return false
	return !(_o == obj_ground && riel_hay(_rieles, _x div 16, _y div 16))
}
// (obj_cursor, al pulsar y mientras se aprieta) true = se encarga la cubeta
function cubeta_clic(_pulsa)
{
	if (!instance_exists(obj_cubeta) || obj_cubeta.active == 0 || global.cursor != 0 || global.editor_activity != 1) return false
	if (obj_levelmanager.editor != 1 || obj_levelmanager.editor_sonidos != 0 || obj_editormanager.expand_open != 0 || obj_editormanager.zoom != 0) return false
	if (global.select_resource == obj_resource_empty && !_pulsa) return false   // (sin nada elegido se sigue pudiendo mover la vista)
	if (!_pulsa) return true
	if (global.carta_saca != noone || !scr_insideview() || menu_tapa(0) || obj_cursor.dont_move == 1) return true
	if (collision_point(mouse_x, mouse_y, obj_parent_layout, false, true) != noone) return true
	if (instance_exists(obj_ventana) || instance_exists(obj_ventana_mario) || instance_exists(obj_panelparent)) return true
	var _o = global.select_resource
	if (_o == obj_resource_empty) return false
	if (!cubeta_sirve(_o))
	{
		snd3dw_stop(snd_wrong)
		snd3dw_play(snd_wrong, 0, false)
		scr_toast(0, tr("La cubeta solo rellena con suelo, bloques, monedas y pinchos", "The bucket only fills with ground, blocks, coins and spikes", "O balde só preenche com chão, blocos, moedas e espinhos", "Il secchio riempie solo con terreno, blocchi, monete e spine", "油漆桶只能填充地面、砖块、金币和尖刺"))
		return true
	}
	if (is_struct(global.cubeta)) return true
	// Casillas que se ven
	var _x0 = max(0, floor(vista_x() / 16)), _y0 = max(0, floor(vista_y() / 16))
	var _x1 = min(floor((room_width - 1) / 16), floor((vista_x() + vista_w() - 1) / 16)), _y1 = min(floor((room_height - 1) / 16), floor((vista_y() + vista_h() - 1) / 16))
	var _cx = floor(mouse_x / 16), _cy = floor(mouse_y / 16)
	if (_cx < _x0 || _cx > _x1 || _cy < _y0 || _cy > _y1) return true
	var _r = riel_mapa(false)
	if (!cubeta_libre(_cx * 16, _cy * 16, _o, _r)) return true
	var _v = ds_grid_create(_x1 - _x0 + 1, _y1 - _y0 + 1), _l = [[_cx, _cy]], _dx = [1, -1, 0, 0], _dy = [0, 0, 1, -1]
	ds_grid_clear(_v, 0)
	_v[# _cx - _x0, _cy - _y0] = 1
	for (var _i = 0; _i < array_length(_l); _i++)
	{
		var _c = _l[_i]
		for (var _d = 0; _d < 4; _d++)
		{
			var _x = _c[0] + _dx[_d], _y = _c[1] + _dy[_d]
			if (_x < _x0 || _x > _x1 || _y < _y0 || _y > _y1) continue
			if (_v[# _x - _x0, _y - _y0] == 1) continue
			_v[# _x - _x0, _y - _y0] = 1
			if (cubeta_libre(_x * 16, _y * 16, _o, _r)) array_push(_l, [_x, _y])
		}
	}
	ds_grid_destroy(_v)
	global.cubeta = { o: _o, l: _l, i: 0 }
	return true
}
function cubeta_suelo()   // las piezas de suelo de alrededor, a juego
{
	var _x0 = vista_x() - 64, _x1 = vista_x() + vista_w() + 64, _y0 = vista_y() - 64, _y1 = vista_y() + vista_h() + 64
	suelo_rejilla_abrir()
	with (obj_ground) if (x >= _x0 && x <= _x1 && y >= _y0 && y <= _y1) event_user(5)
	suelo_rejilla_cerrar()
}
// (Step de obj_cubeta) su sitio, su dibujo y el relleno, que se extiende desde donde se ha pulsado
function cubeta_paso()
{
	x = camera_get_view_x(view_get_camera(0)) + camera_get_view_width(view_get_camera(0)) - 26 + obj_cursor.anim_right + global.vdx
	y = camera_get_view_y(view_get_camera(0)) + 134 + global.vdy
	if (obj_levelmanager.editor != 1 || obj_levelmanager.editor_sonidos != 0 || (obj_erase.active == 1 && obj_cursor.fast_clean == 0)) active = 0
	image_index = (active == 0) ? 0 : 1 + (current_time div 180) mod 2
	var _c = global.cubeta
	if (is_struct(_c))
	{
		var _n = array_length(_c.l), _hasta = min(_n, _c.i + max(2, ceil(_n / 14)))
		if (obj_levelmanager.editor != 1) _hasta = _c.i
		else if (global.editor_activity != 1) _hasta = _n   // se ha dado a jugar: lo que falte, de golpe
		if (_hasta > _c.i)
		{
			snd3dw_stop(snd_mario_add)
			snd3dw_play(snd_mario_add, 0, false)
		}
		for (; _c.i < _hasta; _c.i++)
		{
			var _p = _c.l[_c.i], _i = instance_create(_p[0] * 16, _p[1] * 16, _c.o)
			with (_i)
			{
				if (object_index == obj_ground) event_user(8)
				if (!puesto_anima(1) && object_index != obj_ground) expand3 = 1
			}
		}
		if (_c.o == obj_ground) cubeta_suelo()
		if (_c.i >= _n || obj_levelmanager.editor != 1) global.cubeta = 0
	}
}
// (Draw de obj_cursor) con la cubeta elegida el cursor es ella, sin mano, y apunta el chorro. true = ya está dibujado
function cubeta_dibuja()
{
	if (!instance_exists(obj_cubeta) || obj_cubeta.active == 0 || global.cursor != 0 || obj_editormanager.expand_open != 0) return false
	draw_sprite(spr_cubeta_mano, 0, raton_x() - 14, raton_y() - 15)
	return true
}
