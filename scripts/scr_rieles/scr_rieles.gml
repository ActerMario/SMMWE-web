// Raíles (como en SMM2 / SMMWE 5): se pintan arrastrando en el editor, como el suelo, y se unen
// solos con las casillas de al lado (también en diagonal). Lo que pongas encima recorre el raíl
// al jugar y da la vuelta al llegar a un extremo.
// Cada casilla es un obj_rails_res (editor) / obj_rails (juego) sin máscara de colisión, así se
// pueden poner bloques y enemigos encima. Un mapa "cx|cy" -> instancia dice dónde hay raíl.

#macro RIEL_VEL 1          // píxeles por paso de lo que va en el raíl
#macro RIEL_FLECHA 10      // tamaño en píxeles de la flecha de dirección en el editor

function riel_clave(_cx, _cy) {
	return string(_cx) + "|" + string(_cy)
}

// Mapa de raíles del editor (_juego = false) o de la partida (_juego = true)
function riel_mapa(_juego) {
	if (_juego)
	{
		if (!variable_global_exists("riel_mapa_j")) global.riel_mapa_j = ds_map_create()
		return global.riel_mapa_j
	}
	if (!variable_global_exists("riel_mapa_e")) global.riel_mapa_e = ds_map_create()
	return global.riel_mapa_e
}

function riel_hay(_m, _cx, _cy) {
	var _i = ds_map_find_value(_m, riel_clave(_cx, _cy))
	if (is_undefined(_i) || !instance_exists(_i)) return false
	return (floor(_i.x / 16) == _cx && floor(_i.y / 16) == _cy)
}

// (en el contexto de la casilla) se apunta en el mapa
function riel_registrar(_m) {
	var _cx = floor(x / 16), _cy = floor(y / 16)
	if (!riel_hay(_m, _cx, _cy)) ds_map_set(_m, riel_clave(_cx, _cy), id)
}

// Casillas unidas a esta. Un extremo abierto (el circulito, compuerta 5) es el final de su raíl:
// se une solo a una casilla (la primera de riel_vecinos_base que no sea otro circulito), así dos
// raíles que acaban con circulito uno al lado del otro no se pegan por el circulito.
function riel_vecinos(_m, _cx, _cy) {
	var _v = riel_vecinos_base(_m, _cx, _cy)
	var _yo5 = (riel_compuerta_en(_m, _cx, _cy) == 5)
	var _r = []
	for (var _i = 0; _i < array_length(_v); _i++)
	{
		var _nx = _cx + _v[_i][0], _ny = _cy + _v[_i][1]
		if (riel_compuerta_en(_m, _nx, _ny) == 5)
		{
			// otro circulito: nunca se unen; una casilla normal, solo si es la que ha elegido el circulito
			if (_yo5) continue
			var _e = riel_circulito_une(_m, _nx, _ny)
			if (_e == undefined || _e[0] != -_v[_i][0] || _e[1] != -_v[_i][1]) continue
		}
		array_push(_r, _v[_i])
		if (_yo5) break   // el circulito se une a una sola casilla
	}
	return _r
}

// Hacia qué casilla va el circulito de (_cx, _cy): la primera de al lado que no sea otro circulito
function riel_circulito_une(_m, _cx, _cy) {
	var _v = riel_vecinos_base(_m, _cx, _cy)
	for (var _i = 0; _i < array_length(_v); _i++)
		if (riel_compuerta_en(_m, _cx + _v[_i][0], _cy + _v[_i][1]) != 5)
			return _v[_i]
	return undefined
}

// Casillas de al lado con raíl: las de los lados siempre; las diagonales solo si no hay raíl en las
// dos casillas que comparten (si no, una esquina en L haría un triángulo)
function riel_vecinos_base(_m, _cx, _cy) {
	var _r = []
	if (riel_hay(_m, _cx + 1, _cy)) array_push(_r, [1, 0])
	if (riel_hay(_m, _cx - 1, _cy)) array_push(_r, [-1, 0])
	if (riel_hay(_m, _cx, _cy + 1)) array_push(_r, [0, 1])
	if (riel_hay(_m, _cx, _cy - 1)) array_push(_r, [0, -1])
	var _d = [[1, 1], [1, -1], [-1, 1], [-1, -1]]
	for (var _i = 0; _i < 4; _i++)
	{
		var _dx = _d[_i][0], _dy = _d[_i][1]
		if (riel_hay(_m, _cx + _dx, _cy + _dy) && !riel_hay(_m, _cx + _dx, _cy) && !riel_hay(_m, _cx, _cy + _dy))
			array_push(_r, _d[_i])
	}
	return _r
}

// Sprite de raíl del estilo del nivel (sacados de las hojas de SMM2). Fotogramas, en el orden de
// direcciones R, L, D, U, DR, UL, UR, DL: 0-7 extremo con cuadrado y su medio tramo, 8-15 medio
// tramo con nodo, 16-23 medio tramo solo, 24 cuadrado suelto
function riel_sprite() {
	switch (global.apariencia)
	{
		case 0: return spr_riel_SMB
		case 1: return spr_riel_SMB3
		case 3: return spr_riel_NSMBU
	}
	return spr_riel_SMW
}

function riel_dir(_dx, _dy) {
	if (_dy == 0) return (_dx > 0) ? 0 : 1
	if (_dx == 0) return (_dy > 0) ? 2 : 3
	if (_dx > 0) return (_dy > 0) ? 4 : 6
	return (_dy > 0) ? 7 : 5
}

// (en el contexto de la casilla) dibuja su pieza según los raíles de al lado: extremo, tramo
// recto, o nodo en las curvas y cruces
function riel_dibujar(_m) {
	var _cx = floor(x / 16), _cy = floor(y / 16)
	var _px = _cx * 16, _py = _cy * 16
	var _s = riel_sprite()
	var _v = riel_vecinos(_m, _cx, _cy)
	var _n = array_length(_v)
	if (_n == 0) draw_sprite(_s, 24, _px, _py)
	// Extremo: con barrera, sin el cuadradito (la bola va en su sitio): solo el tramo que llega
	else if (_n == 1) draw_sprite(_s, ((riel_compuerta_de(id) > 0) ? 8 : 0) + riel_dir(_v[0][0], _v[0][1]), _px, _py)
	else
	{
		var _recto = (_n == 2 && _v[0][0] == -_v[1][0] && _v[0][1] == -_v[1][1])
		var _base = _recto ? 16 : 8
		for (var _i = 0; _i < _n; _i++)
			draw_sprite(_s, _base + riel_dir(_v[_i][0], _v[_i][1]), _px, _py)
	}
	// Barrera on/off: en el editor siempre entera; jugando, punteada si no está activa
	var _c = riel_compuerta_de(id)
	if (_c == 5 && _n != 1) _c = 0   // extremo abierto en una casilla que ya no es extremo
	if (_c > 0)
		riel_dibujar_compuerta(_c, _px + 8, _py + 8, (obj_levelmanager.editor == 1) || riel_compuerta_activa(_c), _v)
}

