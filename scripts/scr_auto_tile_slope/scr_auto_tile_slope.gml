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
	if (_obj == obj_ground && rampa_valor(_cx, _cy) == 2 && suave_en(_cx, _cy) != 0) return 0   // rampa suave (abajo)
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
function rampa_marcada(_px, _py) { return rampa_valor(_px, _py) > 0 }
// 0 suelo normal, 1 herramienta de rampas, 2 herramienta de rampas con la rampa suave
function rampa_valor(_px, _py) {
	var _i = noone
	if (global.suelo_rejilla >= 0) _i = suelo_rejilla_en(_px, _py)
	else _i = instance_position(_px + 8, _py + 8, obj_ground)
	if (_i == noone) return 0
	return variable_instance_exists(_i, "rampa") ? _i.rampa : 0
}

// ¿Esta instancia (en su contexto) es suelo de rampas?
function rampa_mia() {
	return (object_index == obj_ground && variable_instance_exists(id, "rampa") && rampa > 0)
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
	suave_calc(_f)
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
	if (variable_instance_exists(id, "suave_i") && suave_i >= 0 && suave_i < 4) return (suave_i < 2) ? 26.565 : -26.565
	var _k = round(_f) - rampa_base(sprite_index)
	if (_k == 0 || _k == 4) return 45
	if (_k == 1 || _k == 5) return -45
	return 0
}

// Las decoraciones (flores, hierba...) de encima de la casilla (obj_ground con fotograma _f) se
// inclinan y se pegan a la rampa; la ancha (obj_decoracion_4) no cabe en una rampa y se quita
function rampa_dec_ajustar(_f) {
	var _a = rampa_angulo(_f), _alto = (abs(_a) > 40) ? 8 : ((variable_instance_exists(id, "suave_i") && (suave_i == 0 || suave_i == 3)) ? 12 : 4)
	var _cx = x, _cy = y
	with (obj_decoracion_parent)
	{
		if (object_index == obj_decoracion_4)
		{
			if (_a != 0 && bbox_right >= _cx + 1 && bbox_left <= _cx + 14 && bbox_bottom >= _cy - 15 && bbox_top <= _cy - 1)
				instance_destroy()
		}
		else if (x == _cx && y == _cy - 16)
			rampa_dec_poner(_a, _alto)
	}
}

