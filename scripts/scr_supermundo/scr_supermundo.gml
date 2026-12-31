// Supermundos (como los de SMM2): datos, dibujo del mapa y partida guardada.
// Un supermundo = hasta 8 mundos de 7x4 casillas; en cada casilla cabe una pieza.
//   g[i] (terreno): "~" mar   "_" llano   "A" "B" "C" llano con adorno   "u" curva (sin sitio en medio)   "H" puente
//   h[i] (colina): 0 nada, 1 arriba, 2 la pared con la escalera, 3 nube, 4 la planta que sube a la nube
//   m[i] (por dónde sale el camino): 1 arriba, 2 derecha, 4 abajo, 8 izquierda. Se pasa si las dos casillas se dan la mano
//   c[i] (qué hay encima): "." nada   "-" camino   "S" salida   "G" castillo (meta)   "c" nivel   "K" "L" "M" casas de Toad   "P" tubería
//   n[i] nivel de la casilla (0 = ninguno): { c código, n nombre, a autor, s estilo, t entorno, i dibujo (-1 = según el entorno), f archivo del Guardabot }
//   go: dibujo de la meta (0 castillo, 1 barco volador de Bowser)
#macro SM_W 7
#macro SM_H 4
#macro SM_ARCHIVO "supermundos.dat"
#macro SM_MAX_MUNDOS 8
#macro SM_VIDAS_MIN 1
function sm_iniciar() {
	global.sm_activo = 0        // se está jugando un nivel de un supermundo
	global.sm_abrir = ""        // qué abrir al entrar en Niveles Mundiales: "editor", "robot", "lista"
	global.sm_dat = undefined   // el supermundo que se juega
	global.sm_prog = undefined  // la partida: vidas, mundo, casilla y lo superado
	global.sm_origen = "editor"
	global.sm_cod = ""
	global.sm_tab = [38,35,39,36,41,2,42,3,37,34,5,4,40,1,6,0,44,38,38,38,23,38,38,38,16,38,38,38,8,38,38,38,46,21,38,38,38,38,38,38,18,10,38,38,38,38,38,38,31,38,38,38,38,38,38,38,14,38,38,38,38,38,38,38,45,20,19,9,38,38,38,38,38,38,38,38,38,38,38,38,32,38,38,38,38,38,38,38,38,38,38,38,38,38,38,38,29,12,38,38,38,38,38,38,38,38,38,38,38,38,38,38,27,38,38,38,38,38,38,38,38,38,38,38,38,38,38,38,43,38,17,38,22,38,7,38,38,38,38,38,38,38,38,38,28,38,38,38,11,38,38,38,38,38,38,38,38,38,38,38,33,38,38,38,38,38,38,38,38,38,38,38,38,38,38,38,25,38,38,38,38,38,38,38,38,38,38,38,38,38,38,38,30,38,13,38,38,38,38,38,38,38,38,38,38,38,38,38,24,38,38,38,38,38,38,38,38,38,38,38,38,38,38,38,26,38,38,38,38,38,38,38,38,38,38,38,38,38,38,38,15,38,38,38,38,38,38,38,38,38,38,38,38,38,38,38]   // casilla de borde según qué vecinas son tierra
	global.sm_guardado = { huecos: [0, 0, 0, 0, 0, 0], edit: 0, partidas: {}, pub: "" }
	if (!file_exists(working_directory + SM_ARCHIVO)) exit
	var _f = file_text_open_read(working_directory + SM_ARCHIVO)
	var _t = file_text_read_string(_f)
	file_text_close(_f)
	try
	{
		var _d = json_parse(_t)
		if (is_struct(_d) && is_array(_d.huecos) && array_length(_d.huecos) == 6 && is_struct(_d.partidas)) global.sm_guardado = _d
	}
	catch (_e) { show_debug_message("supermundos: archivo ilegible") }
}
function sm_escribir() {
	var _f = file_text_open_write(working_directory + SM_ARCHIVO)
	file_text_write_string(_f, json_stringify(global.sm_guardado))
	file_text_close(_f)
}
function sm_mundo_nuevo(_t) {   // el mapa con el que se empieza en SMM2, casilla por casilla
	var _w = { t: _t, g: array_create(28, "~"), h: array_create(28, 0), c: array_create(28, "."), m: array_create(28, 0), n: array_create(28, 0), go: 0 }
	var _l = [[5, "_", 6], [6, "_", 8], [12, "H", 5], [16, "_", 5], [17, "_", 12], [18, "H", 10], [19, "_", 9], [21, "_", 2], [22, "_", 10], [23, "_", 11], [24, "_", 9]]
	for (var _i = 0; _i < array_length(_l); _i++)
	{
		var _k = _l[_i][0]
		_w.g[_k] = _l[_i][1]
		_w.m[_k] = _l[_i][2]
		_w.c[_k] = "-"
	}
	_w.h[9] = 1; _w.h[16] = 2; _w.m[9] = 14; _w.c[9] = "-"
	_w.c[21] = "S"
	_w.c[6] = "G"
	sm_orienta(_w)
	return _w;
}
function sm_nuevo() { return { v: 2, vidas: 30, w: [sm_mundo_nuevo(0)] }; }
function sm_copia(_d) { return json_parse(json_stringify(_d)); }
// ¿Se puede usar lo que ha llegado (del archivo o del servidor)?
function sm_vale(_d) {
	try
	{
		if (!is_struct(_d) || !is_array(_d.w) || _d.v != 2) return false;
		var _n = array_length(_d.w)
		if (_n < 1 || _n > SM_MAX_MUNDOS) return false;
		_d.vidas = clamp(floor(real(_d.vidas)), 1, 99)
		for (var _i = 0; _i < _n; _i++)
		{
			var _w = _d.w[_i]
			_w.t = clamp(floor(real(_w.t)), 0, 7)
			_w.go = sm_go(_w)
			if (array_length(_w.c) != 28 || array_length(_w.m) != 28 || array_length(_w.n) != 28 || array_length(_w.g) != 28 || array_length(_w.h) != 28) return false;
			for (var _k = 0; _k < 28; _k++)
			{
				if (!is_string(_w.c[_k]) || string_length(_w.c[_k]) != 1 || string_pos(_w.c[_k], ".-SGcKLMP") == 0) return false;
				if (!is_string(_w.g[_k]) || string_length(_w.g[_k]) != 1 || string_pos(_w.g[_k], "~_ABCuH") == 0) return false;
				_w.h[_k] = clamp(floor(real(_w.h[_k])), 0, 4)
				_w.m[_k] = clamp(floor(real(_w.m[_k])), 0, 15)
				var _q = _w.n[_k]
				if (is_struct(_q)) _q.i = variable_struct_exists(_q, "i") ? clamp(floor(real(_q.i)), -1, 15) : -1
			}
		}
		return true;
	}
	catch (_e) { return false; }
}
function sm_mar(_g) { return (_g == "~" || _g == "H"); }
function sm_nivel(_c) { return (_c == "c" || _c == "G"); }
function sm_parada(_c) { return (string_pos(_c, "SGcKLMP") > 0); }
function sm_casa(_c) { return (_c == "K" || _c == "L" || _c == "M"); }   // casa de Toad
function sm_para(_w, _i) { return (sm_parada(_w.c[_i]) || sm_sitio(_w, _i)); }   // ahí se para el personaje, haya nivel o no
function sm_sitio(_w, _i) { return (_w.c[_i] == "-" && _w.g[_i] != "u" && _w.h[_i] != 2 && _w.h[_i] != 4); }   // ¿cabe un nivel, una casa o una tubería?
function sm_lado(_i, _d) {   // casilla de al lado (_d: 0 arriba, 1 derecha, 2 abajo, 3 izquierda) o -1
	var _x = _i mod SM_W, _y = _i div SM_W
	if (_d == 0) return (_y > 0) ? _i - SM_W : -1;
	if (_d == 1) return (_x < SM_W - 1) ? _i + 1 : -1;
	if (_d == 2) return (_y < SM_H - 1) ? _i + SM_W : -1;
	return (_x > 0) ? _i - 1 : -1;
}
function sm_bit(_d) { return (1 << _d); }
function sm_pasa(_w, _a, _d) {   // ¿se puede ir de una casilla a la de ese lado?
	if ((_w.m[_a] & sm_bit(_d)) == 0) return false;
	var _b = sm_lado(_a, _d)
	if (_b < 0) return false;
	return ((_w.m[_b] & sm_bit((_d + 2) mod 4)) != 0);
}
// La salida y el castillo dan la mano a los caminos que les llegan
function sm_orienta(_w) {
	for (var _i = 0; _i < 28; _i++)
	{
		if (_w.c[_i] != "S" && _w.c[_i] != "G") continue
		var _m = 0
		for (var _d = 0; _d < 4; _d++)
		{
			var _j = sm_lado(_i, _d)
			if (_j < 0) continue
			if (_w.c[_j] == "S" || _w.c[_j] == "G") { _m |= sm_bit(_d); continue }
			if ((_w.m[_j] & sm_bit((_d + 2) mod 4)) != 0) _m |= sm_bit(_d)
		}
		if (_m == 0) _m = (_w.c[_i] == "S") ? ((_i mod 7 == 6) ? 8 : 2) : ((_i mod 7 == 0) ? 2 : 8)
		_w.m[_i] = _m
	}
}
// Casillas a las que se puede llegar desde la salida. _hecho: niveles superados (undefined = todos)
function sm_alcance(_w, _hecho) {
	var _v = array_create(28, false), _cola = [], _s = -1
	for (var _i = 0; _i < 28; _i++) if (_w.c[_i] == "S") _s = _i
	if (_s < 0) return _v;
	_v[_s] = true
	array_push(_cola, _s)
	for (var _q = 0; _q < array_length(_cola); _q++)
	{
		var _a = _cola[_q], _ca = _w.c[_a]
		if (is_array(_hecho) && sm_nivel(_ca) && is_struct(_w.n[_a]) && !_hecho[_a]) continue   // por un nivel sin superar no se pasa (por un punto vacío, sí)
		if (is_array(_hecho) && sm_casa(_ca) && !_hecho[_a]) continue   // ni por una casa de Toad sin haber jugado su minijuego
		for (var _d = 0; _d < 4; _d++)
		{
			if (!sm_pasa(_w, _a, _d)) continue
			var _b = sm_lado(_a, _d)
			if (!_v[_b]) { _v[_b] = true; array_push(_cola, _b) }
		}
		if (_ca == "P")
			for (var _j = 0; _j < 28; _j++) if (_w.c[_j] == "P" && !_v[_j]) { _v[_j] = true; array_push(_cola, _j) }
	}
	return _v;
}
// Lo que le falta a un mundo para poder jugarse ("" = nada)
function sm_falta(_w, _n) {
	var _a = sm_alcance(_w, undefined), _g = -1, _t = 0
	for (var _i = 0; _i < 28; _i++)
	{
		if (_w.c[_i] == "G") _g = _i
		if (_w.c[_i] == "P") _t++
	}
	var _m = tr("Mundo ", "World ", "Mundo ", "Mondo ", "世界 ") + string(_n + 1) + ": "
	if (_g < 0 || !_a[_g]) return _m + tr("el camino no llega al castillo", "the path does not reach the castle", "o caminho não chega ao castelo", "la strada non arriva al castello", "道路没有通到城堡");
	if (!is_struct(_w.n[_g])) return _m + tr("falta el nivel del castillo", "the castle has no course", "falta o nível do castelo", "manca il livello del castello", "城堡还没有关卡");
	for (var _i = 0; _i < 28; _i++)
		if (_w.c[_i] == "c" && !is_struct(_w.n[_i])) return _m + tr("hay un punto sin nivel", "a point has no course", "há um ponto sem nível", "un punto non ha livello", "有一个点没有关卡");
	if (_t == 1) return _m + tr("falta la otra tubería", "the other pipe is missing", "falta o outro cano", "manca l'altro tubo", "缺少另一根水管");
	return "";
}
function sm_falta_todo(_d) {
	for (var _i = 0; _i < array_length(_d.w); _i++)
	{
		var _f = sm_falta(_d.w[_i], _i)
		if (_f != "") return _f;
	}
	return "";
}
function sm_cuenta(_d) {   // niveles que tiene
	var _n = 0
	for (var _i = 0; _i < array_length(_d.w); _i++)
		for (var _k = 0; _k < 28; _k++) if (sm_nivel(_d.w[_i].c[_k]) && is_struct(_d.w[_i].n[_k])) _n++
	return _n;
}
function sm_go(_w) { return variable_struct_exists(_w, "go") ? clamp(floor(real(_w.go)), 0, 1) : 0; }
// Dibujo de un nivel, en el orden de SMM2: 0 punto, 1 agua, 2 desierto, 3 nieve, 4 bosque, 5 casa encantada, 6 torre, 7 barco volador,
// 8 Goomba, 9 Koopa, 10 Planta Piraña, 11 Cheep Cheep, 12 Chomp Cadenas, 13 Hermano Martillo, 14 Pokey y 15 seta venenosa.
// Si no se ha elegido ninguno, el del entorno del nivel
function sm_icono(_n) {
	if (!is_struct(_n)) return 0;
	if (variable_struct_exists(_n, "i")) if (_n.i >= 0) return clamp(_n.i, 0, 15);
	switch (_n.t)
	{
		case 2: return 1;   // (los temas van en el orden de online_theme_index)
		case 3: return 2;
		case 4: return 3;
		case 6: return 4;
		case 7: return 5;
		case 8: return 7;
		case 9: return 6;
	}
	return 0;
}
function sm_ico_f(_i, _t) {   // el mismo dibujo en spr_mw_pz (en la lava y en la nieve cambian algunos)
	if (_t == 5 && _i == 9) return 72;
	if (_t == 5 && _i == 11) return 73;
	if (_t == 2 && _i == 14) return 74;
	return 56 + _i;
}
function sm_nivel_dibuja(_n, _t, _x, _y, _k, _hecho) {
	var _i = sm_icono(_n), _an = current_time div 180, _col = _hecho ? make_colour_rgb(150, 150, 150) : c_white
	if (_i == 0 || !is_struct(_n)) draw_sprite_ext(spr_mw_punto, _hecho ? 1 : (is_struct(_n) ? 0 : 3), _x, _y, _k, _k, 0, c_white, 1)
	else if (_i == 7) draw_sprite_ext(spr_mw_barco, _hecho ? 0 : (current_time div 60) mod 4, _x, _y - 10.35 * _k, _k * 0.85, _k * 0.85, 0, _col, 1)
	else if (_i < 7)
	{
		var _f = [0, 10, 12, 14, 16, 6, 4]
		draw_sprite_ext(spr_mw_lugar, _f[_i] + (_hecho ? 0 : (_an div 2) mod 2), _x, _y - ((_i >= 5) ? 5 * _k : 0), _k, _k, 0, _col, 1)   // (la torre y la mansión, a su altura de SMM2)
	}
	else if (_hecho) draw_sprite_ext(spr_mw_punto, 1, _x, _y, _k, _k, 0, c_white, 1)   // al enemigo ya se le ha vencido
	else
	{
		var _e = _i - 8
		if (_t == 5 && _i == 9) _e = 8
		else if (_t == 5 && _i == 11) _e = 9
		else if (_t == 2 && _i == 14) _e = 10
		// tamaño y altura de cada modelo de SMM2: 0,85 con los pies 2 por debajo del centro; los de pinchos, 0,75 y 3
		var _pie = [0, 4, 4, 0, 0, 4, 1, 0, 4, 0, 1]
		var _g = (_e == 4 || _e == 6 || _e == 10), _ke = _g ? 0.75 : 0.85
		draw_sprite_ext(spr_mw_enemigo, _e * 2 + ((_an div 2) mod 2), _x, _y + ((_g ? 3 : 2) - _pie[_e] * _ke) * _k, _k * _ke, _k * _ke, 0, c_white, 1)
	}
}
function sm_meta_dibuja(_w, _n, _x, _y, _k) {   // el castillo o el barco de Bowser (en blanco si no tiene nivel)
	if (sm_go(_w) == 1)
	{
		var _ke = is_struct(_n) ? 0.85 : 0.7225
		draw_sprite_ext(spr_mw_barco, (is_struct(_n) ? 4 : 8) + (current_time div 60) mod 4, _x, _y - (is_struct(_n) ? 10.35 : 9.85) * _k, _k * _ke, _k * _ke, 0, c_white, 1)
	}
	else
	{
		// Como en SMM2: parpadean las ventanas, ondea la bandera y, en el último mundo, es el de Bowser con la corona dando vueltas
		var _t = floor(current_time * 0.06) mod 120, _c = ((_t >= 5 && _t < 10) || (_t >= 15 && _t < 30)) ? 4 : 0
		draw_sprite_ext(spr_mw_meta, (sm_ultimo(_w) ? 16 : 0) + (is_struct(_n) ? 0 : 8) + _c + ((_t div 10) mod 4), _x, _y, _k, _k, 0, c_white, 1)
	}
}
function sm_ultimo(_w) {   // ¿es el último mundo de su supermundo?
	var _l = [variable_global_exists("sm_edit") ? global.sm_edit : undefined, variable_global_exists("sm_dat") ? global.sm_dat : undefined]
	for (var _i = 0; _i < 2; _i++)
	{
		if (!is_struct(_l[_i])) continue
		var _m = _l[_i].w, _n = array_length(_m)
		for (var _j = 0; _j < _n - 1; _j++) if (_m[_j] == _w) return false;
	}
	return true;
}
// Primer nivel del Guardabot que haya en un supermundo ("" = ninguno): para publicarlo tienen que estar subidos
function sm_local(_d) {
	for (var _i = 0; _i < array_length(_d.w); _i++)
		for (var _k = 0; _k < 28; _k++)
		{
			var _n = _d.w[_i].n[_k]
			if (is_struct(_n) && sm_nivel(_d.w[_i].c[_k])) if (_n.c == "") return _n.n;
		}
	return "";
}
function sm_fondo_celda(_spr, _f, _cx, _cy, _x, _y, _k) {   // el trozo de agua de una casilla (el dibujo se repite)
	var _w = sprite_get_width(_spr), _h = sprite_get_height(_spr), _py = 0
	while (_py < 48)
	{
		var _sy = (((_cy * 48 + _py) mod _h) + _h) mod _h, _th = min(48 - _py, _h - _sy), _px = 0
		while (_px < 48)
		{
			var _sx = (((_cx * 48 + _px) mod _w) + _w) mod _w, _tw = min(48 - _px, _w - _sx)
			draw_sprite_part_ext(_spr, _f, _sx, _sy, _tw, _th, _x + _px * _k, _y + _py * _k, _k, _k, c_white, 1)
			_px += _tw
		}
		_py += _th
	}
}
// Qué trozo de colina toca (sola, izquierda, centro o derecha), según las que tenga pegadas
function sm_trozo(_w, _i) {
	var _x = _i mod SM_W, _a = false, _b = false
	if (_x > 0) _a = (_w.h[_i - 1] == _w.h[_i])
	if (_x < SM_W - 1) _b = (_w.h[_i + 1] == _w.h[_i])
	if (_a && _b) return 2;
	if (_a) return 3;
	return _b ? 1 : 0;
}
// Mapa entero con la casilla (0,0) en _x,_y. _mar: casillas de más alrededor. _est: { abre, hecho } o undefined (editor: los caminos, cerrados)
function sm_dibuja(_w, _x, _y, _k, _mar, _est) {
	static _aguas = [spr_mw_agua_plain, spr_mw_agua_desert, spr_mw_agua_snow, spr_mw_agua_woods, spr_mw_agua_underground, spr_mw_agua_magma, spr_mw_agua_night, spr_mw_agua_athletic]
	static _dx = [0, 1, 0, -1, 1, 1, -1, -1], _dy = [-1, 0, 1, 0, -1, 1, 1, -1]
	var _t = _w.t, _s48 = 48 * _k, _an = current_time div 180, _jug = is_struct(_est)
	var _ag = _aguas[_t], _fa = _an mod sprite_get_number(_ag)
	var _mx = _mar[0], _my = _mar[1]
	for (var _cy = -_my; _cy < SM_H + _my; _cy++)
	for (var _cx = -_mx; _cx < SM_W + _mx; _cx++)
	{
		var _den = (_cx >= 0 && _cy >= 0 && _cx < SM_W && _cy < SM_H)
		var _g = _den ? _w.g[_cy * SM_W + _cx] : "~"
		var _px = _x + _cx * _s48, _py = _y + _cy * _s48
		if (!sm_mar(_g)) { draw_sprite_ext(spr_mw_campo, _t * 48 + 47, _px, _py, _k, _k, 0, c_white, 1); continue }
		var _m = 0
		for (var _d = 0; _d < 8; _d++)
		{
			var _qx = _cx + _dx[_d], _qy = _cy + _dy[_d], _tierra = false
			if (_qx >= 0 && _qy >= 0 && _qx < SM_W && _qy < SM_H) _tierra = !sm_mar(_w.g[_qy * SM_W + _qx])
			if (!_tierra) continue
			if (_d < 4) _m |= (1 << _d)
			else
			{
				var _a = _d - 4, _b = (_d - 3) mod 4   // los dos lados de esa esquina
				if ((_m & (1 << _a)) == 0 && (_m & (1 << _b)) == 0) _m |= (1 << _d)
			}
		}
		sm_fondo_celda(_ag, _fa, _cx, _cy, _px, _py, _k)
		if (_m != 0) draw_sprite_ext(spr_mw_campo, _t * 48 + global.sm_tab[_m], _px, _py, _k, _k, 0, c_white, 1)
	}
	// Colinas y nubes, por encima del terreno
	for (var _i = 0; _i < 28; _i++)
	{
		var _h = _w.h[_i]
		if (_h == 0) continue
		var _px = _x + (_i mod SM_W) * _s48, _py = _y + (_i div SM_W) * _s48, _tr = sm_trozo(_w, _i), _f = _t * 24
		if (_h == 2) _f += (sm_mar(_w.g[_i]) ? 8 : 4) + _tr
		else if (_h == 3) _f += 12 + _tr
		else if (_h == 4) _f += ((sm_mar(_w.g[_i]) && _t < 6) ? 20 : 16) + _tr
		else _f += _tr
		draw_sprite_ext(spr_mw_colina, _f, _px, _py, _k, _k, 0, c_white, 1)
	}
	for (var _i = 0; _i < 28; _i++)
	{
		var _c = _w.c[_i], _h = _w.h[_i], _px = _x + (_i mod SM_W) * _s48, _py = _y + (_i div SM_W) * _s48
		if (_c == "." || _h == 2 || _h == 4) continue
		var _cer = _jug ? !_est.abre[_i] : true
		if (_w.g[_i] == "H") { draw_sprite_ext(spr_mw_puente, _t * 4 + (((_w.m[_i] & 5) != 0) ? 2 : 0) + (_cer ? 1 : 0), _px, _py, _k, _k, 0, c_white, 1); continue }
		if (_h != 0)
		{
			draw_sprite_ext(spr_mw_ruta2, ((_h == 3) ? 256 : _t * 32) + (_cer ? 16 : 0) + (_w.m[_i] & 11), _px, _py, _k, _k, 0, c_white, 1)
			var _ceb = _jug ? !_est.abre[min(_i + SM_W, 27)] : true
			draw_sprite_ext(spr_mw_subida, _t * 4 + ((_h == 3) ? 2 : 0) + ((_cer || _ceb) ? 1 : 0), _px + 24 * _k, _py + 20 * _k, _k, _k, 0, c_white, 1)
			continue
		}
		if (_w.g[_i] == "u" || _w.m[_i] == 0) sm_ruta(_t, _w.m[_i], _cer, false, _px, _py, _k)
		else sm_ruta(_t, _w.m[_i], _cer, true, _px, _py, _k)
	}
	for (var _i = 0; _i < 28; _i++)
	{
		var _c = _w.c[_i]
		var _px = _x + ((_i mod SM_W) * 48 + 24) * _k, _py = _y + ((_i div SM_W) * 48 + 24) * _k
		if (_c == "." || _c == "-")
		{
			if (string_pos(_w.g[_i], "ABC") > 0 && _w.h[_i] == 0) draw_sprite_ext(spr_mw_adorno, (_t * 3 + ord(_w.g[_i]) - ord("A")) * 4 + (_an mod 4), _px, _py, _k, _k, 0, c_white, 1)
			continue
		}
		var _hecho = _jug ? _est.hecho[_i] : false
		switch (_c)
		{
			case "S": draw_sprite_ext(spr_mw_lugar, 22, _px, _py, _k, _k, 0, c_white, 1); break
			case "G":
				if (_hecho) draw_sprite_ext(spr_mw_casa, 6, _px, _py - 12 * _k, _k, _k, 0, c_white, 1)
				else sm_meta_dibuja(_w, _w.n[_i], _px, _py, _k)
				break
			case "P": draw_sprite_ext(spr_mw_lugar, 20, _px, _py - 5 * _k, _k, _k, 0, c_white, 1); break
			case "K": case "L": case "M":
				// creando llevan encima lo que son; jugando todas son la misma seta y, ya usada, queda el punto (MyWorld_Point_kinokohouse_ingame)
				if (!_jug) draw_sprite_ext(spr_mw_casa, ord(_c) - ord("K"), _px, _py - 8 * _k, _k, _k, 0, c_white, 1)
				else if (_hecho) draw_sprite_ext(spr_mw_punto, 1, _px, _py, _k, _k, 0, c_white, 1)
				else draw_sprite_ext(spr_mw_casaj, 0, _px, _py, _k, _k, 0, c_white, 1)
				break
			default:   // un nivel
				sm_nivel_dibuja(_w.n[_i], _t, _px, _py, _k, _hecho)
				break
		}
	}
}
// Un trozo de camino. Las esquinas con sitio en medio se hacen con dos finales (los de spr_mw_ruta con dos lados seguidos son curvas)
function sm_ruta(_t, _m, _cer, _sitio, _x, _y, _k) {
	var _b = _t * 64 + (_cer ? 16 : 0), _esq = (_m == 3 || _m == 6 || _m == 12 || _m == 9)
	if (_esq && _sitio)
	{
		for (var _d = 0; _d < 4; _d++) if ((_m & sm_bit(_d)) != 0) draw_sprite_ext(spr_mw_ruta, _b + sm_bit(_d), _x, _y, _k, _k, 0, c_white, 1)
	}
	else draw_sprite_ext(spr_mw_ruta, _b + _m, _x, _y, _k, _k, 0, c_white, 1)
	if (_sitio) draw_sprite_ext(spr_mw_ruta2, _t * 32 + (_cer ? 16 : 0), _x, _y, _k, _k, 0, c_white, 1)   // el sitio grande del centro
}
// ---- La partida ----
function sm_prog_nuevo(_d) {
	var _h = []
	for (var _i = 0; _i < array_length(_d.w); _i++) array_push(_h, array_create(28, false))
	return { vidas: _d.vidas, w: 0, pos: -1, hecho: _h, fin: false };
}
function sm_prog_vale(_d, _p) {
	if (!is_struct(_p)) return false;
	try { return (array_length(_p.hecho) == array_length(_d.w) && _p.w >= 0 && _p.w < array_length(_d.w) && _p.vidas > 0 && !_p.fin); }
	catch (_e) { return false; }
}
// (la partida de cada supermundo se guarda sola; las de prueba del editor no)
function sm_guardar_partida() {
	if (!is_struct(global.sm_prog)) exit
	if (global.sm_origen != "editor") global.sm_guardado.partidas[$ global.sm_cod] = global.sm_prog
	sm_escribir()
}
function sm_leer_partida(_cod, _d) {
	if (!variable_struct_exists(global.sm_guardado.partidas, _cod)) return undefined;
	var _p = global.sm_guardado.partidas[$ _cod]
	return sm_prog_vale(_d, _p) ? _p : undefined;
}
// Al morir en un nivel: una vida menos. Devuelve si quedan
function sm_perder_vida() {
	global.lives = max(0, global.lives - 1)
	var _p = global.sm_prog
	if (!is_struct(_p)) return (global.lives > 0);
	if (global.lives > 0)
	{
		_p.vidas = global.lives
		sm_guardar_partida()
		return true;
	}
	// Game Over: se vuelve al principio del mundo en el que estabas, con las vidas del comienzo
	_p.vidas = global.sm_dat.vidas
	_p.hecho[_p.w] = array_create(28, false)
	_p.pos = -1
	global.sf_resultado = "gameover"
	sm_guardar_partida()
	return false;
}
function sm_vida_extra(_n) {
	global.lives = min(99, global.lives + _n)
	if (is_struct(global.sm_prog)) global.sm_prog.vidas = global.lives
	sm_guardar_partida()
}
function sm_para_musica() {
	var _l = [snd_mw_plain, snd_mw_desert, snd_mw_snow, snd_mw_woods, snd_mw_underground, snd_mw_magma, snd_mw_night, snd_mw_athletic]
	for (var _i = 0; _i < 8; _i++) snd3dw_stop(_l[_i])
	_l = [snd_mwe_plain, snd_mwe_desert, snd_mwe_snow, snd_mwe_woods, snd_mwe_underground, snd_mwe_magma, snd_mwe_night, snd_mwe_athletic, snd_mwc_mus0, snd_mwc_mus1, snd_mwc_mus2, snd_mwc_giro]
	for (var _i = 0; _i < 12; _i++) snd3dw_stop(_l[_i])
}