// ---------- Barreras on/off ----------
// En la casilla: direct_t (editor) / compuerta (juego): 0 nada, 1 roja, 2 azul, 3 verde, 4 rosa.
// Activa = su color es el del interruptor (rojo/azul: global.onoffblock 0/1; verde/rosa:
// global.onoffblock2 0/1). Roja/azul es un desvío: activa manda lo que pasa por la salida de
// arriba y desactivada por la de abajo. Verde/rosa activa atrapa lo que llega hasta que se desactive.

function riel_compuerta_de(_i) {
	if (!instance_exists(_i)) return 0
	if (_i.object_index == obj_rails) return _i.compuerta
	return _i.direct_t
}

function riel_compuerta_en(_m, _cx, _cy) {
	var _i = ds_map_find_value(_m, riel_clave(_cx, _cy))
	if (is_undefined(_i) || !riel_hay(_m, _cx, _cy)) return 0
	return riel_compuerta_de(_i)
}

function riel_compuerta_activa(_c) {
	var _a = variable_global_exists("onoffblock") ? global.onoffblock : 0
	var _b = variable_global_exists("onoffblock2") ? global.onoffblock2 : 0
	switch (_c)
	{
		case 1: return _a == 0
		case 2: return _a == 1
		case 3: return _b == 0
		case 4: return _b == 1
	}
	return false
}

function riel_color(_c) {
	switch (_c)
	{
		case 1: return make_colour_rgb(232, 40, 32)
		case 2: return make_colour_rgb(48, 88, 232)
		case 3: return make_colour_rgb(40, 184, 64)
		case 4: return make_colour_rgb(248, 120, 192)
	}
	return c_white
}

// Salidas hacia arriba (dy < 0) o hacia abajo (dy > 0) de una lista de vecinos
function riel_filtrar_dy(_v, _signo) {
	var _r = []
	for (var _i = 0; _i < array_length(_v); _i++) if (sign(_v[_i][1]) == _signo) array_push(_r, _v[_i])
	return _r
}

// Barrera: activa, bola de su color con aro blanco; desactivada, aro de su color hueco. En los
// desvíos (roja/azul), solo jugando (en el editor no), unas flechas en esquina con dos puntitos
// desde la bola señalan por dónde sigue: la que toca, brillante; la otra, apagada (activa = la de
// arriba, desactivada = la de abajo). En el extremo izquierdo o derecho de un raíl salen dos
// esquinas en diagonal hacia fuera (arriba y abajo); en el extremo de arriba o de abajo, una sola
// flecha hacia arriba o hacia abajo; en medio del raíl, las salidas de arriba y de abajo que tenga
function riel_salidas_desvio(_v) {
	var _arr = [], _aba = []
	if (array_length(_v) == 1)
	{
		var _ox = -_v[0][0], _oy = -_v[0][1]
		if (_oy == 0) { _arr = [[_ox, -1]]; _aba = [[_ox, 1]] }
		else if (_ox == 0) { }   // extremo de arriba o de abajo: sin flechas (en OFF se cae, en ON da la vuelta)
		else if (_oy < 0) _arr = [[_ox, _oy]]
		else _aba = [[_ox, _oy]]
	}
	return [_arr, _aba]
}

// Dónde poner el origen (pixel 4 de 9) de spr_riel_bola para que su centro caiga en _c
function riel_bola_pos(_c, _esc) {
	if (_esc == 1) return round(_c)
	return _c - 0.5 * _esc
}

function riel_dibujar_compuerta(_c, _x, _y, _activa, _v, _esc = 1) {
	// 5: extremo abierto (lo que llega se cae): en el raíl ya es la pieza oficial del extremo con
	// circulito (riel_dibujar); en la ventana, solo su circulito (spr_riel_aro)
	if (_c == 5)
	{
		if (array_length(_v) == 0)
			draw_sprite_ext(spr_riel_aro, clamp(global.apariencia, 0, 3), _x - 8 * _esc, _y - 8 * _esc, _esc, _esc, 0, c_white, 1)
		exit
	}
	var _col = riel_color(_c)
	var _cx = _x - 0.5, _cy = _y - 0.5
	var _jugando = instance_exists(obj_levelmanager) && obj_levelmanager.editor == 0
	if (_c <= 2 && array_length(_v) > 0 && _jugando)
	{
		var _sal = riel_salidas_desvio(_v)
		for (var _k = 0; _k < 2; _k++)
		{
			var _lista = _sal[_k]
			var _al = ((_k == 0) == _activa) ? 1 : 0.35
			draw_set_alpha(_al)
			for (var _i = 0; _i < array_length(_lista); _i++)
			{
				var _dx = _lista[_i][0], _dy = _lista[_i][1]
				// Punta en la esquina de la casilla (un poco por fuera) y dos puntitos hasta ella
				var _px = _cx + _dx * 13, _py = _cy + _dy * 13
				draw_circle_colour(_cx + _dx * 6.5, _cy + _dy * 6.5, 1, _col, _col, false)
				draw_circle_colour(_cx + _dx * 9.5, _cy + _dy * 9.5, 1, _col, _col, false)
				if (_dx != 0 && _dy != 0)
				{
					// Esquina en L que apunta hacia fuera en diagonal
					draw_line_width_colour(_px, _py, _px - _dx * 5, _py, 2, _col, _col)
					draw_line_width_colour(_px, _py, _px, _py - _dy * 5, 2, _col, _col)
				}
				else if (_dx == 0)
				{
					draw_line_width_colour(_px, _py, _px - 4, _py - _dy * 4, 2, _col, _col)
					draw_line_width_colour(_px, _py, _px + 4, _py - _dy * 4, 2, _col, _col)
				}
				else
				{
					draw_line_width_colour(_px, _py, _px - _dx * 4, _py - 4, 2, _col, _col)
					draw_line_width_colour(_px, _py, _px - _dx * 4, _py + 4, 2, _col, _col)
				}
			}
			draw_set_alpha(1)
		}
	}
	// Bola pixelada de 9x9 (spr_riel_bola, tools/crear_riel_bola.py): un dibujo por estilo
	var _est = clamp(global.apariencia, 0, 3)
	draw_sprite_ext(spr_riel_bola, _est * 8 + (clamp(_c, 1, 4) - 1) * 2 + (_activa ? 1 : 0), riel_bola_pos(_x, _esc), riel_bola_pos(_y, _esc), _esc, _esc, 0, c_white, 1)
}

