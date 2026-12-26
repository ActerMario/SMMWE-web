// Dos zonas por nivel (como la zona principal y la secundaria de SMM2). Solo hay una cargada a la vez:
// la otra va guardada como texto en global.zona_otra. En el archivo son "MAIN" y "SUB1" (el mismo
// formato; "SUB1" antes se guardaba vacía). Cada zona tiene su tema y su tamaño; la apariencia, el
// tiempo y las condiciones son del nivel entero.
// Las tuberías verdes (warp 3) van por parejas con el mismo zona_id, una en cada zona.
// Para cambiar de zona se reinicia la sala y el cargador abre la otra (global.zona_pend).

#macro ZONA_MAX 10   // parejas de tuberías verdes
#macro ZONA_ALTO 1152      // zona vertical nueva (72 bloques)
#macro ZONA_ALTO_MAX 2592  // 12 pantallas

function zona_init() {
	global.zona = 0              // zona cargada: 0 principal, 1 secundaria
	global.zona_otra = ""        // la otra, en JSON ("" si no se ha creado)
	global.zona_txt = ""         // el nivel entero al cambiar de zona en el editor
	global.zona_save = 0         // (global.save_changes de antes del cambio)
	global.zona_negro = 0        // 1 = oscureciendo para cambiar de zona, 2 = en negro hasta salir por la otra tubería
	global.zona_tubo = noone
	global.zona_pend = false     // el siguiente cargador abre global.zona (si no, siempre la principal)
	global.zona_viaje = undefined // jugando: lo que se lleva el jugador por la tubería
	global.zona_carga = 0        // editor: pasos hasta volver a jugar tras cambiar de zona (0 = no)
	global.checkpoint_zona = 0
	global.zona_vertical = 0     // la zona cargada es vertical: una pantalla de ancho y room_height de alto (solo la secundaria)
	global.zona_forma = ""       // la zona secundaria con la otra forma, por si se vuelve a ella (solo en memoria)
	global.zona_preg = false     // la zona 2 se acaba de crear: al llegar se pregunta si es horizontal o vertical
	global.zona_poner = 0        // pareja (zona_id) que falta por colocar a mano en la zona cargada (0 = ninguna)
	global.zona_arriba = false   // al volver a cargarla, la cámara va arriba del todo
	global.zona_tub = 0          // editor: tubería por la que se ha ido a la otra zona con el botón
	global.zona_tub_ir = 0       // y la que hay que enseñar al llegar
}

// --- Guardar ---

function zona_ajuste(_area) { return ds_list_find_value(ds_map_find_value(_area, "AJUSTES"), 0) }
function zona_es_area(_a) {
	if (!swe_351_es_mapa(_a) || !ds_map_exists(_a, "SUELO") || !ds_map_exists(_a, "AJUSTES")) return false
	return ds_list_size(ds_map_find_value(_a, "AJUSTES")) > 0
}

function zona_es_vertical() { return global.zona == 1 && global.zona_vertical == 1 }

// Alto de una zona guardada (un mapa)
function zona_alto_de(_area) {
	var _a = zona_ajuste(_area)
	if (!ds_map_exists(_a, "vertical") || ds_map_find_value(_a, "vertical") != 1 || !ds_map_exists(_a, "alto")) return 432
	return clamp(floor(real(ds_map_find_value(_a, "alto")) / 16) * 16, 432, ZONA_ALTO_MAX)
}

// Al cargar una zona (_map, sus ajustes), después de poner room_width
function zona_medidas(_map) {
	global.zona_vertical = 0
	room_height = 432
	if (global.zona != 1 || !ds_map_exists(_map, "vertical") || ds_map_find_value(_map, "vertical") != 1 || !ds_map_exists(_map, "alto")) exit
	global.zona_vertical = 1
	room_width = 384
	room_height = clamp(floor(real(ds_map_find_value(_map, "alto")) / 16) * 16, 432, ZONA_ALTO_MAX)
}

// Zona nueva, sin nada, a partir de los ajustes de la otra
function zona_vacia(_area, _vertical = false) {
	var _n = json_decode(json_encode(_area))
	var _l = ["SUELO", "DECORACION", "NIVEL", "TUBERIAS", "CANNON", "PLATAFORMAS", "PUERTAS"]
	for (var i = 0; i < array_length(_l); i++) ds_list_clear(ds_map_find_value(_n, _l[i]))
	// Un suelo liso abajo, para empezar
	var _s = ds_map_find_value(_n, "SUELO"), _bloques = 72, _alto = 432
	if (_vertical) { _bloques = 24; _alto = ZONA_ALTO }
	for (var h = 0; h < _bloques; h++)
		for (var v = 0; v < 2; v++)
		{
			var _p = ds_map_create()
			ds_map_add(_p, "x_pos", h * 16)
			ds_map_add(_p, "y_pos", _alto - 32 + v * 16)
			if (v == 0) ds_map_add(_p, "index", 21); else ds_map_add(_p, "index", 47)
			ds_list_add(_s, _p)
			ds_list_mark_as_map(_s, ds_list_size(_s) - 1)
		}
	var _a = zona_ajuste(_n)
	ds_map_replace(_a, "entorno", "underground")
	ds_map_replace(_a, "modo_noche", 0)
	ds_map_replace(_a, "autoavance", 0)
	ds_map_replace(_a, "meteorites", 0)
	ds_map_replace(_a, "size", 1152)
	ds_map_replace(_a, "ground2", 400)
	ds_map_replace(_a, "ground3_x", 992)
	ds_map_replace(_a, "ground3_y", 400)
	if (ds_map_exists(_a, "vertical")) ds_map_delete(_a, "vertical")
	if (ds_map_exists(_a, "alto")) ds_map_delete(_a, "alto")
	if (_vertical)
	{
		ds_map_replace(_a, "size", 384)
		ds_map_add(_a, "vertical", 1)
		ds_map_add(_a, "alto", _alto)
	}
	ds_map_replace(_a, "water_level", _alto - 16)
	ds_map_replace(_a, "water_level_limit", _alto - 16)
	return _n
}

