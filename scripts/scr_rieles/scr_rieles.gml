// Raíles (como en SMM2 / SMMWE 5): se pintan arrastrando en el editor, como el suelo, y se unen
// solos con las casillas de al lado (también en diagonal). Lo que pongas encima recorre el raíl
// al jugar y da la vuelta al llegar a un extremo.
// Cada casilla es un obj_rails_res (editor) / obj_rails (juego) sin máscara de colisión, así se
// pueden poner bloques y enemigos encima. Un mapa "cx|cy" -> instancia dice dónde hay raíl.

#macro RIEL_VEL 1          // píxeles por paso de lo que va en el raíl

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

// Casillas unidas a esta: las de los lados siempre; las diagonales solo si no hay raíl en las
// dos casillas que comparten (si no, una esquina en L haría un triángulo)
function riel_vecinos(_m, _cx, _cy) {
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

// (en el contexto de la casilla) dibuja su trozo: media línea hacia cada vecino y un nodo en
// los extremos y las curvas
function riel_dibujar(_m) {
	var _cx = floor(x / 16), _cy = floor(y / 16)
	var _px = _cx * 16 + 8, _py = _cy * 16 + 8
	var _v = riel_vecinos(_m, _cx, _cy)
	var _n = array_length(_v)
	var _claro = make_colour_rgb(232, 232, 232)
	for (var _i = 0; _i < _n; _i++)
		draw_line_width_colour(_px, _py, _px + _v[_i][0] * 8, _py + _v[_i][1] * 8, 4, c_black, c_black)
	for (_i = 0; _i < _n; _i++)
		draw_line_width_colour(_px, _py, _px + _v[_i][0] * 8, _py + _v[_i][1] * 8, 2, _claro, _claro)
	var _recto = (_n == 2 && _v[0][0] == -_v[1][0] && _v[0][1] == -_v[1][1])
	if (_n <= 1)
	{
		// Extremo: cuadrado con punto
		draw_rectangle_colour(_px - 4, _py - 4, _px + 3, _py + 3, c_black, c_black, c_black, c_black, false)
		draw_rectangle_colour(_px - 3, _py - 3, _px + 2, _py + 2, _claro, _claro, _claro, _claro, false)
		draw_rectangle_colour(_px - 1, _py - 1, _px, _py, c_black, c_black, c_black, c_black, false)
	}
	else if (!_recto)
	{
		// Curva o cruce: nodo
		draw_rectangle_colour(_px - 3, _py - 3, _px + 2, _py + 2, c_black, c_black, c_black, c_black, false)
		draw_rectangle_colour(_px - 2, _py - 2, _px + 1, _py + 1, _claro, _claro, _claro, _claro, false)
	}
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

// Pone raíl en la casilla del ratón y en las que haya saltado desde la anterior (si mueves
// rápido o en diagonal no quedan huecos)
function riel_pintar() {
	var _cx = floor(mouse_x / 16), _cy = floor(mouse_y / 16)
	if (mouse_check_button_pressed(mb_left) || !variable_global_exists("riel_ult") || !is_array(global.riel_ult))
		global.riel_ult = [_cx, _cy]
	var _x = global.riel_ult[0], _y = global.riel_ult[1]
	if (abs(_cx - _x) > 24 || abs(_cy - _y) > 24) { _x = _cx; _y = _cy }
	var _m = riel_mapa(false)
	var _puesto = false
	var _seguir = true
	while (_seguir)
	{
		if (_x >= 0 && _y >= 0 && _x * 16 < room_width - 2 && _y * 16 < room_height - 2 && !riel_hay(_m, _x, _y)
			&& collision_rectangle(_x * 16, _y * 16, _x * 16 + 15, _y * 16 + 15, obj_groundparent, true, true) == noone)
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
		audio_stop_sound(snd_rieles)
		audio_play_sound(snd_rieles, 0, false)
	}
}

// (en el contexto de la casilla del editor) la goma la borra; primero lo que haya encima
function riel_borrar() {
	if (global.cursor != 2 || !(mouse_check_button(mb_left) || mouse_check_button(mb_right))) exit
	if (floor(mouse_x / 16) * 16 != x || floor(mouse_y / 16) * 16 != y) exit
	if (!scr_insideview() || global.editor_activity != 1 || obj_editormanager.expand_open != 0 || obj_levelmanager.editor_sonidos != 0 || menu_tapa(0)) exit
	if (collision_point(mouse_x, mouse_y, obj_parent_resource, false, true) != noone) exit
	audio_stop_sound(snd_erase_clean)
	audio_play_sound(snd_erase_clean, 0, false)
	instance_destroy()
}

// ---------- Juego: lo que va encima ----------

function riel_excluido(_o) {
	if (_o == obj_rails || _o == obj_ground || _o == obj_ground2 || _o == obj_ground3 || _o == obj_modelsolid || _o == obj_modelbgo) return true
	var _n = object_get_name(_o)
	if (string_pos("mario", _n) > 0 || string_pos("luigi", _n) > 0 || string_pos("toad", _n) > 0) return true
	if (string_pos("camera", _n) > 0 || string_pos("manager", _n) > 0 || string_pos("control", _n) > 0) return true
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
		var _ax, _ay
		if (sprite_index >= 0 && bbox_right > bbox_left)
		{
			_ax = floor((bbox_left + bbox_right) / 32)
			_ay = floor((bbox_bottom - 4) / 16)
		}
		else
		{
			_ax = floor(x / 16)
			_ay = floor(y / 16)
		}
		if (!riel_hay(_m, _ax, _ay)) continue
		var _v = riel_vecinos(_m, _ax, _ay)
		if (array_length(_v) == 0) continue
		rl_cx = _ax; rl_cy = _ay
		rl_ox = x - (_ax * 16 + 8); rl_oy = y - (_ay * 16 + 8)
		var _e = riel_elegir(_v, 0, 0)
		rl_nx = _ax + _e[0]; rl_ny = _ay + _e[1]
		rl_t = 0
		array_push(global.riel_cosas, id)
	}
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
			var _len = (rl_nx != rl_cx && rl_ny != rl_cy) ? 22.627 : 16
			rl_t += RIEL_VEL / _len
			var _vueltas = 0
			while (rl_t >= 1 && _vueltas < 4)
			{
				_vueltas++
				rl_t -= 1
				var _dx = rl_nx - rl_cx, _dy = rl_ny - rl_cy
				rl_cx = rl_nx; rl_cy = rl_ny
				var _e = riel_elegir(riel_vecinos(_m, rl_cx, rl_cy), _dx, _dy)
				if (is_undefined(_e)) { rl_t = 0; break }
				rl_nx = rl_cx + _e[0]; rl_ny = rl_cy + _e[1]
			}
			var _tx = lerp(rl_cx, rl_nx, rl_t) * 16 + 8 + rl_ox
			var _ty = lerp(rl_cy, rl_ny, rl_t) * 16 + 8 + rl_oy
			var _mx = _tx - x, _my = _ty - y
			// Si es un bloque, se lleva a quien esté de pie encima
			if ((_mx != 0 || _my != 0) && (object_index == obj_solidtop || object_is_ancestor(object_index, obj_solidtop)))
			{
				var _b = id
				with (obj_mario)
					if (place_meeting(x, y + 2, _b) && !place_meeting(x, y, _b)) { x += _mx; y += _my }
			}
			x = _tx; y = _ty
			vspeed = 0
		}
	}
}