// ---------- Editor: pintar ----------

function riel_puede_pintar() {
	return (room == rm_editor && instance_exists(obj_levelmanager) && obj_levelmanager.editor == 1
		&& instance_exists(obj_editormanager) && obj_editormanager.expand_open == 0 && obj_editormanager.zoom == 0
		&& scr_insideview() && global.cursor == 0 && global.editor_activity == 1
		&& (obj_cursor.dont_move == 0 || obj_cursor.dont_move == 2) && !menu_tapa(0)
		&& instance_exists(obj_creation_preview)
		&& !place_meeting(obj_creation_preview.x, obj_creation_preview.y, obj_parent_layout))
}

// ¿Está ocupada la casilla por suelo o por un bloque? Ahí no se ponen raíles. (En el editor el suelo
// es obj_ground; obj_groundparent solo existe al jugar)
function riel_bloqueado(_cx, _cy) {
	var _x = _cx * 16, _y = _cy * 16
	if (collision_rectangle(_x + 4, _y + 4, _x + 11, _y + 11, obj_ground, false, true) != noone) return true
	if (collision_rectangle(_x + 4, _y + 4, _x + 11, _y + 11, obj_parent_resource_block, false, true) != noone) return true
	return (collision_rectangle(_x, _y, _x + 15, _y + 15, obj_groundparent, true, true) != noone)
}

// ¿Hay un objeto del editor puesto en esta casilla?
function riel_objeto_en(_cx, _cy) {
	return collision_rectangle(_cx * 16 + 4, _cy * 16 + 4, _cx * 16 + 11, _cy * 16 + 11, obj_parent_resource, false, true)
}

// Casilla de raíl por la que va un objeto: la de su centro (las cosas grandes como la sierra van
// por el medio); si ahí no hay raíl, la de sus pies. undefined si no está en ningún raíl
function riel_casilla_cosa(_i, _m) {
	var _ax, _ay
	with (_i)
	{
		if (sprite_index >= 0 && bbox_right > bbox_left)
		{
			_ax = floor((bbox_left + bbox_right) / 32)
			_ay = floor((bbox_top + bbox_bottom) / 32)
			if (riel_hay(_m, _ax, _ay)) return [_ax, _ay]
			_ay = floor((bbox_bottom - 4) / 16)
		}
		else
		{
			_ax = floor(x / 16)
			_ay = floor(y / 16)
		}
	}
	if (riel_hay(_m, _ax, _ay)) return [_ax, _ay]
	return undefined
}

// Objeto del editor que va por esta casilla de raíl (solo uno, aunque tape varias casillas)
function riel_objeto_propio(_m, _cx, _cy) {
	var _r = noone
	with (obj_parent_resource)
	{
		// El suelo no va por los raíles: sin flecha
		if (object_index == obj_rails_res || object_index == obj_ground || object_is_ancestor(object_index, obj_ground)) continue
		if (bbox_right < _cx * 16 - 64 || bbox_left > _cx * 16 + 80 || bbox_bottom < _cy * 16 - 64 || bbox_top > _cy * 16 + 80) continue
		var _c = riel_casilla_cosa(id, _m)
		if (is_array(_c) && _c[0] == _cx && _c[1] == _cy) { _r = id; break }
	}
	return _r
}

// Burbuja de colores de barrera encima de la casilla _cx,_cy: casillas de 20 px
function riel_menu_boton(_cx, _cy, _k) {
	var _x0 = _cx * 16 + 8 - 40 + _k * 20, _y0 = _cy * 16 - 26
	return [_x0, _y0, _x0 + 19, _y0 + 19]
}

// Con la burbuja abierta, una pulsación es para ella: si cae en un color pone (o quita, si ya
// estaba) esa barrera; en cualquier caso la cierra. Devuelve si había burbuja.
function riel_menu_pulsar() {
	if (!variable_global_exists("riel_menu") || !is_array(global.riel_menu)) return false
	var _m = riel_mapa(false)
	var _mc = global.riel_menu
	global.riel_menu = undefined
	global.riel_consumir = true
	global.riel_pulsado = undefined
	var _r = ds_map_find_value(_m, riel_clave(_mc[0], _mc[1]))
	for (var _k = 0; _k < 4; _k++)
	{
		var _b = riel_menu_boton(_mc[0], _mc[1], _k)
		if (mouse_x >= _b[0] && mouse_x <= _b[2] && mouse_y >= _b[1] && mouse_y <= _b[3] && !is_undefined(_r) && riel_hay(_m, _mc[0], _mc[1]))
		{
			_r.direct_t = (_r.direct_t == _k + 1) ? 0 : _k + 1
			snd3dw_play(snd_colocar_item_bloque, 0, false)
		}
	}
	return true
}

// Pone raíl en la casilla del ratón y en las que haya saltado desde la anterior (si mueves
// rápido o en diagonal no quedan huecos). Pulsar un raíl sin arrastrar abre la burbuja de barreras.
function riel_pintar() {
	var _cx = floor(mouse_x / 16), _cy = floor(mouse_y / 16)
	var _m = riel_mapa(false)
	if (mouse_check_button_pressed(mb_left))
	{
		global.riel_consumir = false
		if (riel_menu_pulsar()) exit
		global.riel_pulsado = riel_hay(_m, _cx, _cy) ? [_cx, _cy] : undefined
		global.riel_ult = [_cx, _cy]
	}
	if (variable_global_exists("riel_consumir") && global.riel_consumir) exit
	if (!variable_global_exists("riel_ult") || !is_array(global.riel_ult)) global.riel_ult = [_cx, _cy]
	var _x = global.riel_ult[0], _y = global.riel_ult[1]
	if (abs(_cx - _x) > 24 || abs(_cy - _y) > 24) { _x = _cx; _y = _cy }
	var _puesto = false
	var _seguir = true
	while (_seguir)
	{
		if (_x >= 0 && _y >= 0 && _x * 16 < room_width - 2 && _y * 16 < room_height - 2 && !riel_hay(_m, _x, _y)
			&& !riel_bloqueado(_x, _y))
		{
			with (instance_create(_x * 16, _y * 16, obj_rails_res)) riel_registrar(_m)
			_puesto = true
		}
		if (_x == _cx && _y == _cy) _seguir = false
		else { _x += sign(_cx - _x); _y += sign(_cy - _y) }
	}
	global.riel_ult = [_cx, _cy]
	if (_puesto)
	{
		global.riel_pulsado = undefined
		snd3dw_stop(snd_rieles)
		snd3dw_play(snd_rieles, 0, false)
	}
}