// ¿Hay algo de la zona (un mapa) en el rectángulo de 32x32 de una tubería?
function zona_ocupado(_area, _x, _y) {
	var _l = ["SUELO", "NIVEL", "TUBERIAS", "CANNON", "PLATAFORMAS", "PUERTAS"]
	for (var i = 0; i < array_length(_l); i++)
	{
		var _s = ds_map_find_value(_area, _l[i])
		for (var j = 0; j < ds_list_size(_s); j++)
		{
			var _o = ds_list_find_value(_s, j), _w = 16, _h = 16
			var _ox = ds_map_find_value(_o, "x_pos"), _oy = ds_map_find_value(_o, "y_pos")
			if (_l[i] == "TUBERIAS") { _w = 32 * ds_map_find_value(_o, "xscale"); _h = 32 * ds_map_find_value(_o, "yscale") }
			if (_l[i] == "PLATAFORMAS") { _w = 16 * max(1, ds_map_find_value(_o, "width")); _h = 16 * max(1, ds_map_find_value(_o, "height")) }
			if (_ox < _x + 32 && _ox + _w > _x && _oy < _y + 32 && _oy + _h > _y) return true
		}
	}
	return false
}
// Hueco para una tubería: en esa columna (de abajo arriba) o, si no, en las de la derecha y la izquierda
function zona_hueco(_area, _x) {
	var _tam = ds_map_find_value(zona_ajuste(_area), "size"), _abajo = zona_alto_de(_area) - 64
	for (var d = 0; d < 12; d++)
		for (var s = -1; s <= 1; s += 2)
		{
			var _px = _x - s * d * 32
			if (_px < 0 || _px > _tam - 32) continue
			for (var _y = _abajo; _y >= 96; _y -= 16) if (!zona_ocupado(_area, _px, _y)) return [_px, _y]
		}
	return [_x, _abajo]
}

// La apariencia es de todo el nivel: si ha cambiado, los sprites guardados de la otra zona se pasan a la nueva
function zona_reestilo(_area, _ap) {
	var _pre = ["SMB_", "SMB3_", "", "NSMBU_"], _l = ["DECORACION", "PLATAFORMAS"]
	for (var i = 0; i < 2; i++)
	{
		var _s = ds_map_find_value(_area, _l[i])
		for (var j = 0; j < ds_list_size(_s); j++)
		{
			var _o = ds_list_find_value(_s, j), _n = string(ds_map_find_value(_o, "sprite"))
			if (string_pos("s3dw_", _n) == 1) _n = string_delete(_n, 1, 5)
			else if (string_pos("snw_", _n) == 1) _n = string_delete(_n, 1, 4)
			if (string_pos("spr_", _n) != 1) continue
			_n = string_delete(_n, 1, 4)
			for (var k = 0; k < 4; k++) if (_pre[k] != "" && string_pos(_pre[k], _n) == 1) { _n = string_delete(_n, 1, string_length(_pre[k])); break }
			_n = "spr_" + _pre[_ap] + _n
			if (asset_get_index(_n) >= 0) ds_map_replace(_o, "sprite", _n)
		}
	}
}

// Pone en la zona _otra las parejas de las tuberías verdes de _act, y le quita las que sobran
function zona_parejas(_act, _otra) {
	var _ta = ds_map_find_value(_act, "TUBERIAS"), _t, _u, i, j, _esta
	var _to = ds_map_find_value(_otra, "TUBERIAS")
	// Las que ya no están en esta zona, fuera también de la otra
	for (j = ds_list_size(_to) - 1; j >= 0; j--)
	{
		_u = ds_list_find_value(_to, j)
		if (ds_map_find_value(_u, "warp") != 3) continue
		if (ds_map_find_value(_u, "zona_id") == global.zona_poner) continue   // (su pareja se está colocando)
		_esta = false
		for (i = 0; i < ds_list_size(_ta); i++)
		{
			_t = ds_list_find_value(_ta, i)
			if (ds_map_find_value(_t, "warp") == 3 && ds_map_find_value(_t, "zona_id") == ds_map_find_value(_u, "zona_id")) _esta = true
		}
		if (!_esta) ds_list_delete(_to, j)
	}
	// Las nuevas de esta zona: su pareja en la otra, en el mismo sitio (o en el hueco más cercano) y hacia arriba
	var _tam = ds_map_find_value(zona_ajuste(_otra), "size")
	if (_tam <= 384) _tam = 320   // en la vertical, que no salga debajo de la barra
	for (i = 0; i < ds_list_size(_ta); i++)
	{
		_t = ds_list_find_value(_ta, i)
		if (ds_map_find_value(_t, "warp") != 3) continue
		if (ds_map_find_value(_t, "zona_id") == global.zona_poner) continue   // (se coloca a mano)
		_esta = false
		for (j = 0; j < ds_list_size(_to); j++)
		{
			_u = ds_list_find_value(_to, j)
			if (ds_map_find_value(_u, "warp") == 3 && ds_map_find_value(_t, "zona_id") == ds_map_find_value(_u, "zona_id")) _esta = true
		}
		if (_esta) continue
		_u = json_decode(json_encode(_t))
		var _h = zona_hueco(_otra, clamp(ds_map_find_value(_t, "x_pos"), 32, _tam - 64))
		ds_map_replace(_u, "x_pos", _h[0])
		ds_map_replace(_u, "y_pos", _h[1])
		ds_map_replace(_u, "mask", 0)
		if (ds_map_exists(_u, "enemigo")) ds_map_delete(_u, "enemigo")
		ds_map_replace(_u, "size", 0)
		ds_map_replace(_u, "rotacion", 0)
		ds_map_replace(_u, "direct_t", 0)
		ds_map_replace(_u, "scalex", 1)
		ds_map_replace(_u, "xscale", 1)
		ds_map_replace(_u, "yscale", 1)
		ds_list_add(_to, _u)
		ds_list_mark_as_map(_to, ds_list_size(_to) - 1)
	}
}

