function scr_auto_tile_slope() {


}

// ---------------------------------------------------------------------------------------------
// Rampas del suelo. El suelo puesto con la herramienta de rampas (obj_ground con rampa = 1) se
// dibuja y se juega como rampa cuando está en escalera, igual que el autoajuste decide las piezas;
// el suelo normal siempre es bloque. Cada sprite de suelo lleva 12 fotogramas más al final
// (sacados de los tilesets de Mario Maker 2):
//   +0 rampa que sube a la derecha "/"      +1 rampa que sube a la izquierda "\"
//   +2 esquina que se pone encima de la casilla de debajo de "/"   +3 lo mismo debajo de "\"
//   +4 +5 lo mismo que +0 +1 en un tramo fino (con rampa de techo debajo): los bordes se unen
//   +6 rampa de techo con el suelo arriba a la izquierda   +7 con el suelo arriba a la derecha
//   +8 esquina para la casilla de encima de +6   +9 lo mismo encima de +7
//   +10 +11 lo mismo que +6 +7 en un tramo fino (con rampa encima)
// Las casillas de al lado de una rampa usan su pieza normal (con sus bordes) más la esquina.
// ---------------------------------------------------------------------------------------------

// El sprite de suelo más corto (50) + las 12 piezas de rampa
#macro RAMPA_FRAMES 62

// Primer fotograma de las piezas de rampa del sprite
function rampa_base(_spr) {
	return sprite_get_number(_spr) - 12
}

// Como suelo_en, pero fuera del nivel cuenta como suelo (igual que el autoajuste)
function rampa_hay(_px, _py, _obj) {
	if (_px < 0 || _px >= room_width || _py < 0 || _py >= room_height) return true
	return suelo_en(_px, _py, _obj)
}

// ¿La casilla (con suelo) es una rampa? 0 = no, 1 = "/", 2 = "\"
// Es rampa el escalón con hueco encima y hueco a un lado, suelo debajo, suelo al otro lado y
// suelo en la casilla de abajo del lado del hueco (el escalón anterior).
// _abajo: true si ya se sabe que hay suelo debajo (lo pregunta la casilla de debajo, que no se
// ve a sí misma en suelo_en)
function rampa_tipo_en(_cx, _cy, _obj, _abajo) {
	// En la fila de abajo del todo no: el borde del suelo de abajo se volvería rampa
	if (_cy + 16 >= room_height) return 0
	if (rampa_hay(_cx, _cy - 16, _obj)) return 0
	if (!_abajo && !rampa_hay(_cx, _cy + 16, _obj)) return 0
	var _l = rampa_hay(_cx - 16, _cy, _obj)
	var _r = rampa_hay(_cx + 16, _cy, _obj)
	if (!_l && _r && rampa_hay(_cx - 16, _cy + 16, _obj)) return 1
	if (_l && !_r && rampa_hay(_cx + 16, _cy + 16, _obj)) return 2
	return 0
}

// Lo mismo boca abajo: rampa de techo por debajo de un tramo en escalera sin suelo debajo.
// 0 = no, 1 = suelo arriba a la izquierda, 2 = suelo arriba a la derecha
// _arriba: true si ya se sabe que hay suelo encima (lo pregunta la casilla de encima)
function rampa_techo_en(_cx, _cy, _obj, _arriba) {
	if (_cy - 16 < 0) return 0
	if (rampa_hay(_cx, _cy + 16, _obj)) return 0
	if (!_arriba && !rampa_hay(_cx, _cy - 16, _obj)) return 0
	var _l = rampa_hay(_cx - 16, _cy, _obj)
	var _r = rampa_hay(_cx + 16, _cy, _obj)
	if (_l && !_r && rampa_hay(_cx + 16, _cy - 16, _obj)) return 1
	if (!_l && _r && rampa_hay(_cx - 16, _cy - 16, _obj)) return 2
	return 0
}

// ¿Es suelo puesto con la herramienta de rampas el de la casilla (_px, _py)?
function rampa_marcada(_px, _py) {
	var _i = noone
	if (global.suelo_rejilla >= 0) _i = suelo_rejilla_en(_px, _py)
	else _i = instance_position(_px + 8, _py + 8, obj_ground)
	if (_i == noone) return false
	return (variable_instance_exists(_i, "rampa") && _i.rampa == 1)
}

// ¿Esta instancia (en su contexto) es suelo de rampas?
function rampa_mia() {
	return (object_index == obj_ground && variable_instance_exists(id, "rampa") && rampa == 1)
}

// Fotograma de rampa para la casilla (que tiene suelo), o -1 si es una pieza normal.
// _rampa: si la casilla puede ser rampa (el suelo del inicio/meta nunca lo es)
function rampa_frame_en(_cx, _cy, _obj, _spr, _rampa) {
	if (!_rampa || sprite_get_number(_spr) < RAMPA_FRAMES) return -1
	var _b = rampa_base(_spr)
	var _t = rampa_tipo_en(_cx, _cy, _obj, false)
	if (_t != 0)
	{
		// Tramo fino: debajo hay una rampa de techo del mismo lado
		if (rampa_marcada(_cx, _cy + 16) && rampa_techo_en(_cx, _cy + 16, _obj, true) == _t) return _b + 3 + _t
		return _b - 1 + _t
	}
	_t = rampa_techo_en(_cx, _cy, _obj, false)
	if (_t != 0)
	{
		if (rampa_marcada(_cx, _cy - 16) && rampa_tipo_en(_cx, _cy - 16, _obj, true) == _t) return _b + 9 + _t
		return _b + 5 + _t
	}
	return -1
}