// Direcciones en el orden de los sprites
function riel_dirs() {
	return [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [-1, -1], [1, -1], [-1, 1]]
}

// Dirección con la que arranca lo que está en la casilla (rotacion: 0 = la primera, 1-8 = elegida)
function riel_arranque(_m, _cx, _cy, _rot) {
	var _v = riel_vecinos(_m, _cx, _cy)
	if (array_length(_v) == 0) return undefined
	if (_rot > 0)
	{
		var _ds = riel_dirs()
		var _d = _ds[_rot - 1]
		for (var _i = 0; _i < array_length(_v); _i++)
			if (_v[_i][0] == _d[0] && _v[_i][1] == _d[1]) return _d
	}
	return _v[0]
}

// (casilla del editor, en su Step) la flecha del objeto que tiene encima: pulsarla (sin
// arrastrar el objeto) la gira hacia la siguiente salida del raíl
function riel_flecha_paso() {
	var _cx = floor(x / 16), _cy = floor(y / 16)
	var _p = [_cx * 16 + 8, _cy * 16 + 8]
	if (mouse_check_button_pressed(mb_left) || mouse_check_button_released(mb_left)) _p = riel_flecha_xy(riel_mapa(false), _cx, _cy)
	var _en = (mouse_x >= _p[0] - 5 && mouse_x <= _p[0] + 4 && mouse_y >= _p[1] - 5 && mouse_y <= _p[1] + 4)
	if (mouse_check_button_pressed(mb_left))
		riel_fl_pulsada = (_en && global.editor_activity == 1 && !menu_tapa(0) && riel_objeto_propio(riel_mapa(false), _cx, _cy) != noone)
	if (mouse_check_button_released(mb_left) && riel_fl_pulsada)
	{
		riel_fl_pulsada = false
		if (!_en || riel_objeto_propio(riel_mapa(false), _cx, _cy) == noone) exit
		var _m = riel_mapa(false)
		var _v = riel_vecinos(_m, _cx, _cy)
		var _n = array_length(_v)
		if (_n < 2) exit
		var _a = riel_arranque(_m, _cx, _cy, rotacion)
		var _k = 0
		for (var _i = 0; _i < _n; _i++) if (_v[_i][0] == _a[0] && _v[_i][1] == _a[1]) _k = _i
		var _sig = _v[(_k + 1) mod _n]
		rotacion = riel_dir(_sig[0], _sig[1]) + 1
		snd3dw_play(snd_change_arrow, 0, false)
	}
}

// Objetos que ya tienen su propia flecha (la plataforma y las cintas): yendo por un raíl, la suya
// se pone en la casilla de la izquierda y la del raíl a la derecha (antes de la del tamaño)
function riel_flecha_propia(_o) {
	return (_o == obj_platform_res || _o == obj_cinta_res || _o == obj_cinta_on_res)
}

// (en el contexto de la plataforma o la cinta del editor) centro de su propia flecha
function riel_flecha_propia_x() {
	if (instance_exists(obj_rails_res) && is_array(riel_casilla_cosa(id, riel_mapa(false)))) return x + 8
	return x + 16 * size_x / 2
}

// Las plataformas no llenan la casilla: su dibujo es una tira pegada arriba (10-12 px de alto según
// el estilo). Yendo por un raíl se bajan lo justo para que el raíl les pase por el medio
function riel_plat_bajar(_spr) {
	var _n = object_get_name(object_index)
	if (string_pos("plataforma", _n) == 0 && string_pos("platform", _n) == 0) return 0
	_n = sprite_get_name(_spr)
	if (string_pos("SMB_platform", _n) > 0) return 3
	if (string_pos("SMB3_platform", _n) > 0) return 2
	if (_n == "spr_platform" || _n == "spr_platform_blue") return 2
	return 0
}

// (en el contexto de la plataforma del editor) cuánto bajar su dibujo
function riel_plat_bajar_res() {
	if (drag == 1 || !instance_exists(obj_rails_res) || !is_array(riel_casilla_cosa(id, riel_mapa(false)))) return 0
	return riel_plat_bajar(sprite_index)
}

// Dónde va la flecha de dirección del raíl de la casilla _cx,_cy
function riel_flecha_xy(_m, _cx, _cy) {
	var _o = riel_objeto_propio(_m, _cx, _cy)
	if (_o != noone && riel_flecha_propia(_o.object_index)) return [_o.x + 16 * (_o.size_x - 2) + 8, _o.y + 8 - ((_o.object_index == obj_platform_res) ? 0 : cinta_inc(_o.size_y)) * (16 * (_o.size_x - 2) - 8)]
	return [_cx * 16 + 8, _cy * 16 + 8]
}

function riel_dibujar_flecha(_x, _y, _d) {
	// La flecha de cambiar dirección del editor (como las plataformas), pequeña en el centro para
	// que se vea el objeto: 0 abajo, 1 derecha, 2 arriba, 3 izquierda; diagonales, la derecha girada
	var _e = RIEL_FLECHA / 18
	var _a = 0, _f = 1
	if (_d[0] == 0 || _d[1] == 0)
	{
		_f = 3
		if (_d[1] > 0) _f = 0
		else if (_d[0] > 0) _f = 1
		else if (_d[1] < 0) _f = 2
	}
	else _a = point_direction(0, 0, _d[0], _d[1])
	var _h = 9 * _e
	var _ox = _h * dcos(_a) + _h * dsin(_a), _oy = -_h * dsin(_a) + _h * dcos(_a)
	draw_sprite_ext(spr_change_direction, _f, _x - _ox, _y - _oy, _e, _e, _a, c_white, 1)
}

// ¿Hay un botón o panel del editor en _x,_y? (la flecha del raíl se dibuja desde el cursor, por
// encima de todo, y no debe tapar los botones)
function riel_tapado(_x, _y) {
	var _l = ds_list_create()
	var _n = collision_rectangle_list(_x - 9, _y - 9, _x + 9, _y + 9, all, false, true, _l, false)
	var _r = false
	for (var _k = 0; _k < _n && !_r; _k++)
	{
		var _i = _l[| _k]
		var _o = _i.object_index
		if (_o == obj_cursor || _o == obj_creation_preview || _o == obj_grid) continue
		if (string_pos("manager", object_get_name(_o)) > 0) continue   // ocupan toda la pantalla
		if (_i.visible && _i.depth < -1 && riel_es_interfaz(_o)) _r = true
	}
	ds_list_destroy(_l)
	return _r
}