// Junta la zona cargada (_act, un mapa) con la otra y pone de acuerdo sus tuberías verdes
function zona_mundo(_act) {
	var _otra = -1
	if (global.zona_otra != "")
	{
		_otra = json_decode(global.zona_otra)
		if (!zona_es_area(_otra)) _otra = -1
	}
	var _ta = ds_map_find_value(_act, "TUBERIAS"), _t, i
	if (_otra == -1)
		for (i = 0; i < ds_list_size(_ta); i++)
		{
			_t = ds_list_find_value(_ta, i)
			if (ds_map_find_value(_t, "warp") == 3) { _otra = zona_vacia(_act); break }
		}
	if (_otra != -1)
	{
		zona_parejas(_act, _otra)
		// Lo que es del nivel entero
		var _aa = zona_ajuste(_act), _ao = zona_ajuste(_otra)
		if (ds_map_find_value(_aa, "apariencia") != ds_map_find_value(_ao, "apariencia")) zona_reestilo(_otra, ds_map_find_value(_aa, "apariencia"))
		var _k = ["user", "etiqueta1", "etiqueta2", "apariencia", "estilo_3dw", "cronometro", "condiciones", "condiciones_type", "condiciones_object", "condiciones_count", "description", "date", "time"]
		for (i = 0; i < array_length(_k); i++)
			if (ds_map_exists(_aa, _k[i])) ds_map_replace(_ao, _k[i], ds_map_find_value(_aa, _k[i]))
		global.zona_otra = json_encode(_otra)
	}
	else
	{
		_otra = ds_map_create()
		ds_map_add_list(_otra, "AJUSTES", ds_list_create())
	}
	var _m = ds_map_create()
	if (global.zona == 0)
	{
		ds_map_add_map(_m, "MAIN", _act)
		ds_map_add_map(_m, "SUB1", _otra)
	}
	else
	{
		ds_map_add_map(_m, "MAIN", _otra)
		ds_map_add_map(_m, "SUB1", _act)
	}
	return _m
}

// --- Cargar ---

// El nivel que toca abrir en el editor: al cambiar de zona, el que se acaba de guardar en memoria
function zona_leer(_archivo) {
	if (global.zona_pend) return json_decode(base64_decode(string_copy(global.zona_txt, 1, string_length(global.zona_txt) - 40)))
	return LoadJSONFromFile(_archivo)
}

// Mapa de la zona que toca abrir de un nivel recién leído; apunta la otra en global.zona_otra
function zona_elegir(_mundos) {
	if (!global.zona_pend)
	{
		global.zona = 0
		global.zona_poner = 0
		global.zona_preg = false
		global.zona_viaje = undefined
		// Al morir se vuelve a la zona de la bandera
		if (room == rm_guardabot_play && global.checkpointroom == room) global.zona = global.checkpoint_zona
	}
	global.zona_pend = false
	var _main = ds_map_find_value(_mundos, "MAIN"), _sub = -1
	if (ds_map_exists(_mundos, "SUB1"))
	{
		_sub = ds_map_find_value(_mundos, "SUB1")
		if (!zona_es_area(_sub)) _sub = -1
	}
	if (global.zona == 1)
	{
		if (_sub == -1) _sub = zona_vacia(_main)
		global.zona_otra = json_encode(_main)
		return _sub
	}
	global.zona_otra = ""
	if (_sub != -1) global.zona_otra = json_encode(_sub)
	return _main
}

// La zona secundaria no tiene salida ni meta: su suelo se va fuera del nivel. Editando queda el tirador
// de la meta en el borde derecho, para cambiar lo que mide la zona
function zona_suelos(_jugar) {
	if (global.zona == 0) exit
	with (obj_ground2)
	{
		alarm[1] = -1
		x = -600
		y = 400
		size_y = 2
	}
	with (obj_ground3)
	{
		alarm[1] = -1
		size_y = 2
		y = 400
		x = room_width + 400
		if (!_jugar)
		{
			size_y = 1
			y = 208
			x = room_width - 16
			if (zona_es_vertical()) x = room_width + 400   // (el alto se cambia con la G de la barra)
		}
	}
}

// --- Editor ---

function zona_guardar_tmp() {
	ed_activar()
	global.zona_txt = nivel_serializar()
	global.zona_save = global.save_changes
}

// La barra de cartas se queda como estaba al cambiar de zona
function zona_cartas(_guardar) {
	if (_guardar)
	{
		global.zona_barra = []
		with (obj_card_item) array_push(global.zona_barra, [x_pos, obj, value, obj_draw, bg_color])
		exit
	}
	if (!variable_global_exists("zona_barra")) exit
	for (var i = 0; i < array_length(global.zona_barra); i++)
	{
		var _c = global.zona_barra[i]
		with (obj_card_item) if (x_pos == _c[0])
		{
			obj = _c[1]
			value = _c[2]
			obj_draw = _c[3]
			bg_color = _c[4]
		}
	}
	global.zona_barra = []
	// Los dibujos que cambian con el tema (suelo, ladrillos...), los de esta zona
	with (instance_create(0, 0, obj_load_level))
	{
		event_user(2)
		instance_destroy()
	}
}