// ¿El fotograma es una rampa (de suelo o de techo)?
function rampa_es(_spr, _f) {
	if (sprite_get_number(_spr) < RAMPA_FRAMES) return false
	var _k = round(_f) - rampa_base(_spr)
	return (_k == 0 || _k == 1 || _k == 4 || _k == 5 || _k == 6 || _k == 7 || _k == 10 || _k == 11)
}

// Esquinas que lleva encima la pieza normal de la casilla (obj_ground) con fotograma _f:
// rampa_ov1 debajo de una rampa, rampa_ov2 encima de una rampa de techo (-1 si no)
function rampa_calc_ov(_f) {
	rampa_ov1 = -1
	rampa_ov2 = -1
	if (sprite_get_number(sprite_index) < RAMPA_FRAMES || rampa_es(sprite_index, _f)) return 0
	var _b = rampa_base(sprite_index)
	if (y - 16 >= 0 && rampa_marcada(x, y - 16))
	{
		var _t = rampa_tipo_en(x, y - 16, obj_ground, true)
		if (_t != 0) rampa_ov1 = _b + 1 + _t
	}
	if (y + 16 < room_height && rampa_marcada(x, y + 16))
	{
		var _t2 = rampa_techo_en(x, y + 16, obj_ground, true)
		if (_t2 != 0) rampa_ov2 = _b + 7 + _t2
	}
	return 0
}

// Recalcula la pieza del suelo (obj_ground) si es o era de rampa, y sus esquinas. Así los
// niveles guardados antes (o con otro estilo, que tiene otro número de fotogramas) sacan las
// rampas de la posición de los bloques.
function rampa_reajustar() {
	var _f = rampa_frame_en(x, y, obj_ground, sprite_index, rampa_mia())
	if (_f >= 0)
		image_index = _f
	else if (sprite_get_number(sprite_index) >= RAMPA_FRAMES && image_index >= rampa_base(sprite_index))
		image_index = scr_auto_tile_en(x, y, object_index)
	rampa_calc_ov(image_index)
	// Debajo de una rampa: los niveles guardados antes traen la pieza con el rincón de hierba (ver scr_auto_tile_en)
	if (_f < 0 && rampa_ov1 >= 0) image_index = scr_auto_tile_en(x, y, object_index)
	rampa_dec_ajustar(image_index)
}

// Ángulo de la rampa de suelo del fotograma _f de esta instancia: 45 "/", -45 "\", 0 si no lo es
function rampa_angulo(_f) {
	if (!rampa_mia() || sprite_get_number(sprite_index) < RAMPA_FRAMES) return 0
	var _k = round(_f) - rampa_base(sprite_index)
	if (_k == 0 || _k == 4) return 45
	if (_k == 1 || _k == 5) return -45
	return 0
}

// Las decoraciones (flores, hierba...) de encima de la casilla (obj_ground con fotograma _f) se
// inclinan y se pegan a la rampa; la ancha (obj_decoracion_4) no cabe en una rampa y se quita
function rampa_dec_ajustar(_f) {
	var _a = rampa_angulo(_f)
	var _cx = x, _cy = y
	with (obj_decoracion_parent)
	{
		if (object_index == obj_decoracion_4)
		{
			if (_a != 0 && bbox_right >= _cx + 1 && bbox_left <= _cx + 14 && bbox_bottom >= _cy - 15 && bbox_top <= _cy - 1)
				instance_destroy()
		}
		else if (x == _cx && y == _cy - 16)
			rampa_dec_poner(_a)
	}
}

// En la decoración: dibujarla girada _a grados con la base sobre la rampa de la casilla de debajo
// (el centro de la base, (8, 16) del sprite, va a la mitad de la cuesta, un píxel hundido)
function rampa_dec_poner(_a) {
	dec_ang = _a
	dec_dx = 0
	dec_dy = 0
	if (_a == 45)
	{
		dec_dx = 8 - 24 * 0.7071
		dec_dy = 25 - 8 * 0.7071
	}
	else if (_a == -45)
	{
		dec_dx = 8 + 8 * 0.7071
		dec_dy = 25 - 24 * 0.7071
	}
}

// ---------------------------------------------------------------------------------------------
// Física
// ---------------------------------------------------------------------------------------------