// (desde el Draw del cursor) lo que va por encima de los objetos: las flechas de lo que está en
// los raíles, y con la carta de raíles el extremo elegido, los botones para seguir y la burbuja
function riel_dibujar_guia() {
	if (!instance_exists(obj_levelmanager) || obj_levelmanager.editor != 1) exit
	// Se dibuja desde el cursor (por encima de todo): con un menú o panel abierto, nada
	if (editor_menu_abierto()) exit
	var _m = riel_mapa(false)
	with (obj_rails_res)
	{
		var _cx = floor(x / 16), _cy = floor(y / 16)
		if (riel_objeto_propio(_m, _cx, _cy) == noone) continue
		var _a = riel_arranque(_m, _cx, _cy, rotacion)
		var _p = riel_flecha_xy(_m, _cx, _cy)
		if (!is_undefined(_a) && !riel_tapado(_p[0], _p[1])) riel_dibujar_flecha(_p[0], _p[1], _a)
	}
	if (global.select_resource != obj_rails_res)
	{
		global.riel_menu = undefined
		exit
	}
	// Pulsación con la burbuja abierta que no ha llegado al pintado (p. ej. encima de la barra
	// de arriba): también la atiende
	if (mouse_check_button_pressed(mb_left)) riel_menu_pulsar()
	// Soltar sin arrastrar encima de un raíl sin objeto: burbuja de barreras
	if (mouse_check_button_released(mb_left) && variable_global_exists("riel_pulsado") && is_array(global.riel_pulsado))
	{
		var _p = global.riel_pulsado
		global.riel_pulsado = undefined
		if (_p[0] == floor(mouse_x / 16) && _p[1] == floor(mouse_y / 16) && riel_hay(_m, _p[0], _p[1]) && riel_objeto_en(_p[0], _p[1]) == noone)
			riel_abrir_ventana(_p[0], _p[1])
	}
	if (variable_global_exists("riel_menu") && is_array(global.riel_menu))
	{
		var _mc = global.riel_menu
		var _b0 = riel_menu_boton(_mc[0], _mc[1], 0), _b3 = riel_menu_boton(_mc[0], _mc[1], 3)
		var _az = make_colour_rgb(24, 32, 120)
		draw_set_colour(c_white)
		draw_roundrect_ext(_b0[0] - 4, _b0[1] - 4, _b3[2] + 4, _b3[3] + 4, 8, 8, false)
		draw_set_colour(_az)
		draw_roundrect_ext(_b0[0] - 3, _b0[1] - 3, _b3[2] + 3, _b3[3] + 3, 8, 8, false)
		var _r = ds_map_find_value(_m, riel_clave(_mc[0], _mc[1]))
		var _act = is_undefined(_r) ? 0 : riel_compuerta_de(_r)
		for (var _k = 0; _k < 4; _k++)
		{
			var _b = riel_menu_boton(_mc[0], _mc[1], _k)
			draw_set_colour((_act == _k + 1) ? make_colour_rgb(255, 230, 120) : c_white)
			draw_roundrect_ext(_b[0] + 1, _b[1] + 1, _b[2] - 1, _b[3] - 1, 6, 6, false)
			riel_dibujar_compuerta(_k + 1, _b[0] + 10, _b[1] + 10, true, [])
		}
		draw_set_colour(c_white)
		draw_line_width_colour(_mc[0] * 16 + 8, _b0[3] + 4, _mc[0] * 16 + 8, _mc[1] * 16 + 4, 2, c_white, c_white)
	}
	if (!variable_global_exists("riel_ult") || !is_array(global.riel_ult)) exit
	var _cx = global.riel_ult[0], _cy = global.riel_ult[1]
	if (!riel_hay(_m, _cx, _cy) || is_array(global.riel_menu)) exit
	// Los botones para seguir el raíl solo en un extremo (o en una casilla suelta)
	if (array_length(riel_vecinos(_m, _cx, _cy)) > 1) exit
	var _rojo = make_colour_rgb(120, 16, 24), _osc = make_colour_rgb(40, 0, 8), _amar = make_colour_rgb(248, 200, 32)
	for (var _dy = -1; _dy <= 1; _dy++)
		for (var _dx = -1; _dx <= 1; _dx++)
		{
			if (_dx == 0 && _dy == 0) continue
			var _x = _cx + _dx, _y = _cy + _dy
			if (_x < 0 || _y < 0 || _x * 16 >= room_width - 2 || _y * 16 >= room_height - 2 || riel_hay(_m, _x, _y)) continue
			if (riel_bloqueado(_x, _y)) continue
			var _px = _x * 16 + 8, _py = _y * 16 + 8
			draw_rectangle_colour(_px - 6, _py - 6, _px + 5, _py + 5, _osc, _osc, _osc, _osc, false)
			draw_rectangle_colour(_px - 5, _py - 5, _px + 4, _py + 4, _rojo, _rojo, _rojo, _rojo, false)
			draw_rectangle_colour(_px - 3, _py - 3, _px + 2, _py + 2, _amar, _amar, _amar, _amar, false)
			draw_rectangle_colour(_px - 1, _py - 1, _px, _py, _rojo, _rojo, _rojo, _rojo, false)
		}
}

// (en el contexto de la casilla del editor) la goma la borra; primero lo que haya encima
function riel_borrar() {
	if (global.cursor != 2 || !(mouse_check_button(mb_left) || mouse_check_button(mb_right))) exit
	if (floor(mouse_x / 16) * 16 != x || floor(mouse_y / 16) * 16 != y) exit
	if (!scr_insideview() || global.editor_activity != 1 || obj_editormanager.expand_open != 0 || obj_levelmanager.editor_sonidos != 0 || menu_tapa(0)) exit
	if (collision_point(mouse_x, mouse_y, obj_parent_resource, false, true) != noone) exit
	snd3dw_stop(snd_erase_clean)
	snd3dw_play(snd_erase_clean, 0, false)
	instance_destroy()
}

// ---------- Juego: lo que va encima ----------

// Botones, paneles y demás cosas del editor (están en la sala aunque se juegue)
function riel_es_interfaz(_o) {
	var _n = object_get_name(_o)
	var _p = ["menu", "panel", "button", "btn", "expand", "editor", "creator", "cursor", "erase", "robot", "grid", "arrow_lock", "logo", "preview", "window", "alert", "noti", "pausa", "settings"]
	for (var _k = 0; _k < array_length(_p); _k++) if (string_pos(_p[_k], _n) > 0) return true
	return (_o == obj_dog || _o == obj_cubeta)
}