// Botón del editor: pasa a la otra zona
function zona_cambiar() {
	if (global.ed_red)
	{
		scr_toast(1, tr("Las zonas no se pueden usar editando en red", "Areas can't be used while editing online", "As zonas não funcionam ao editar em rede", "Le zone non si possono usare modificando in rete", "联机编辑时不能使用区域"))
		exit
	}
	if (obj_levelmanager.editor != 1) exit
	zona_guardar_tmp()
	zona_cartas(true)
	snd3dw_play(snd_seleccion_entorno1, 0, false)
	snd3dw_stop(obj_creator_jugar_editar.music_editor)
	global.zona = 1 - global.zona
	global.zona_pend = true
	room_restart()
}

// --- Zona vertical ---

// El nivel guardado en memoria al cambiar de zona, y de vuelta
function zona_txt_leer() { return json_decode(base64_decode(string_copy(global.zona_txt, 1, string_length(global.zona_txt) - 40))) }
function zona_txt_poner(_m) { global.zona_txt = base64_encode(json_encode(_m)) + string_repeat("0", 40) }
function zona_recargar() {
	zona_cartas(true)
	snd3dw_stop(obj_creator_jugar_editar.music_editor)
	global.zona_pend = true
	room_restart()
}

// La flecha de la barra: la zona secundaria pasa de horizontal a vertical o al revés. Cada forma tiene su
// contenido; la que no se ve queda en global.zona_forma mientras no se cierre el nivel
function zona_girar() {
	if (obj_levelmanager.editor != 1) exit
	if (global.zona != 1 || global.ed_red)
	{
		snd3dw_play(snd_wrong, 0, false)
		scr_toast(0, tr("Solo la zona 2 puede ser vertical", "Only area 2 can be vertical", "Só a zona 2 pode ser vertical", "Solo la zona 2 può essere verticale", "只有区域2可以设为纵向"))
		exit
	}
	zona_guardar_tmp()
	var _m = zona_txt_leer()
	var _main = ds_map_find_value(_m, "MAIN"), _vieja = ds_map_find_value(_m, "SUB1"), _nueva = -1
	var _txt = json_encode(_vieja)
	if (global.zona_forma != "")
	{
		_nueva = json_decode(global.zona_forma)
		if (!zona_es_area(_nueva)) _nueva = -1
	}
	if (_nueva == -1) _nueva = zona_vacia(_vieja, global.zona_vertical == 0)
	var _av = zona_ajuste(_vieja), _an = zona_ajuste(_nueva)
	if (ds_map_find_value(_av, "apariencia") != ds_map_find_value(_an, "apariencia")) zona_reestilo(_nueva, ds_map_find_value(_av, "apariencia"))
	var _k = ["entorno", "modo_noche", "apariencia", "estilo_3dw"]
	for (var i = 0; i < array_length(_k); i++)
		if (ds_map_exists(_av, _k[i])) ds_map_replace(_an, _k[i], ds_map_find_value(_av, _k[i]))
	zona_parejas(_main, _nueva)
	global.zona_forma = _txt
	var _n = ds_map_create()
	ds_map_add_map(_n, "MAIN", _main)
	ds_map_add_map(_n, "SUB1", _nueva)
	zona_txt_poner(_n)
	global.zona_tub_ir = global.zona_tub
	snd3dw_play(snd_seleccion_entorno1, 0, false)
	zona_recargar()
}

// Cambia el alto de la zona vertical. Las medidas van desde arriba, así que al crecer hay que bajarlo todo; no
// se puede encoger más allá de lo que haya más arriba
function zona_alto(_h) {
	if (!zona_es_vertical() || obj_levelmanager.editor != 1) exit
	zona_guardar_tmp()
	var _m = zona_txt_leer()
	var _z = ds_map_find_value(_m, "SUB1"), _a = zona_ajuste(_z)
	var _d = clamp(round(_h / 16) * 16, 432, ZONA_ALTO_MAX) - room_height
	var _l = ["SUELO", "DECORACION", "NIVEL", "TUBERIAS", "CANNON", "PLATAFORMAS", "PUERTAS"], _c = ["y_pos", "t_y_pos", "door_y"]
	for (var _vez = 0; _vez < 2; _vez++)   // primero se mira cuánto se puede y luego se mueve
		for (var i = 0; i < array_length(_l); i++)
		{
			var _s = ds_map_find_value(_z, _l[i])
			for (var j = 0; j < ds_list_size(_s); j++)
			{
				var _o = ds_list_find_value(_s, j)
				for (var k = 0; k < 3; k++)
				{
					if (!ds_map_exists(_o, _c[k])) continue
					var _y = ds_map_find_value(_o, _c[k])
					if (!is_real(_y)) continue
					if (_vez == 1) ds_map_replace(_o, _c[k], _y + _d)
					else if (k == 0 && _y >= 0) _d = max(_d, -floor(_y / 16) * 16)
				}
			}
		}
	if (_d == 0) exit
	ds_map_replace(_a, "alto", room_height + _d)
	ds_map_replace(_a, "water_level", ds_map_find_value(_a, "water_level") + _d)
	ds_map_replace(_a, "water_level_limit", ds_map_find_value(_a, "water_level_limit") + _d)
	zona_txt_poner(_m)
	global.zona_arriba = true
	zona_recargar()
}

// Número libre para otra pareja de tuberías verdes (-1 si ya hay ZONA_MAX)
function zona_id_libre() {
	instance_activate_object(obj_tuberia_res)
	for (var n = 1; n <= ZONA_MAX; n++)
	{
		var _libre = true
		with (obj_tuberia_res) if (warp == 3 && zona_id == n) _libre = false
		if (_libre) return n
	}
	return -1
}

// Tubería para ir a la otra zona con el botón: la verde más cercana al inicio del nivel o, si no hay
// ninguna, la normal más cercana (noone si tampoco hay)
function zona_tubo_inicio() {
	instance_activate_object(obj_tuberia_res)
	var _t = noone, _n = noone
	with (obj_tuberia_res)
	{
		if (warp == 3 && (_t == noone || x < _t.x)) _t = id
		if (warp == 0 && (_n == noone || x < _n.x)) _n = id
	}
	if (_t == noone) _t = _n
	return _t
}