// En la decoración: dibujarla girada _a grados con la base sobre la rampa de la casilla de debajo
// (el centro de la base, (8, 16) del sprite, va a la mitad de la cuesta, un píxel hundido)
function rampa_dec_poner(_a, _alto) {   // _alto: lo que baja la cuesta en medio de la casilla
	dec_ang = _a
	dec_dx = 0
	dec_dy = 0
	if (_a != 0)
	{
		dec_dx = 8 - (8 * dcos(_a) + 16 * dsin(_a))
		dec_dy = 17 + _alto - (16 * dcos(_a) - 8 * dsin(_a))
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
			if (_i.suave >= 0)   // rampa suave: medio píxel por columna
				_s = _i.y + ((_i.suave == 0 || _i.suave == 3) ? 16 : 8) - floor(((_i.suave < 2) ? _fx : 15 - _fx) / 2)
			else if (_i.object_index == obj_slopeleft)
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

// ---------------------------------------------------------------------------------------------
// Rampa suave (la "Gentle Slope" de SMM2): sube una casilla cada dos. Es suelo de rampas con rampa = 2 y sale
// donde la escalera tiene escalones de dos casillas. Sus piezas van en sprites aparte ("sv_" + suelo), porque
// los del suelo tienen los fotogramas contados: 0 "/" baja, 1 "/" alta, 2 "\" alta, 3 "\" baja, 4-7 sus esquinas
// para la casilla de debajo, y 8 y 9 la rampa de techo que va justo debajo de una rampa (sin corte entre las dos).
// ---------------------------------------------------------------------------------------------

// ¿Hay suelo en la casilla? (aunque sea la propia pieza la que pregunta)
function suave_hay(_px, _py) {
	if (_px < 0 || _px >= room_width || _py < 0 || _py >= room_height) return true
	if (object_index == obj_ground && x == _px && y == _py) return true
	return suelo_en(_px, _py, obj_ground)
}
// ¿Pueden ser rampa suave las dos casillas que empiezan en _cx (la baja y la alta)? _d: 1 "/", -1 "\"
function suave_par(_cx, _cy, _d) {
	var _ax = (_d == 1) ? _cx : _cx + 16, _bx = (_d == 1) ? _cx + 16 : _cx   // la baja y la alta
	if (_cy + 16 >= room_height || _cy < 16) return false
	if (rampa_valor(_ax, _cy) != 2 || rampa_valor(_bx, _cy) != 2) return false
	if (suave_hay(_ax, _cy - 16) || suave_hay(_bx, _cy - 16)) return false
	if (suave_hay(_ax - 16 * _d, _cy) || !suave_hay(_bx + 16 * _d, _cy)) return false
	return suave_hay(_ax - 16 * _d, _cy + 16) && suave_hay(_ax, _cy + 16) && suave_hay(_bx, _cy + 16)
}
// 0 no es rampa suave; 1 "/" baja, 2 "/" alta, 3 "\" alta, 4 "\" baja
function suave_en(_cx, _cy) {
	if (suave_par(_cx, _cy, 1)) return 1
	if (suave_par(_cx - 16, _cy, 1)) return 2
	if (suave_par(_cx, _cy, -1) && !suave_par(_cx - 16, _cy, 1)) return suave_par(_cx + 16, _cy, 1) ? 0 : 3
	if (suave_par(_cx - 16, _cy, -1) && !suave_par(_cx - 32, _cy, 1)) return 4
	return 0
}
// Las piezas de esta casilla (obj_ground): suave_i en vez del dibujo normal, suave_o encima
function suave_calc(_f) {
	suave_i = -1
	suave_o = -1
	if (rampa_mia())
	{
		if (rampa == 2) suave_i = suave_en(x, y) - 1
		var _n = sprite_get_number(sprite_index)
		if (suave_i < 0 && _n >= RAMPA_FRAMES)
		{
			var _k = round(_f) - (_n - 12)
			if (_k == 7 && y >= 16 && rampa_marcada(x, y - 16) && rampa_tipo_en(x, y - 16, obj_ground, true) == 1) suave_i = 8
			else if (_k == 6 && y >= 16 && rampa_marcada(x, y - 16) && rampa_tipo_en(x, y - 16, obj_ground, true) == 2) suave_i = 9
		}
	}
	if (suave_i < 0 && y >= 16 && rampa_valor(x, y - 16) == 2)
	{
		var _t = suave_en(x, y - 16)
		if (_t != 0) suave_o = 3 + _t
	}
	return 0
}
// El sprite de las piezas suaves de un suelo, con la apariencia y el tema glitch puestos (-1 si no tiene)
function suave_spr(_spr) {
	static _bases = ["spr_SMB_ground", "spr_SMB3_ground", "spr_ground", "spr_NSMBU_ground"]
	static _tabla = undefined
	if (is_undefined(_tabla))
	{
		_tabla = []
		for (var _i = 0; _i < 4; _i++)
			for (var _j = 1; _j <= 14; _j++)
				for (var _k = 0; _k < 2; _k++)
				{
					var _n = _bases[_i] + ((_j == 1) ? "" : string(_j)) + ((_k == 1) ? "_night" : "")
					var _s = asset_get_index(_n)
					if (_s >= 0) array_push(_tabla, [_s, _n])
				}
	}
	var _es = global.estilo_3dw, _gl = es_glitch() ? 1 : 0
	static _u_spr = -1
	static _u_es = -1
	static _u_gl = -1
	static _u_r = -1
	if (_u_spr == _spr && _u_es == _es && _u_gl == _gl) return _u_r
	_u_spr = _spr
	_u_es = _es
	_u_gl = _gl
	_u_r = -1
	for (var _i = 0; _i < array_length(_tabla); _i++)
	{
		var _t = _tabla[_i]
		if (_t[0] != _spr) continue
		var _m = "sv_" + ((_es == 1) ? "s3dw_" : ((_es == 2) ? "snw_" : "")) + _t[1]
		if (_gl == 1) _u_r = asset_get_index("sgl_" + _m)
		if (_u_r < 0) _u_r = asset_get_index(_m)
		if (_u_r < 0) _u_r = asset_get_index("sv_" + _t[1])
		break
	}
	return _u_r
}

// ---------- El tipo de rampa ----------
global.rampa_tipo = 1      // el que pone la herramienta: 1 normal, 2 suave
global.rampa_par = 0       // en qué columna empiezan los escalones de dos
global.rampa_dedo = { q: noone, t: 0, x: 0, y: 0, hecho: false }

// Con el botón apretado (obj_cursor): sobre una rampa puesta, al rato sale la ventana del tipo. true = no pintar
function rampa_pulsa() {
	var _d = global.rampa_dedo, _cx = floor(mouse_x / 16) * 16, _cy = floor(mouse_y / 16) * 16
	if (mouse_check_button_pressed(mb_left))
	{
		_d.q = noone
		_d.t = 0
		_d.hecho = false
		global.rampa_par = (_cx / 16) mod 2
		if (global.cursor != 0 || global.editor_activity != 1 || room != rm_editor || !scr_insideview()) return false
		if (!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0 || obj_levelmanager.editor_sonidos == 1) return false
		if (instance_exists(obj_ventana) || obj_editormanager.expand_open != 0 || obj_editormanager.zoom != 0) return false
		var _i = instance_position(_cx + 8, _cy + 8, obj_ground)
		if (_i == noone) return false
		if (rampa_lado(_i) == 0) return false
		_d.q = _i
		_d.x = _cx
		_d.y = _cy
		return true
	}
	if (_d.hecho) return true
	if (_d.q == noone) return false
	if (!instance_exists(_d.q) || _cx != _d.x || _cy != _d.y) { _d.q = noone; return false }
	_d.t++
	if (_d.t >= 26)
	{
		_d.hecho = true
		with (instance_create(_d.x + 8, _d.y + 9, obj_ventana))
		{
			sprite_index = spr_windows_2
			id_object = _d.q
			number = 22
		}
	}
	return true
}
// Qué cuesta es la pieza: 1 "/", -1 "\", 0 ninguna
function rampa_lado(_i) {
	var _r = 0
	with (_i)
	{
		if (rampa_mia()) _r = sign(rampa_angulo(image_index))
	}
	return _r
}
function rampa_ventana_botones() {
	for (var _k = 1; _k <= 2; _k++)
	{
		with (instance_create((x - 92) + 25 * _k, y - 39, obj_window_button))
		{
			id_object = other.id_object
			icono = -2
			transform = _k
			if (instance_exists(id_object)) image_index = (id_object.rampa == _k) ? 1 : 0
		}
	}
}
// El dibujo de cada tipo, con el suelo que haya puesto (en el botón, de 24 x 24)
function rampa_icono(_x, _y, _k) {
	var _s = scr_tiles_ground(), _v = suave_spr(_s), _e = 0.625
	if (_k == 1)
	{
		var _b = rampa_base(_s)
		draw_sprite_ext(_s, 43, _x + 12, _y + 12, _e, _e, 0, c_white, 1)
		draw_sprite_ext(_s, _b, _x + 2, _y + 12, _e, _e, 0, c_white, 1)
		draw_sprite_ext(_s, _b, _x + 12, _y + 2, _e, _e, 0, c_white, 1)
		draw_sprite_ext(_s, _b + 2, _x + 12, _y + 12, _e, _e, 0, c_white, 1)
		exit
	}
	if (_v < 0) exit
	draw_sprite_ext(_s, 43, _x + 2, _y + 12, _e, _e, 0, c_white, 1)
	draw_sprite_ext(_s, 43, _x + 12, _y + 12, _e, _e, 0, c_white, 1)
	for (var _i = 0; _i < 2; _i++)
	{
		draw_sprite_ext(_v, _i, _x + 2 + 10 * _i, _y + 2, _e, _e, 0, c_white, 1)
		draw_sprite_ext(_v, 4 + _i, _x + 2 + 10 * _i, _y + 12, _e, _e, 0, c_white, 1)
	}
}
function rampa_pieza_en(_px, _py) { return instance_position(_px + 8, _py + 8, obj_ground) }
// Cambia entera la cuesta de la pieza _q al tipo _k: la cima se queda donde está y el pie se aleja o se acerca
function rampa_cambia(_q, _k) {
	var _d = rampa_lado(_q)
	if (_d == 0 || _q.rampa == _k) { global.rampa_tipo = _k; return true }
	var _an = (_q.rampa == 2) ? 2 : 1, _cx = _q.x, _cy = _q.y, _i, _n = 1, _j, _p, _flota = false
	if (_an == 2 && (_q.suave_i == 0 || _q.suave_i == 3)) _cx += 16 * _d   // desde la alta del escalón
	// arriba del todo, y cuántos escalones hay
	repeat (60)
	{
		_i = rampa_pieza_en(_cx + 16 * _d, _cy - 16)
		if (_i == noone) break
		if (rampa_lado(_i) != _d || _i.rampa != _an) break
		_cx += 16 * _an * _d
		_cy -= 16
	}
	repeat (60)
	{
		_i = rampa_pieza_en(_cx - 16 * _an * _d * _n, _cy + 16 * _n)
		if (_i == noone) break
		if (_i.rampa != _an) break
		if (rampa_lado(_i) != _d)
		{
			// Suelo que flota: el último escalón no tiene nada debajo y se ve plano, pero es el pie de la rampa
			if (!suelo_en(_i.x, _i.y + 16, obj_ground) && !suelo_en(_i.x - 16 * _an * _d, _i.y, obj_ground)) { _n++; _flota = true }
			break
		}
		_n++
	}
	var _pie = _cy + 16 * (_n - 1), _toca = []
	if (_k == 2)
	{
		// hace falta sitio: las columnas nuevas, desde su escalón hasta el pie
		for (_j = 0; _j < _n * 2; _j++)
		{
			var _x = _cx - 16 * _j * _d
			if (_x < 0 || _x >= room_width) return false
			for (var _y = _cy + 16 * (_j div 2); _y <= _pie; _y += 16)
			{
				if (rampa_pieza_en(_x, _y) != noone) continue
				if (collision_rectangle(_x + 1, _y + 1, _x + 14, _y + 14, obj_parent_resource, false, true) != noone) return false
				if (collision_rectangle(_x + 1, _y + 1, _x + 14, _y + 14, obj_groundparent, false, true) != noone) return false
			}
			if (!_flota && !suelo_en(_x, _pie + 16, obj_ground)) return false
		}
		for (_j = 0; _j < _n * 2; _j++)
		{
			var _x = _cx - 16 * _j * _d, _alto = _cy + 16 * (_j div 2)
			for (var _y = _alto; _y <= _pie; _y += 16)
			{
				_p = rampa_pieza_en(_x, _y)
				if (_p == noone) { _p = instance_create(_x, _y, obj_ground); with (_p) event_user(8) }
				if (_y == _alto) _p.rampa = 2
				array_push(_toca, _p)
			}
		}
	}
	else
	{
		for (_j = 0; _j < _n * 2; _j++)
		{
			var _x = _cx - 16 * _j * _d, _nuevo = _cy + 16 * _j
			for (var _y = _cy + 16 * (_j div 2); _y <= _pie; _y += 16)
			{
				_p = rampa_pieza_en(_x, _y)
				if (_p == noone) continue
				if (_y < _nuevo) with (_p) { instance_create(x, y, obj_tile_trigger); event_user(2) }
				else { _p.rampa = 1; array_push(_toca, _p) }
			}
		}
	}
	global.rampa_tipo = _k
	for (_i = 0; _i < array_length(_toca); _i++) with (_toca[_i]) instance_create(x, y, obj_tile_trigger)
	with (_toca[0]) puesto_anima(1)
	return true
}
// Poner suelo con la herramienta de rampas en la casilla del ratón (la suave, de dos en dos)
function rampa_poner(_cx, _cy) {
	var _n = (global.rampa_tipo == 2) ? 2 : 1
	if (_n == 2) _cx = (floor((_cx / 16 - global.rampa_par) / 2) * 2 + global.rampa_par) * 16
	for (var _i = 0; _i < _n; _i++)
	{
		var _x = _cx + 16 * _i
		if (_n == 2)
		{
			if (_x < 0 || _x >= room_width) continue
			if (collision_rectangle(_x + 1, _cy + 1, _x + 14, _cy + 14, obj_parent_resource, false, true) != noone) continue
			if (collision_rectangle(_x + 1, _cy + 1, _x + 14, _cy + 14, obj_groundparent, false, true) != noone) continue
		}
		with (instance_create(_x, _cy, obj_ground))
		{
			rampa = global.rampa_tipo
			instance_create(x, y, obj_tile_trigger)
			event_user(8)
			puesto_anima(1)
		}
	}
}