function riel_excluido(_o) {
	if (_o == obj_rails || _o == obj_ground || _o == obj_ground2 || _o == obj_ground3 || _o == obj_modelsolid || _o == obj_modelbgo) return true
	var _n = object_get_name(_o)
	if (string_pos("mario", _n) > 0 || string_pos("luigi", _n) > 0 || string_pos("toad", _n) > 0) return true
	if (string_pos("camera", _n) > 0 || string_pos("manager", _n) > 0 || string_pos("control", _n) > 0 || string_pos("card", _n) > 0) return true
	if (riel_es_interfaz(_o)) return true
	if (object_is_ancestor(_o, obj_decoracion_parent)) return true
	// Los objetos del editor siguen ahí (ocultos) al jugar: no se tocan
	if (_o == obj_parent_resource || object_is_ancestor(_o, obj_parent_resource) || _o == obj_rails_res) return true
	return false
}

// Hacia dónde sigue: lo más recto posible; solo da la vuelta si no hay otra salida
function riel_elegir(_v, _dx, _dy) {
	var _n = array_length(_v)
	if (_n == 0) return undefined
	if (_dx == 0 && _dy == 0) return _v[0]
	var _mejor = undefined, _ms = -99
	var _ld = sqrt(_dx * _dx + _dy * _dy)
	for (var _i = 0; _i < _n; _i++)
	{
		var _a = _v[_i]
		if (_a[0] == -_dx && _a[1] == -_dy) continue
		var _s = (_a[0] * _dx + _a[1] * _dy) / (sqrt(_a[0] * _a[0] + _a[1] * _a[1]) * _ld)
		if (_s > _ms) { _ms = _s; _mejor = _a }
	}
	if (is_undefined(_mejor)) return [-_dx, -_dy]
	return _mejor
}

// Al empezar la partida: engancha lo que esté encima de un raíl
function riel_enganchar() {
	var _m = riel_mapa(true)
	global.riel_cosas = []
	with (all)
	{
		if (persistent || riel_excluido(object_index)) continue
		var _cc = riel_casilla_cosa(id, _m)
		if (!is_array(_cc)) continue
		var _ax = _cc[0], _ay = _cc[1]
		var _ri = ds_map_find_value(_m, riel_clave(_ax, _ay))
		var _e = riel_arranque(_m, _ax, _ay, _ri.arranque)
		if (is_undefined(_e)) continue
		rl_cx = _ax; rl_cy = _ay
		rl_ox = x - (_ax * 16 + 8); rl_oy = y - (_ay * 16 + 8)
		if ((object_index == obj_plataforma || object_index == obj_plataforma_blue) && variable_instance_exists(id, "sprite")) rl_oy += riel_plat_bajar(sprite)
		rl_nx = _ax + _e[0]; rl_ny = _ay + _e[1]
		rl_dx = _e[0]; rl_dy = _e[1]
		rl_t = 0
		rl_espera = false
		rl_suelto = false  // se soltó (extremo abierto o lanzado desde un desvío): ya no va por raíles
		rl_cae = false
		rl_imp = 0         // > 0: recién lanzado desde un desvío, pasos que le quedan sin caer
		array_push(global.riel_cosas, id)
	}
}

// (en el contexto de lo que va en el raíl) en el extremo de un raíl con desvío rojo/azul sale
// lanzado hacia donde brilla la flecha (activa, la de arriba; desactivada, la de abajo): más
// rápido que por el raíl y, al poco rato, empieza a caer. Si por el camino toca otro raíl, sigue
// por él. Si ese lanzamiento no llegaría a ningún raíl, no salta: activa hace de extremo normal
// (da la vuelta) y desactivada hace de extremo abierto (se cae)
#macro RIEL_LANZA_VEL 2     // píxeles por paso en cada eje al salir lanzado
#macro RIEL_LANZA_PASOS 20  // pasos que va recto antes de empezar a caer
function riel_saltar_desvio(_v, _c, _m) {
	var _sal = riel_salidas_desvio(_v)
	var _lista = _sal[riel_compuerta_activa(_c) ? 0 : 1]
	if (array_length(_lista) == 0) return false
	var _dx = _lista[0][0], _dy = _lista[0][1]
	if (!riel_lanza_llega(_m, rl_cx, rl_cy, _dx, _dy)) return false
	rl_dx = _dx; rl_dy = _dy
	rl_suelto = true
	rl_cae = true
	rl_hx = _dx * RIEL_LANZA_VEL
	rl_vy = _dy * RIEL_LANZA_VEL
	rl_imp = RIEL_LANZA_PASOS
	rl_yset = undefined
	rl_sx = rl_cx; rl_sy = rl_cy
	rl_nx = rl_cx; rl_ny = rl_cy
	return true
}

// ¿El lanzamiento desde la casilla _cx,_cy en la diagonal _dx,_dy llega a otro raíl antes de
// chocar con algo sólido o salirse del nivel? (la misma trayectoria que hace riel_caer)
function riel_lanza_llega(_m, _cx, _cy, _dx, _dy) {
	var _x = _cx * 16 + 8, _y = _cy * 16 + 8
	var _hx = _dx * RIEL_LANZA_VEL, _vy = _dy * RIEL_LANZA_VEL
	for (var _p = 0; _p < 600; _p++)
	{
		if (_p >= RIEL_LANZA_PASOS) _vy = min(_vy + 0.25, 6)
		_x += _hx; _y += _vy
		if (_x < 0 || _x > room_width || _y > room_height + 16) return false
		var _ax = floor(_x / 16), _ay = floor(_y / 16)
		if ((_ax != _cx || _ay != _cy) && riel_hay(_m, _ax, _ay)) return true
		if (collision_point(_x, _y, obj_solid, false, true) != noone) return false
		if (_vy > 0 && collision_point(_x, _y, obj_solidtop, false, true) != noone) return false
	}
	return false
}

// (en el contexto de lo que va en el raíl) se suelta del raíl y cae, con el impulso que llevaba
function riel_soltar() {
	rl_suelto = true
	rl_cae = true
	rl_imp = 0
	rl_hx = rl_dx * RIEL_VEL
	// Hacia arriba sale con un empujón y luego cae
	rl_vy = (rl_dy < 0) ? -3.5 : rl_dy * RIEL_VEL
	rl_yset = undefined
	rl_sx = rl_cx; rl_sy = rl_cy
}