// El botón de la barra: a la otra zona por esa tubería (si era normal, se hace verde)
function zona_boton() {
	global.zona_tub_ir = 0
	if (global.zona == 0 && !global.ed_red)
	{
		var _t = zona_tubo_inicio()
		if (_t == noone)
		{
			zona_pedir_tubo()
			exit
		}
		if (_t.warp == 0)
		{
			with (_t) zona_tuberia_verde()   // (y va sola a la otra zona)
			exit
		}
		if (global.zona_otra == "")
		{
			zona_ir_tubo(_t, 1)
			exit
		}
		global.zona_tub = _t.zona_id
	}
	global.zona_tub_ir = global.zona_tub
	zona_cambiar()
}

// Sin ninguna tubería, el botón te la da para que la coloques: se cierra la barra, la tubería verde sigue al
// cursor y, al ponerla, se va a la otra zona. Se deja con el botón derecho o eligiendo otra cosa.
function zona_pedir_tubo() {
	pide = 1
	pide_antes = global.select_resource
	pide_carta = noone
	with (obj_card_item)
	{
		if (active == 1) other.pide_carta = id
		active = 0
	}
	global.select_resource = obj_tuberia_res
	global.carro_abierto = false
	clic_fuera = true   // (este mismo clic no la coloca)
	mueve = 2
	mueve_t = 0
	effect_hover = 0
	snd3dw_play(snd_select_tile, 0, false)
}

// Vuelve lo que estaba elegido antes
function zona_pedir_fin() {
	pide = 0
	if (global.select_resource != obj_tuberia_res) exit
	global.select_resource = pide_antes
	if (pide_carta != noone && instance_exists(pide_carta)) pide_carta.active = 1
}

// La tubería recién puesta (obj_cursor, Other_11)
function zona_pedir_puesta(_tubo) {
	if (!instance_exists(obj_zona_boton) || _tubo.object_index != obj_tuberia_res) exit
	if (obj_zona_boton.pide == 1)
	{
		with (obj_zona_boton) zona_pedir_fin()
		with (_tubo) zona_tuberia_verde()
		exit
	}
	if (obj_zona_boton.pide != 4) exit
	// La pareja, en la otra zona: ya están unidas
	_tubo.warp = 3
	_tubo.zona_id = global.zona_poner
	global.zona_poner = 0
	with (obj_zona_boton)
	{
		pide = 0
		revisa = 2
		clic_fuera = true
	}
	global.select_resource = obj_resource_empty
	zona_paneles(2)
	snd3dw_stop(scr_snd_pipes())
	snd3dw_play(scr_snd_pipes(), 0, false)
}

// Paneles del editor: 1 = se esconden, 2 = vuelven (obj_cursor, Step_1)
function zona_paneles(_n) {
	with (obj_cursor)
	{
		cont_panel_left = _n
		cont_panel_right = _n
		cont_panel_top = _n
		cont_panel_creator = _n
	}
}

// (self = obj_zona_boton) Recién llegado por una tubería nueva: se coloca su pareja, como en SMM2
function zona_poner_empezar() {
	pide = 4
	global.zona_tub_ir = 0
	global.carro_abierto = true
	with (obj_card_item) active = 0
	zona_paneles(1)
}

// (self = obj_zona_boton) Dentro de _pasos, a la otra zona por esa tubería, recién hecha verde
function zona_ir_tubo(_tubo, _pasos) {
	pide = 2
	pide_t = _pasos
	pide_tubo = _tubo
	pide_nueva = (global.zona == 0 && global.zona_otra == "")
}

function zona_ir_ya() {
	pide = 0
	global.zona_tub = pide_tubo.zona_id
	global.zona_poner = global.zona_tub   // (al llegar se coloca su pareja: zona_poner_empezar)
	global.carro_abierto = true
	if (pide_nueva)
	{
		global.zona_preg = true
		global.zona_forma = ""
	}
	zona_cambiar()
}

// Al llegar a la zona 2 recién creada, como en SMM2, se elige si es horizontal o vertical (ventana en obj_ventana_verificar)
function zona_preguntar() {
	pide = 3
	with (instance_create_depth(0, 0, -1000, obj_ventana_verificar))
	{
		orienta = true
		texto = tr("Elige la orientación de la zona 2.\n(Si la cambias después, se quitará\ntodo lo que haya en la zona 2.)",
			"Choose an orientation for the sub-area.\n(Changing the orientation later will remove\nall course elements from the sub-area.)",
			"Escolha a orientação da zona 2.\n(Se mudar depois, será apagado\ntudo o que houver na zona 2.)",
			"Scegli l'orientamento della zona 2.\n(Se lo cambi dopo, verrà tolto\ntutto ciò che c'è nella zona 2.)",
			"请选择区域2的方向。\n（之后更改方向会清除\n区域2中的所有内容。）")
	}
	snd3dw_play(snd_open_windows, 0, false)
}

// (self = la ventana) 1 = horizontal, como ya está; 2 = vertical: se vuelve a cargar con esa forma. Después, a colocar la tubería
function zona_orienta_paso() {
	var _c = view_get_camera(0)
	var _mx = mouse_x - camera_get_view_x(_c), _my = mouse_y - camera_get_view_y(_c)
	hover = -2
	if (_my >= 142 && _my < 164 && _mx >= 71 && _mx < 183) hover = 1
	else if (_my >= 142 && _my < 164 && _mx >= 201 && _mx < 313) hover = 2
	if (hover != hover_antes && hover != -2)
	{
		snd3dw_stop(snd_paloma_move)
		snd3dw_play(snd_paloma_move, 0, false)
	}
	hover_antes = hover
	var _clic = mouse_check_button_pressed(mb_left)
	if (!_clic || hover < 1) exit
	snd3dw_play(snd_aceptar, 0, false)
	global.zona_preg = false
	if (hover == 2) zona_girar()
	else with (obj_zona_boton)
	{
		clic_fuera = true
		zona_poner_empezar()
	}
	instance_destroy()
}