// Altura (y) de la superficie de rampa en la columna _px buscando entre _y0 y _y1, o -1
function rampa_superficie(_px, _y0, _y1) {
	global.bal_quien = noone
	if (instance_exists(obj_balancin))   // la tabla de un balancín (scr_balancin)
	{
		var _bs = balancin_superficie(_px, _y0, _y1)
		if (_bs >= 0) return _bs
	}
	_px = floor(_px)   // (entre dos piezas, con decimales, no se tocaba ninguna y se quedaba clavado)
	var _best = -1
	var _cy = floor(_y0 / 16) * 16
	while (_cy <= _y1)
	{
		var _i = collision_rectangle(_px, _cy, _px, _cy + 15, obj_slopeparent, false, true)
		if (_i != noone && _i.object_index == obj_balancin)
		{
			_i = collision_rectangle(_px, _cy, _px, _cy + 15, obj_slopeleft, false, true)
			if (_i == noone) _i = collision_rectangle(_px, _cy, _px, _cy + 15, obj_sloperight, false, true)
		}
		if (_i != noone)
		{
			var _fx = floor(_px) - _i.x
			var _s
			if (_i.object_index == obj_slopeleft)
				_s = _i.y + 1 + _fx
			else
				_s = _i.y + 16 - _fx
			if (_s <= _i.y + 16 && (_best < 0 || _s < _best)) _best = _s
			if (_best >= 0) return _best
		}
		_cy += 16
	}
	return _best
}

// Margen para las comprobaciones de pared: en una rampa la esquina de cuesta arriba se mete un
// poco en el suelo (los pies van por el centro) y no debe contar como pared.
function rampa_pie() {
	if (variable_instance_exists(id, "en_rampa") && en_rampa) return 8
	return 0
}

// ¿Está apoyado en una rampa? (las rampas no son obj_solidtop: para lo que espera a tocar el suelo)
function rampa_debajo() {
	return rampa_pie() > 0
}

// Pega la instancia (Mario, enemigos, objetos) a la rampa por el centro de los pies.
// Devuelve true si está sobre una rampa.
function rampa_pegar() {
	if (!variable_instance_exists(id, "en_rampa")) en_rampa = 0
	if (vspeed < 0 || !instance_exists(obj_slopeparent))
	{
		en_rampa = 0
		return false
	}
	// Bajando una cuesta (o entrando en ella desde el llano) se sigue pegado aunque se vaya rápido
	var _bajar = 2
	if (en_rampa || vspeed == 0) _bajar = 8
	// (los objetos con el origen en una esquina, como el champiñón, por el centro de su cuerpo: con la
	// x se apoyaban por el lado izquierdo y se hundían en la rampa)
	var _px = x, _pc = (bbox_left + bbox_right) / 2
	if (abs(_pc - x) > 3) _px = _pc
	var _s = rampa_superficie(_px, bbox_bottom - 14, bbox_bottom + _bajar)
	if (_s >= 0 && bbox_bottom >= _s - 1 - _bajar && bbox_bottom <= _s + 13)
	{
		var _bq = global.bal_quien
		if (_bq != noone && balancin_cargar(_bq, _px, en_rampa ? 0 : vspeed))
		{
			en_rampa = 0
			return false
		}
		// En un balancín la altura lleva decimales, para que suba y baje suave (y se dibuja a medio píxel)
		if (_bq != noone) y = floor(y)
		y += (floor(_s) - 1) - bbox_bottom
		if (_bq != noone) y += frac(_s)
		vspeed = 0
		gravity = 0
		en_rampa = 1
		return true
	}
	en_rampa = 0
	return false
}

// Mario nadando: anda por la rampa como en tierra; subiendo a nado no se mete dentro (la rampa lo empuja hacia arriba
// sin frenarlo) y buceando cerca no se le pega
function rampa_pegar_agua() {
	if (!variable_instance_exists(id, "en_rampa")) en_rampa = 0
	if (vspeed >= 0)
	{
		if (!en_rampa && state == 2 && instance_exists(obj_slopeparent))
		{
			var _s = rampa_superficie(x, bbox_bottom - 14, bbox_bottom + 2)
			if (_s < 0 || bbox_bottom < _s - 3) return false
		}
		return rampa_pegar()
	}
	en_rampa = 0
	if (!instance_exists(obj_slopeparent)) return false
	var _t = rampa_superficie(x, bbox_bottom - 14, bbox_bottom)
	if (_t >= 0 && bbox_bottom > _t - 1 && bbox_bottom <= _t + 13) y += (floor(_t) - 1) - bbox_bottom
	return false
}

// Inclinación bajo la instancia: 1 si cuesta abajo es a la derecha ("\"), -1 a la izquierda
// ("/"), 0 si no está en una rampa
function rampa_cuesta() {
	var _px = floor(x)
	var _i = collision_rectangle(_px, bbox_bottom - 14, _px, bbox_bottom + 2, obj_slopeparent, false, true)
	if (_i == noone) return 0
	if (_i.object_index == obj_balancin) return (abs(_i.ang) < 12) ? 0 : -sign(_i.ang)
	if (_i.object_index == obj_slopeleft) return 1
	return -1
}

// Sprite de Mario resbalando; los estilos/trajes sin uno propio usan el de agachado
function rampa_spr_desliz() {
	var _s = scr_marioslide()
	if (is_undefined(_s) || !sprite_exists(_s)) _s = scr_marioduck()
	if ((is_undefined(_s) || !sprite_exists(_s)) && instance_exists(obj_mario)) _s = obj_mario.sprite_index
	return _s
}