// (en el contexto de lo suelto) sigue avanzando a la misma velocidad que llevaba en el raíl
// mientras cae, hasta llegar al suelo. Si el objeto ya cae solo (tiene su propia gravedad, como los
// enemigos), solo se le empuja hacia delante hasta que toque el suelo
function riel_caer(_m) {
	if (!rl_cae) exit
	if (variable_instance_exists(id, "rl_imp") && rl_imp > 0)
	{
		// Recién lanzado desde un desvío: va recto y rápido, sin caer todavía
		rl_imp--
		if (place_meeting(x + rl_hx, y, obj_solid)) rl_hx = 0
		if (place_meeting(x, y + rl_vy, obj_solid)) { rl_vy = 0; rl_imp = 0 }
		x += rl_hx; y += rl_vy
		vspeed = 0
		rl_yset = y
		riel_caer_en_riel(_m)
		exit
	}
	var _propio = (!is_undefined(rl_yset) && y != rl_yset)
	if (_propio) rl_yset = undefined
	if (place_meeting(x, y + 1, obj_solidtop) && !place_meeting(x, y, obj_solidtop) && rl_vy >= 0) { rl_cae = false; exit }
	if (!place_meeting(x + rl_hx, y, obj_solid)) x += rl_hx
	if (_propio || variable_instance_exists(id, "rl_propio")) { rl_propio = true; exit }
	rl_vy = min(rl_vy + 0.25, 6)
	if (rl_vy > 0 && place_meeting(x, y + rl_vy, obj_solidtop) && !place_meeting(x, y, obj_solidtop))
	{
		// Llega al suelo: se queda encima
		var _n = 0
		while (!place_meeting(x, y + 1, obj_solidtop) && _n < 8) { y += 1; _n++ }
		rl_cae = false
		vspeed = 0
		exit
	}
	y += rl_vy
	vspeed = 0
	rl_yset = y
	if (riel_caer_en_riel(_m)) exit
	if (y > room_height + 64) instance_destroy()
}

// (en el contexto de lo suelto) ¿ha caído en otro raíl? Sigue por él
function riel_caer_en_riel(_m) {
	var _cx = floor((x - rl_ox) / 16), _cy = floor((y - rl_oy) / 16)
	if ((_cx == rl_sx && _cy == rl_sy) || !riel_hay(_m, _cx, _cy)) return false
	rl_suelto = false; rl_cae = false; rl_imp = 0
	rl_cx = _cx; rl_cy = _cy; rl_t = 0
	rl_dx = sign(rl_hx); rl_dy = (rl_vy > 0) ? 1 : ((rl_vy < 0) ? -1 : 0)
	x = _cx * 16 + 8 + rl_ox; y = _cy * 16 + 8 + rl_oy
	if (!riel_siguiente(_m)) { rl_nx = rl_cx; rl_ny = rl_cy }
	return true
}

// (en el contexto de lo que va en el raíl) elige la siguiente casilla desde rl_cx,rl_cy
function riel_siguiente(_m) {
	var _v = riel_vecinos(_m, rl_cx, rl_cy)
	// Extremo abierto (o desvío rojo/azul desactivado en un extremo de arriba o de abajo): lo que
	// llega por el raíl no da la vuelta, se cae
	var _c0 = riel_compuerta_en(_m, rl_cx, rl_cy)
	var _cae = (_c0 == 5) || ((_c0 == 1 || _c0 == 2) && !riel_compuerta_activa(_c0) && array_length(_v) == 1 && _v[0][0] == 0)
	if (_cae && array_length(_v) == 1 && _v[0][0] == -rl_dx && _v[0][1] == -rl_dy)
	{
		riel_soltar()
		rl_nx = rl_cx; rl_ny = rl_cy
		return false
	}
	// Desvío rojo/azul: activo, por la salida de arriba; desactivado, por la de abajo
	var _c = riel_compuerta_en(_m, rl_cx, rl_cy)
	if ((_c == 1 || _c == 2) && array_length(_v) == 2 && _v[0][0] == -_v[1][0] && _v[0][1] == -_v[1][1])
	{
		// Tramo recto (también en diagonal): activa no deja pasar y da la vuelta; desactivada, pasa
		if (riel_compuerta_activa(_c))
		{
			rl_dx = -rl_dx; rl_dy = -rl_dy
			rl_nx = rl_cx + rl_dx; rl_ny = rl_cy + rl_dy
			if (!riel_hay(_m, rl_nx, rl_ny)) { rl_nx = rl_cx; rl_ny = rl_cy; return false }
			return true
		}
		_c = 0
	}
	if (_c == 1 || _c == 2)
	{
		var _f = riel_filtrar_dy(_v, riel_compuerta_activa(_c) ? -1 : 1)
		var _sin_vuelta = []
		for (var _i = 0; _i < array_length(_f); _i++)
			if (!(_f[_i][0] == -rl_dx && _f[_i][1] == -rl_dy)) array_push(_sin_vuelta, _f[_i])
		if (array_length(_sin_vuelta) > 0) _v = _sin_vuelta
		else if (array_length(_v) == 1 && riel_saltar_desvio(_v, _c, _m)) return false
		else if (array_length(_v) == 1 && !riel_compuerta_activa(_c) && _v[0][0] == -rl_dx && _v[0][1] == -rl_dy)
		{
			// Desactivada en un extremo sin raíl al que saltar: como el extremo abierto, se cae
			riel_soltar()
			rl_nx = rl_cx; rl_ny = rl_cy
			return false
		}
		else if (riel_compuerta_activa(_c))
		{
			// Activa (rojo en ON, azul en OFF) sin salida hacia arriba: no deja pasar, da la vuelta
			rl_dx = -rl_dx; rl_dy = -rl_dy
			rl_nx = rl_cx + rl_dx; rl_ny = rl_cy + rl_dy
			if (!riel_hay(_m, rl_nx, rl_ny)) { rl_nx = rl_cx; rl_ny = rl_cy; return false }
			return true
		}
	}
	var _e = riel_elegir(_v, rl_dx, rl_dy)
	if (is_undefined(_e)) { rl_nx = rl_cx; rl_ny = rl_cy; return false }
	rl_nx = rl_cx + _e[0]; rl_ny = rl_cy + _e[1]
	rl_dx = _e[0]; rl_dy = _e[1]
	return true
}

// (en el contexto de un jugador) ¿está de pie encima de _b? El juego lo deja a veces 1 px metido
// en las plataformas, así que vale con que sus pies estén a la altura de la parte de arriba
function riel_de_pie(_b) {
	return place_meeting(x, y + 2, _b) && bbox_bottom <= _b.bbox_top + 1 && vspeed >= 0
}