// La ventana, como la de SMM2: el texto y los dos botones amarillos con su flecha
function zona_orienta_dibujar(_vx, _vy) {
	var _oscuro = make_colour_rgb(89, 15, 16), _amarillo = make_colour_rgb(255, 204, 5)
	draw_set_alpha(0.5)
	draw_set_color(c_black)
	draw_rectangle(_vx, _vy, _vx + 384, _vy + 216, false)
	draw_set_alpha(1)
	draw_set_color(c_white)
	draw_rectangle(_vx + 47, _vy + 38, _vx + 336, _vy + 177, false)
	draw_set_color(make_colour_rgb(249, 195, 0))
	draw_rectangle(_vx + 47, _vy + 38, _vx + 336, _vy + 47, false)
	draw_set_font(global.font_google)
	draw_set_halign(fa_center)
	draw_set_valign(fa_middle)
	draw_set_color(_oscuro)
	draw_text_ext(_vx + 192, _vy + 94, texto, 14, 280)
	for (var i = 0; i < 2; i++)
	{
		var _x = _vx + 71 + i * 130, _y = _vy + 142
		draw_sprite(spr_bt_parent, 0, _x, _y)
		// La flecha amarilla en su caja marrón
		draw_set_color(_oscuro)
		if (i == 0) draw_rectangle(_x + 5, _y + 5, _x + 22, _y + 16, false)
		else draw_rectangle(_x + 8, _y + 2, _x + 19, _y + 19, false)
		draw_set_color(_amarillo)
		for (var k = 0; k < 4; k++)
		{
			if (i == 0) draw_rectangle(_x + 15 + k, _y + 7 + k, _x + 15 + k, _y + 14 - k, false)
			else draw_rectangle(_x + 10 + k, _y + 9 - k, _x + 17 - k, _y + 9 - k, false)
		}
		if (i == 0) draw_rectangle(_x + 8, _y + 10, _x + 14, _y + 11, false)
		else draw_rectangle(_x + 13, _y + 10, _x + 14, _y + 16, false)
		draw_set_color(_oscuro)
		var _t = tr("Horizontal", "Horizontal", "Horizontal", "Orizzontale", "横向")
		if (i == 1) _t = tr("Vertical", "Vertical", "Vertical", "Verticale", "纵向")
		draw_text(_x + 66, _y + 11, _t)
	}
	if (hover >= 1)
	{
		anim += 0.3
		carro_esquinas(_vx + 71 + (hover - 1) * 130, _vy + 142, 112, 21)
	}
}

function zona_pedir_paso() {
	if (pide == 0) exit
	if (pide == 4)   // colocando la pareja: no se puede dejar, y si se juega sigue al volver
	{
		if (obj_levelmanager.editor != 1 || instance_exists(obj_ventana)) exit
		global.select_resource = obj_tuberia_res
		if (obj_cursor.cont_panel_left == 0 && obj_cursor.anim_left == 0) zona_paneles(1)
		exit
	}
	if (obj_levelmanager.editor != 1)
	{
		if (pide == 1) zona_pedir_fin()
		pide = 0
		exit
	}
	if (pide == 1)
	{
		if (global.select_resource != obj_tuberia_res || global.cursor != 0) zona_pedir_fin()
		exit
	}
	if (pide == 3) exit   // (eligiendo la orientación)
	if (instance_exists(obj_ventana))   // la ventana de la tubería, si sigue abierta, se cierra
	{
		with (obj_ventana) if (can_anim == 0) can_anim2 = 1
		exit
	}
	if (!instance_exists(pide_tubo) || pide_tubo.warp != 3)
	{
		pide = 0
		exit
	}
	if (pide_tubo.drag == 1) exit
	pide_t--
	if (pide_t > 0) exit
	zona_ir_ya()
}

// La tubería que se va a colocar, en la casilla del cursor; en rojo donde no cabe
function zona_pedir_dibujar() {
	if (pide != 1 && pide != 4) exit
	if (obj_levelmanager.editor != 1) exit
	if (clic_fuera || global.cursor != 0 || obj_cursor.dont_move == 1 || obj_editormanager.zoom != 0 || obj_editormanager.expand_open != 0) exit
	var _spr = spr_SMB_pipes
	if (global.apariencia == 1)
	{
		_spr = spr_SMB3_pipes
		if (global.bg_level == "castle" || global.bg_level == "ghost" || global.bg_level == "underground" || global.modo_noche == 1) _spr = spr_SMB3_pipes_night
	}
	else if (global.apariencia == 2) _spr = spr_pipes
	else if (global.apariencia == 3) _spr = spr_NSMBU_pipes
	var _x = floor(mouse_x / 16) * 16, _y = floor(mouse_y / 16) * 16, _col = c_white
	if (collision_rectangle(_x, _y, _x + 31, _y + 31, obj_parent_resource, false, true) || collision_rectangle(_x, _y, _x + 31, _y + 31, obj_groundparent, false, true)) _col = c_red
	draw_sprite_ext(_spr, global.tuberia, _x + 16, _y + 16, 1, 1, 0, _col, 0.7)
	draw_sprite_ext(spr_zona_verde, 0, _x + 16, _y + 16, 1, 1, 0, _col, 0.8)
}