// ---- Llegar y marcharse de los Supermundos, con las curvas de SMM2 (Nwk_Title InMyWTitle / OutMyWTitle) ----
// Dibuja algo en una superficie del tamaño de la pantalla (_i: cuál) para poder agrandarlo y desvanecerlo entero
function sm_capa(_i, _fun) {
	if (!variable_global_exists("sm_capas")) global.sm_capas = [-1, -1, -1, -1]
	var _w = surface_get_width(application_surface), _h = surface_get_height(application_surface), _s = global.sm_capas[_i]
	if (surface_exists(_s) && (surface_get_width(_s) != _w || surface_get_height(_s) != _h)) surface_free(_s)
	if (!surface_exists(_s)) { _s = surface_create(_w, _h); global.sm_capas[_i] = _s }
	surface_set_target(_s)
	draw_clear_alpha(c_black, 0)
	camera_apply(view_camera[0])
	gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha)
	_fun()
	gpu_set_blendmode(bm_normal)
	surface_reset_target()
	camera_apply(view_camera[0])
	return _s;
}
function sm_capa_pinta(_s, _k, _a, _ang) {   // alrededor del centro de la pantalla
	if (!surface_exists(_s) || _a <= 0) exit
	var _w = vista_w(), _h = vista_h(), _g = round(255 * _a), _mx = vista_x() + _w / 2, _my = vista_y() + _h / 2
	var _hx = _w * _k / 2, _hy = _h * _k / 2, _co = dcos(_ang), _se = dsin(_ang)
	gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
	draw_surface_ext(_s, _mx - _hx * _co - _hy * _se, _my + _hx * _se - _hy * _co, _w * _k / surface_get_width(_s), _h * _k / surface_get_height(_s), _ang, make_colour_rgb(_g, _g, _g), _a)
	gpu_set_blendmode(bm_normal)
}
// Dibuja con _fun solo dentro de un rectángulo de la pantalla
function recorte(_i, _x, _y, _w, _h, _fun) {
	var _s = sm_capa(_i, _fun), _ex = surface_get_width(_s) / vista_w(), _ey = surface_get_height(_s) / vista_h()
	gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
	draw_surface_part_ext(_s, (_x - vista_x()) * _ex, (_y - vista_y()) * _ey, _w * _ex, _h * _ey, _x, _y, 1 / _ex, 1 / _ey, c_white, 1)
	gpu_set_blendmode(bm_normal)
}
function sm_paso(_entra) {
	if (instance_exists(obj_sm_paso)) exit
	with (instance_create_depth(0, 0, obj_online_mundo.depth - 20, obj_sm_paso)) entra = _entra
}
function sm_curva(_t, _a, _b) { var _u = clamp((_t - _a) / (_b - _a), 0, 1); return _u * _u * (3 - 2 * _u); }
// Lo mismo, pero saliendo deprisa y frenando
function sm_frena(_t, _a, _b) { var _u = 1 - clamp((_t - _a) / (_b - _a), 0, 1); return 1 - _u * _u; }
// Texto encogido si no cabe
function texto_cabe(_x, _y, _t, _an) { var _e = min(1, _an / max(1, string_width(_t))); draw_text_transformed(_x, _y, _t, _e, _e, 0) }
// Cartel de abajo a la derecha del Guardabot y del Mundobot: sube desde abajo con un botecito (InUploadInfo)
function cartel_publicados(_x, _y, _texto, _num, _f) {
	var _d = 0
	if (_f < 5) _d = 17.7 * (1 - max(0, _f) / 5)
	else if (_f < 15) _d = 2.4 * sin(pi * (_f - 5) / 10)
	_y += _d
	draw_sprite(spr_gb_info, 0, _x, _y)
	draw_set_halign(fa_left); draw_set_valign(fa_middle)
	draw_set_colour(c_white); texto_cabe(_x + 23, _y + 5, _texto, 80)
	draw_set_halign(fa_center); draw_set_colour(make_colour_rgb(255, 215, 91)); draw_text(_x + 124, _y + 5, _num)
	draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
}
// La canción de Niveles Mundiales: si ya suena, sigue por donde iba (al parar antes, en la web nunca hay dos a la vez)
function musica_menus() {
	if (snd3dw_playing(snd_super_experto) && !audio_is_paused(snd_super_experto)) exit
	snd3dw_stop(snd_super_experto)
	snd3dw_play(snd_super_experto, 99, true)
}