// (lo llama una de las casillas, en el End Step) mueve todo lo enganchado
function riel_mover() {
	var _m = riel_mapa(true)
	var _lista = global.riel_cosas
	for (var _k = 0; _k < array_length(_lista); _k++)
	{
		var _i = _lista[_k]
		if (!instance_exists(_i)) continue
		with (_i)
		{
			if (rl_suelto)
			{
				// Suelto o lanzado: si es un bloque, se lleva a quien esté de pie encima
				var _x0 = x, _y0 = y, _encima = []
				if (rl_cae && (object_index == obj_solidtop || object_is_ancestor(object_index, obj_solidtop)))
				{
					var _b = id
					with (obj_mario) if (riel_de_pie(_b)) array_push(_encima, id)
				}
				riel_caer(_m)
				if (instance_exists(id)) for (var _e = 0; _e < array_length(_encima); _e++)
					with (_encima[_e]) { x += other.x - _x0; y += other.y - _y0 }
				continue
			}
			if (rl_espera)
			{
				// Atrapado en una barrera verde/rosa: sigue cuando se desactive
				var _c = riel_compuerta_en(_m, rl_cx, rl_cy)
				if (!(_c >= 3 && riel_compuerta_activa(_c)))
				{
					rl_espera = false
					riel_siguiente(_m)
				}
			}
			else
			{
				var _len = (rl_nx != rl_cx && rl_ny != rl_cy) ? 22.627 : 16
				if (rl_nx != rl_cx || rl_ny != rl_cy) rl_t += RIEL_VEL / _len
				else if (!riel_siguiente(_m)) rl_t = 0
				var _vueltas = 0
				while (rl_t >= 1 && _vueltas < 4)
				{
					_vueltas++
					rl_t -= 1
					rl_cx = rl_nx; rl_cy = rl_ny
					var _c3 = riel_compuerta_en(_m, rl_cx, rl_cy)
					if (_c3 >= 3 && riel_compuerta_activa(_c3))
					{
						rl_espera = true
						rl_t = 0
						rl_nx = rl_cx; rl_ny = rl_cy
						break
					}
					if (!riel_siguiente(_m)) { rl_t = 0; break }
				}
				if (rl_suelto) continue
			}
			var _tx = lerp(rl_cx, rl_nx, rl_t) * 16 + 8 + rl_ox
			var _ty = lerp(rl_cy, rl_ny, rl_t) * 16 + 8 + rl_oy
			var _mx = _tx - x, _my = _ty - y
			// Si es un bloque, se lleva a quien esté de pie encima
			if ((_mx != 0 || _my != 0) && (object_index == obj_solidtop || object_is_ancestor(object_index, obj_solidtop)))
			{
				var _b = id
				with (obj_mario)
					if (riel_de_pie(_b)) { x += _mx; y += _my }
			}
			x = _tx; y = _ty
			vspeed = 0
		}
	}
}

// Sprite del bloque on/off: _verde 0 = rojo (ON) / azul (OFF), 1 = verde (ON) / rosa (OFF);
// _estado = su interruptor (0 ON, 1 OFF)
function onoff_sprite(_verde, _estado) {
	if (_verde >= 2) return bloque_p_sprite()
	var _k = (_verde ? 2 : 0) + (_estado ? 1 : 0)
	switch (global.apariencia)
	{
		case 0:
			switch (_k) { case 0: return spr_SMB_onoffblock_on; case 1: return spr_SMB_onoffblock_off; case 2: return spr_SMB_onoffblock_verde; default: return spr_SMB_onoffblock_rosa }
		case 1:
			switch (_k) { case 0: return spr_SMB3_onoffblock_on; case 1: return spr_SMB3_onoffblock_off; case 2: return spr_SMB3_onoffblock_verde; default: return spr_SMB3_onoffblock_rosa }
		case 3:
			switch (_k) { case 0: return spr_NSMBU_onoffblock_on; case 1: return spr_NSMBU_onoffblock_off; case 2: return spr_NSMBU_onoffblock_verde; default: return spr_NSMBU_onoffblock_rosa }
	}
	switch (_k) { case 0: return spr_onoffblock_on; case 1: return spr_onoffblock_off; case 2: return spr_onoffblock_verde; default: return spr_onoffblock_rosa }
}

// ¿Hay un menú o panel del editor abierto (la rueda de objetos, guardar, ajustes...)?
function editor_menu_abierto() {
	return (menu_tapa(-100000) || instance_exists(obj_panel_save_load) || instance_exists(obj_apariencia) || instance_exists(obj_bg_selection)
		|| instance_exists(obj_time) || instance_exists(obj_autoavance) || instance_exists(obj_condiciones) || instance_exists(obj_alert_load)
		|| instance_exists(obj_window_alert) || (instance_exists(obj_editormanager) && obj_editormanager.expand_open != 0))
}

// Ventana de barreras del raíl: la misma ventana del juego que la de los objetos (obj_ventana),
// con las cartas de los bloques on/off rojo, azul, verde y rosa. Pulsar la elegida la quita.
function riel_abrir_ventana(_cx, _cy) {
	var _r = ds_map_find_value(riel_mapa(false), riel_clave(_cx, _cy))
	if (is_undefined(_r) || !instance_exists(_r) || instance_exists(obj_ventana)) exit
	// La ventana deja sin carta elegida: al cerrarla se vuelve a la de raíles (riel_ventana_cerrada)
	global.riel_carta = noone
	with (obj_card_item) if (active == 1) global.riel_carta = id
	global.riel_volver = true
	with (instance_create(_cx * 16 + 8, _cy * 16 + 9, obj_ventana))
	{
		// 5 casillas (la quinta, extremo abierto) solo en los extremos del raíl
		sprite_index = riel_es_extremo(_r) ? spr_riel_ventana : spr_windows_4
		id_object = _r
		number = 15
	}
}

// ¿Esta casilla de raíl del editor es un extremo (un solo vecino)?
function riel_es_extremo(_r) {
	if (!instance_exists(_r)) return false
	return array_length(riel_vecinos(riel_mapa(false), floor(_r.x / 16), floor(_r.y / 16))) == 1
}

// (desde el Step de obj_ventana, number 15) crea los botones
function riel_ventana_botones() {
	var _iconos = [13, 14, 235, 236, 0]
	var _nb = riel_es_extremo(id_object) ? 5 : 4
	for (var _k = 0; _k < _nb; _k++)
	{
		var _ico = _iconos[_k]
		var _sel = (instance_exists(id_object) && id_object.direct_t == _k + 1) ? 1 : 0
		var _b = instance_create(x - ((_nb == 5) ? 142 : 117) + _k * 25, y - 39, obj_window_button)
		_b.id_object = id_object
		_b.index_object = _ico
		_b.image_index = _sel
		_b.transform = _k + 1
	}
}

// (desde el Destroy de obj_ventana) tras la ventana de barreras, sigue elegida la carta de raíles
function riel_ventana_cerrada() {
	if (!variable_global_exists("riel_volver") || !global.riel_volver) exit
	global.riel_volver = false
	global.select_resource = obj_rails_res
	if (instance_exists(global.riel_carta))
	{
		with (obj_card_item) active = 0
		global.riel_carta.active = 1
	}
}

// ¿Este botón de ventana es de la ventana de barreras de un raíl?
function riel_es_boton(_b) {
	return (_b.id_object != obj_lighting && instance_exists(_b.id_object) && _b.id_object.object_index == obj_rails_res)
}