// El aviso de abajo, hasta que se coloca
function zona_pedir_aviso() {
	if (obj_levelmanager.editor != 1) { cartel_t = 0; exit }
	if (cartel_t > 0)
	{
		cartel_t--
		if (cartel_t < 580 && mouse_check_button_pressed(mb_left)) cartel_t = 0   // (se quita solo o al pulsar en cualquier sitio)
	}
	var _ayuda = (pide == 0 && cartel_t > 0)
	if (pide != 1 && pide != 4 && !_ayuda) exit
	var _c = view_get_camera(0), _x = camera_get_view_x(_c) + 192, _y = camera_get_view_y(_c) + 163
	var _t = tr("Coloca una tubería para unir las dos zonas.", "Place a Warp Pipe to link the main and sub-areas.", "Coloque um cano para ligar as duas zonas.", "Metti un tubo per unire le due zone.", "放置水管来连接两个区域。")
	if (_ayuda) _t = cartel
	draw_set_font(global.font_google)
	var _w = string_width(_t) / 2 + 8
	var _mas = _ayuda ? 12 : 0   // (la ayuda lleva dos líneas)
	_y -= _mas
	if (carro_v()) _x -= 10   // (la barra vertical, a la derecha)
	_x = round(_x)
	_w = round(_w)
	draw_set_alpha(0.92)
	draw_set_color(make_colour_rgb(46, 44, 62))
	draw_rectangle(_x - _w, _y + 1, _x + _w, _y + 22 + _mas, false)
	draw_rectangle(_x - _w + 1, _y, _x + _w - 1, _y, false)
	draw_rectangle(_x - _w + 1, _y + 23 + _mas, _x + _w - 1, _y + 23 + _mas, false)
	draw_set_alpha(1)
	draw_set_color(c_white)
	draw_set_halign(fa_center)
	draw_set_valign(fa_middle)
	if (_ayuda) draw_text_ext(_x, _y + 18, _t, 13, 400)
	else draw_text(_x, _y + 12, _t)
	draw_set_halign(fa_left)
	draw_set_valign(fa_top)
}

// Al llegar, la cámara va a la pareja de esa tubería
function zona_boton_llegar() {
	var _alto = zona_es_vertical()
	if (_alto)
	{
		// En la vertical se empieza abajo, con Mario en el suelo
		with (obj_mario_editor) if (y < room_height - 216)
		{
			x = 72
			y = room_height - 48
			x_draw = x
			y_draw = y
		}
		carro_camara(0, global.zona_arriba ? 0 : room_height)
	}
	if (global.zona_arriba)
	{
		global.zona_arriba = false
		global.zona_tub_ir = 0
	}
	if (global.zona_poner > 0)
	{
		global.zona_tub_ir = 0
		if (global.zona_preg) zona_preguntar(); else zona_poner_empezar()
		exit
	}
	if (global.zona_tub_ir <= 0) exit
	var _n = global.zona_tub_ir, _t = noone
	global.zona_tub_ir = 0
	instance_activate_object(obj_tuberia_res)
	with (obj_tuberia_res) if (warp == 3 && zona_id == _n) _t = id
	if (_t != noone) carro_camara(_t.x + 16 - 192, _t.y + 16 - 108)
}

// ¿Hay alguna tubería verde en esta zona? (las que quedan lejos de la cámara están desactivadas)
function zona_hay_verde() {
	instance_activate_object(obj_tuberia_res)
	var _hay = false
	with (obj_tuberia_res) if (warp == 3) _hay = true
	return _hay
}

// (self = obj_tuberia_res) botón verde de la ventana: pone o quita la tubería a la otra zona
function zona_tuberia_verde() {
	if (warp == 3)
	{
		warp = 0
		zona_id = 0
		with (obj_zona_boton) revisa = 2
		snd3dw_play(snd_cambio_objecto, 0, false)
		exit
	}
	if (warp != 0) exit
	if (global.ed_red)
	{
		scr_toast(1, tr("Las zonas no se pueden usar editando en red", "Areas can't be used while editing online", "As zonas não funcionam ao editar em rede", "Le zone non si possono usare modificando in rete", "联机编辑时不能使用区域"))
		exit
	}
	var _n = zona_id_libre()
	if (_n < 0)
	{
		scr_toast(1, tr("Ya hay 10 tuberías a la otra zona", "There are already 10 pipes to the other area", "Já há 10 canos para a outra zona", "Ci sono già 10 tubi verso l'altra zona", "通往另一区域的水管已有10个"))
		exit
	}
	zona_id = _n
	warp = 3
	with (obj_zona_boton) revisa = 2
	enemigo = ""
	plant = 0
	snd3dw_stop(scr_snd_pipes())
	snd3dw_play(scr_snd_pipes(), 0, false)
	with (obj_zona_boton) zona_ir_tubo(other.id, 30)   // y se va a la otra zona, como en SMM2
}

// (self = obj_tuberia_res) icono azul (otra parte de esta zona) o verde (la otra zona) en el centro
function zona_icono() {
	if (warp == 0 && !camino) exit
	var _f = 0
	if (warp == 3) _f = 1
	var _w = 32, _h = 32
	if (direct_t == 0 || direct_t == 2) _h += size * 16; else _w += size * 16
	var _s = (_f == 1) ? spr_zona_verde : spr_zona_azul
	if (warp == 0) _s = spr_zona_rojo   // camino de bloques (scr_tuberia_enemigos)
	draw_sprite_ext(_s, 0, x_draw + _w / 2, y_draw + _h / 2, 1, 1, 0, c_white, m_alpha)
}

// --- Jugar ---

// Lo que va con el jugador (Yoshi, bota, lo que lleva en la mano, llaves, estrella...) pasa a la otra
// sala tal cual: persistente durante el cambio
function zona_pasajeros(_ir, _px, _py) {
	var _l = [obj_yoshi_red, obj_yoshi_blue, obj_yoshi2, obj_kuriboshoe, obj_kuriboshoe2, obj_kuribo_drybones, obj_key_fallow, obj_invincibility, obj_cap_mario, obj_helmet, obj_brickhelmet, obj_holdparent, obj_enemyparent_held]
	for (var i = 0; i < array_length(_l); i++)
	{
		if (_ir)
		{
			if (i < 6 && global.yoshi == 0) continue
			with (_l[i])
			{
				if (i < 6 && point_distance(x, y, _px, _py) > 64) continue
				if ((i == 9 || i == 10) && !zona_casco_puesto()) continue
				if (i >= 11 && (!variable_instance_exists(id, "held") || held != 1)) continue
				zona_va = true
				persistent = true
			}
		}
		else with (_l[i]) if (variable_instance_exists(id, "zona_va") && zona_va)
		{
			zona_va = false
			persistent = false
			x = _px
			y = _py
			// Llaves que siguen al jugador: su recorrido empieza en la tubería
			if (object_index == obj_key_fallow)
				for (var k = 0; k <= amount_previous; k++)
				{
					oldx[k] = _px - 8
					oldy[k] = _py + 16
				}
		}
	}
}
function zona_casco_puesto() {
	if (!variable_instance_exists(id, "fallow") || !instance_exists(fallow)) return false
	return fallow.object_index == obj_player_warp || fallow.object_index == obj_mario || fallow.object_index == obj_marioU
}

// (self = obj_tuberia verde) el jugador ya ha entrado: se oscurece como en cualquier tubería y, en negro del
// todo, obj_persistent (alarma 0) hace el viaje. Al llegar solo se abre: un único fundido
function zona_salir() {
	if (global.mj_activo) { zona_viajar(); exit }
	global.zona_tubo = id
	global.zona_negro = 1
	with (obj_persistent) event_user(0)
}
function zona_abrir() {
	global.zona_negro = 0
	with (obj_persistent) { mode = 0; done = 0; alarm[0] = -1 }
}

// A la otra zona
function zona_viajar() {
	var _v = {}
	_v.tub = zona_id
	_v.holding = holding
	_v.helmet = helmet
	_v.powerup = global.powerup
	_v.yoshi = global.yoshi
	_v.monedas = global.coins
	_v.llaves = global.keys
	_v.tiempo = global.timer
	_v.onoff = global.onoffblock
	_v.onoff2 = global.onoffblock2
	_v.puntos = score
	zona_pasajeros(true, m_posx, m_posy)
	if (room == rm_editor)
	{
		global.instance_deactivate = 0
		zona_guardar_tmp()
		zona_cartas(true)
		global.zona_carga = 4
	}
	with (obj_levelmanager)
	{
		snd3dw_stop(levelmusic)
		if (sound_effect != 0) snd3dw_stop(sound_effect)
	}
	global.zona_viaje = _v
	global.zona = 1 - global.zona
	global.zona_pend = true
	global.mariostart = 1
	global.pink_coins = 0
	room_restart()
}

// Con la otra zona ya cargada y jugando: el jugador sale por la pareja de la tubería
function zona_llegar() {
	if (is_undefined(global.zona_viaje)) exit
	var _v = global.zona_viaje, _t = noone
	global.zona_viaje = undefined
	with (obj_tuberia) if (warp == 3 && zona_id == _v.tub) _t = id
	global.powerup = _v.powerup
	global.coins = _v.monedas
	global.keys = _v.llaves
	global.timer = _v.tiempo
	global.onoffblock = _v.onoff
	global.onoffblock2 = _v.onoff2
	score = _v.puntos
	if (_t == noone)
	{
		zona_abrir()
		zona_pasajeros(false, 0, 0)
		exit
	}
	with (obj_mario_temp) instance_destroy()
	with (obj_mario) instance_destroy()
	global.yoshi = _v.yoshi
	zona_pasajeros(false, _t.m_posx, _t.m_posy)
	with (obj_levelmanager)
	{
		x = _t.m_posx
		y = _t.m_posy
		speed = 0
		fallow_mario = 0
		cam_par = 2   // como al salir de una puerta: la cámara se pone ya contra la pared
	}
	with (_t)
	{
		w_posx = m_posx
		w_posy = m_posy
		w_direct = direct_t
		holding = _v.holding
		helmet = _v.helmet
		zona_llega = true
		alarm[1] = 1   // (como al salir por una tubería normal)
	}
	// Con autoavance en esta zona, la cámara empieza a avanzar desde la tubería, no desde el principio
	with (obj_autoscroll)
	{
		x = clamp(_t.m_posx, 192, max(192, room_width - 192))
		y = _t.m_posy
		follow_y = 1
		espera_tubo = true
	}
	global.pink_coins_total = instance_number(obj_pink_coin)
}

// Editor: cada paso tras cambiar de zona jugando (obj_zona_boton). Se espera un poco a que las piezas
// recién cargadas estén listas y se vuelve a jugar
function zona_paso() {
	if (global.zona_carga <= 0) exit
	global.zona_carga--
	if (global.zona_carga > 0) exit
	zona_t = 3   // (tapa negra hasta que se abre la cortina)
	with (obj_creator_jugar_editar)
	{
		moment = 0
		event_user(3)
	}
	snd3dw_stop(snd_play_start_create)
	snd3dw_stop(snd_letsgo)
	snd3dw_stop(snd_letsgo_luigi)
	snd3dw_stop(snd_letsgo_toad)
	snd3dw_stop(snd_letsgo_toadette)
	// Los paneles del editor, ya quitados
	with (obj_creator_jugar_editar)
	{
		alarm[4] = -1
		event_perform(ev_alarm, 4)
	}
	with (obj_cursor)
	{
		anim_left = 54
		anim_right = 33
		anim_top = 34
	}
	zona_llegar()
}
