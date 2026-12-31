// Editor en red (fase 1): varios jugadores de una sala en modo Editor editan el mismo nivel.
// - Quien entra pide el nivel entero al anfitrión (ed_pide / ed_nivel) y lo abre como un archivo.
// - Cada poco se hace una "foto" de los objetos del nivel y se mandan solo las diferencias con la
//   anterior (ed): objetos nuevos o cambiados y objetos quitados. Quien las recibe las aplica y las
//   apunta en su foto, para no reenviarlas.
// - Cada uno ve el cursor de los demás con su nombre (cur).

#macro ED_FOTO_MS 600
#macro ED_ARCHIVO "mp_editor.swe"

function ed_init() {
	global.ed_red = false       // editando un nivel en red ahora mismo
	global.ed_ir = false        // el servidor dice que empieza la edición (lo recoge ed_paso)
	global.ed_esperando = false // esperando el nivel del anfitrión
	global.ed_pide_t = 0
	global.ed_nivel_txt = ""    // nivel recibido del anfitrión
	global.ed_pides = []        // jugadores que esperan el nivel (si soy el anfitrión)
	global.ed_cola = []         // cambios de los demás por aplicar
	global.ed_base = undefined  // última foto (clave -> valor)
	global.ed_foto_t = 0
	global.ed_cur = array_create(4, undefined) // cursores de los demás {x, y, t}
	global.ed_cur_t = 0
	global.ed_cur_x = 0
	global.ed_cur_y = 0
	global.ed_cur_c = 0
	global.ed_dentro = false   // ya ha llegado al editor (al salir de él se deja la sala)
}

// El nivel del editor en el formato de los archivos .swe (base64 + firma). Antes estaba dentro del
// guardado (obj_button_save_changes); también lo usa el editor en red para mandar el nivel entero
function nivel_serializar() {
	var _root_list2 = ds_list_create()
	var _map2 = ds_map_create()
	ds_list_add(_root_list2, _map2)
	ds_list_mark_as_map(_root_list2, (ds_list_size(_root_list2) - 1))
	if (current_day < 10)
	    var day = ("0" + string(current_day))
	else
	    day = string(current_day)
	if (current_month < 10)
	    var month = ("0" + string(current_month))
	else
	    month = string(current_month)
	if (current_year < 10)
	    var year = ("0" + string(current_year))
	else
	    year = string(current_year)
	var date = ((((day + "/") + month) + "/") + year)
	if (current_hour < 10)
	    var hour = ("0" + string(current_hour))
	else
	    hour = string(current_hour)
	if (current_minute < 10)
	    var minute = ("0" + string(current_minute))
	else
	    minute = string(current_minute)
	var time = ((hour + ":") + minute)
	ds_map_add(_map2, "user", global.my1)
	ds_map_add(_map2, "etiqueta1", global.etiqueta1_temp)
	ds_map_add(_map2, "etiqueta2", global.etiqueta2_temp)
	ds_map_add(_map2, "apariencia", global.apariencia)
	ds_map_add(_map2, "estilo_3dw", global.estilo_3dw)
	ds_map_add(_map2, "entorno", entorno_guardar())
	ds_map_add(_map2, "cronometro", obj_levelmanager.leveltime)
	ds_map_add(_map2, "autoavance", global.autoavance)
	ds_map_add(_map2, "modo_noche", global.modo_noche)
	ds_map_add(_map2, "ground2", obj_ground2.y)
	ds_map_add(_map2, "ground3_x", obj_ground3.x)
	ds_map_add(_map2, "ground3_y", obj_ground3.y)
	ds_map_add(_map2, "size", room_width)
	if (zona_es_vertical())
	{
		ds_map_add(_map2, "vertical", 1)
		ds_map_add(_map2, "alto", room_height)
	}
	ds_map_add(_map2, "water_level", obj_card_bout.pos_y)
	ds_map_add(_map2, "water_level_limit", obj_card_bout.pos_y_limit)
	ds_map_add(_map2, "water_level_speed", global.water_speed)
	ds_map_add(_map2, "date", date)
	ds_map_add(_map2, "time", time)
	ds_map_add(_map2, "condiciones", global.condiciones)
	ds_map_add(_map2, "condiciones_type", global.condiciones_type)
	ds_map_add(_map2, "condiciones_object", global.condiciones_object)
	ds_map_add(_map2, "condiciones_count", global.condiciones_count)
	ds_map_add(_map2, "ds_s", global.sounds_level)
	ds_map_add(_map2, "meteorites", global.meteoritos)
	ds_map_add(_map2, "description", global.desc)
	var _root_list3 = ds_list_create()
	if instance_exists(obj_ground)
	{
	    with (obj_ground)
	    {
	        var _map3 = ds_map_create()
	        ds_list_add(_root_list3, _map3)
	        ds_list_mark_as_map(_root_list3, (ds_list_size(_root_list3) - 1))
	        ds_map_add(_map3, "x_pos", x)
	        ds_map_add(_map3, "y_pos", y)
	        ds_map_add(_map3, "index", image_index)
	        if (rampa > 0) ds_map_add(_map3, "rampa", rampa)
	    }
	}
	var _root_list6 = ds_list_create()
	if instance_exists(obj_decoracion_parent)
	{
	    with (obj_decoracion_parent)
	    {
	        var _map6 = ds_map_create()
	        ds_list_add(_root_list6, _map6)
	        ds_list_mark_as_map(_root_list6, (ds_list_size(_root_list6) - 1))
	        ds_map_add(_map6, "object", object_get_name(object_index))
	        ds_map_add(_map6, "x_pos", x)
	        ds_map_add(_map6, "y_pos", y)
	        ds_map_add(_map6, "sprite", sprite_get_name(sprite_index))
	        ds_map_add(_map6, "index", image_index)
	    }
	}
	var _root_list = ds_list_create()
	with (obj_parent_resource)
	{
	    if (object_index != obj_tuberia_res && object_index != obj_cannon_res && object_index != obj_cannon_red_res && object_index != obj_semisolid_platform1 && object_index != obj_mushroom_platform_res && object_index != obj_vine_res && object_index != obj_pokey_res && object_index != obj_bullebill_base_red_res && object_index != obj_bullebill_base_res && object_index != obj_platform_res && object_index != obj_platform_blue_res && object_index != obj_puente_res && object_index != obj_door_res && object_index != obj_door_exit_res && object_index != obj_door_switch_res && object_index != obj_door_switch_exit_res && object_index != obj_door_lock_res && object_index != obj_door_lock_exit_res && object_index != obj_firebar_res && object_index != obj_ground)
	    {
	        var _map = ds_map_create()
	        ds_list_add(_root_list, _map)
	        ds_list_mark_as_map(_root_list, (ds_list_size(_root_list) - 1))
	        ds_map_add(_map, "object", object_get_name(object_index))
	        ds_map_add(_map, "x_pos", x)
	        ds_map_add(_map, "y_pos", y)
	        ds_map_add(_map, "sprout", sprout)
	        ds_map_add(_map, "progresivo", progresivo)
	        ds_map_add(_map, "wings", wings)
	        ds_map_add(_map, "rotacion", rotacion)
	        ds_map_add(_map, "direct_t", direct_t)
	        ds_map_add(_map, "paracaidas", paracaidas)
	        ds_map_add(_map, "key", key)
	        ds_map_add(_map, "inup", inup)
	        ds_map_add(_map, "modo_water", modo_water)
	        ds_map_add(_map, "s_scaley", s_scaley)
	        if (elem != 0) ds_map_add(_map, "elem", elem)
	        if (object_index == obj_serpiente_res || object_index == obj_tubot_res) ds_map_add(_map, "ruta", ruta)
	    }
	}
	var _root_list4 = ds_list_create()
	with (obj_parent_resource)
	{
	    if (object_index == obj_tuberia_res && warp != 2)
	    {
	        var _map4 = ds_map_create()
	        ds_list_add(_root_list4, _map4)
	        ds_list_mark_as_map(_root_list4, (ds_list_size(_root_list4) - 1))
	        ds_map_add(_map4, "x_pos", x)
	        ds_map_add(_map4, "y_pos", y)
	        ds_map_add(_map4, "size", size)
	        ds_map_add(_map4, "rotacion", rotacion)
	        ds_map_add(_map4, "direct_t", direct_t)
	        ds_map_add(_map4, "scalex", s_scalex)
	        ds_map_add(_map4, "color", color)
	        ds_map_add(_map4, "mask", plant)
	        ds_map_add(_map4, "xscale", image_xscale)
	        ds_map_add(_map4, "yscale", image_yscale)
	        ds_map_add(_map4, "warp", warp)
	        ds_map_add(_map4, "t_x_pos", t_x_pos)
	        ds_map_add(_map4, "t_y_pos", t_y_pos)
	        ds_map_add(_map4, "t_size", t_size)
	        ds_map_add(_map4, "t_rotacion", t_rotacion)
	        ds_map_add(_map4, "t_direct_t", t_direct_t)
	        ds_map_add(_map4, "t_s_scalex", t_s_scalex)
	        ds_map_add(_map4, "t_color", t_color)
	        ds_map_add(_map4, "t_xscale", t_xscale)
	        ds_map_add(_map4, "t_yscale", t_yscale)
	        if (enemigo != "")
	            ds_map_add(_map4, "enemigo", enemigo)
	        if (warp == 3)
	            ds_map_add(_map4, "zona_id", zona_id)
	        global.caminos_t = -1   // (el mapa de bloques, al día)
	        if (warp == 0 && tubo_tiene_camino())
	            ds_map_add(_map4, "camino", 1)
	    }
	}
	var _root_list5 = ds_list_create()
	with (obj_parent_resource)
	{
	    if (object_index == obj_cannon_res || object_index == obj_cannon_red_res)
	    {
	        var _map5 = ds_map_create()
	        ds_list_add(_root_list5, _map5)
	        ds_list_mark_as_map(_root_list5, (ds_list_size(_root_list5) - 1))
	        ds_map_add(_map5, "object", object_get_name(object_index))
	        ds_map_add(_map5, "x_pos", x)
	        ds_map_add(_map5, "y_pos", y)
	        ds_map_add(_map5, "direct", direct)
	        ds_map_add(_map5, "down", d)
	        ds_map_add(_map5, "up", u)
	        ds_map_add(_map5, "left", l)
	        ds_map_add(_map5, "right", r)
	    }
	}
	var _root_list7 = ds_list_create()
	with (obj_parent_resource)
	{
	    if (object_index == obj_semisolid_platform1 || object_index == obj_mushroom_platform_res || object_index == obj_vine_res || object_index == obj_platform_res || object_index == obj_platform_blue_res || object_index == obj_puente_res || object_index == obj_pokey_res || object_index == obj_bullebill_base_red_res || object_index == obj_bullebill_base_res || object_index == obj_firebar_res)
	    {
	        var _map7 = ds_map_create()
	        ds_list_add(_root_list7, _map7)
	        ds_list_mark_as_map(_root_list7, (ds_list_size(_root_list7) - 1))
	        ds_map_add(_map7, "object", object_get_name(object_index))
	        ds_map_add(_map7, "x_pos", x)
	        ds_map_add(_map7, "y_pos", y)
	        ds_map_add(_map7, "sprite", sprite_get_name(sprite_index))
	        ds_map_add(_map7, "color", color)
	        ds_map_add(_map7, "depth", depth)
	        ds_map_add(_map7, "width", size_x)
	        ds_map_add(_map7, "height", size_y)
	        ds_map_add(_map7, "direct_t", direct_t)
	        ds_map_add(_map7, "wings", wings)
	    }
	}
	var _root_list8 = ds_list_create()
	with (obj_parent_resource)
	{
	    if (object_index == obj_door_res || object_index == obj_door_switch_res || object_index == obj_door_lock_res)
	    {
	        var _map8 = ds_map_create()
	        ds_list_add(_root_list8, _map8)
	        ds_list_mark_as_map(_root_list8, (ds_list_size(_root_list8) - 1))
	        ds_map_add(_map8, "object", object_get_name(object_index))
	        ds_map_add(_map8, "x_pos", x)
	        ds_map_add(_map8, "y_pos", y)
	        ds_map_add(_map8, "door_x", door_x)
	        ds_map_add(_map8, "door_y", door_y)
	    }
	}
	var _wrapper = ds_map_create()
	ds_map_add_list(_wrapper, "AJUSTES", _root_list2)
	ds_map_add_list(_wrapper, "SUELO", _root_list3)
	ds_map_add_list(_wrapper, "DECORACION", _root_list6)
	ds_map_add_list(_wrapper, "NIVEL", _root_list)
	ds_map_add_list(_wrapper, "TUBERIAS", _root_list4)
	ds_map_add_list(_wrapper, "CANNON", _root_list5)
	ds_map_add_list(_wrapper, "PLATAFORMAS", _root_list7)
	ds_map_add_list(_wrapper, "PUERTAS", _root_list8)
	var mundo = zona_mundo(_wrapper)   // las dos zonas (scr_zonas)
	var _string = json_encode(mundo)
	_string = string_replace_all(_string, ".000000", "")
	var _string_code = base64_encode(_string)
	var _hash = sha1_string_utf8_hmac(global.drez, _string_code)
	_string_code += _hash
	ds_map_destroy(mundo)
	return _string_code
}

// Los objetos que el editor desactiva fuera de la pantalla también cuentan (vuelve a desactivarlos él)
function ed_activar() {
	instance_activate_object(obj_parent_save)
	instance_activate_object(obj_ground2)
	instance_activate_object(obj_ground3)
	instance_activate_object(obj_card_bout)
}

// Qué tipo de objeto es (como en el guardado): "" si no se manda (lo crea otro objeto)
function ed_tipo(_o) {
	if (_o == obj_ground || _o == obj_slopes) return "S"
	if (_o == obj_tuberia_res) return (warp == 2) ? "" : "T"
	if (_o == obj_cannon_res || _o == obj_cannon_red_res) return "C"
	if (_o == obj_semisolid_platform1 || _o == obj_mushroom_platform_res || _o == obj_vine_res || _o == obj_platform_res || _o == obj_platform_blue_res || _o == obj_puente_res || _o == obj_pokey_res || _o == obj_bullebill_base_red_res || _o == obj_bullebill_base_res || _o == obj_firebar_res) return "P"
	if (_o == obj_door_res || _o == obj_door_switch_res || _o == obj_door_lock_res) return "U"
	if (_o == obj_door_exit_res || _o == obj_door_switch_exit_res || _o == obj_door_lock_exit_res) return ""
	return "N"
}

// Los datos de esta instancia (en su contexto): [tipo, objeto, x, y, ...]
function ed_datos(_t) {
	var _n = object_get_name(object_index)
	switch (_t)
	{
		case "S": return [_t, _n, x, y, image_index, rampa]
		case "D": return [_t, _n, x, y, sprite_get_name(sprite_index), image_index]
		case "N": return [_t, _n, x, y, sprout, progresivo, wings, rotacion, direct_t, paracaidas, key, inup, modo_water, s_scaley, elem, (object_index == obj_serpiente_res || object_index == obj_tubot_res) ? ruta : ""]
		case "T": return [_t, _n, x, y, size, rotacion, direct_t, s_scalex, color, plant, image_xscale, image_yscale, warp, t_x_pos, t_y_pos, t_size, t_rotacion, t_direct_t, t_s_scalex, t_color, t_xscale, t_yscale, enemigo, zona_id]
		case "C": return [_t, _n, x, y, direct, d, u, l, r]
		case "P": return [_t, _n, x, y, sprite_get_name(sprite_index), color, depth, size_x, size_y, direct_t, wings]
		case "U": return [_t, _n, x, y, door_x, door_y]
	}
	return undefined
}

function ed_clave(_a) { return _a[0] + "|" + _a[1] + "|" + string(_a[2]) + "|" + string(_a[3]) }

// Foto del nivel: struct clave -> datos en texto
function ed_foto() {
	ed_activar()
	var _f = {}
	with (obj_parent_resource)
	{
		var _t = ed_tipo(object_index)
		if (_t == "") continue
		var _a = ed_datos(_t)
		variable_struct_set(_f, ed_clave(_a), json_stringify(_a))
	}
	with (obj_decoracion_parent)
	{
		var _a = ed_datos("D")
		variable_struct_set(_f, ed_clave(_a), json_stringify(_a))
	}
	return _f
}

// La instancia de una clave (o noone)
function ed_buscar(_a) {
	var _o = asset_get_index(_a[1])
	if (_o < 0) return noone
	var _x = real(_a[2]), _y = real(_a[3]), _r = noone
	with (_o)
	{
		if (object_index != _o || x != _x || y != _y) continue
		if (_o == obj_tuberia_res && warp == 2) continue
		_r = id
		break
	}
	return _r
}

// Crea el objeto de unos datos (igual que al cargar un nivel: obj_load_level)
function ed_crear(_a) {
	var _o = asset_get_index(_a[1])
	if (_o < 0 || !object_exists(_o)) exit
	// Que no cambie la carta elegida de este jugador (obj_parent_resource Create)
	var _carta = global.selected_card
	global.selected_card = -1
	var _i = instance_create(0, 0, _o)
	global.selected_card = _carta
	with (_i)
	{
		x = real(_a[2]); y = real(_a[3])
		if (_a[0] != "D") { x_draw = x; y_draw = y }
		switch (_a[0])
		{
			case "S": image_index = _a[4]; if (array_length(_a) > 5) rampa = _a[5]; break
			case "D": sprite_index = asset_get_index(_a[4]); image_index = _a[5]; break
			case "N":
				sprout = _a[4]; progresivo = _a[5]; wings = _a[6]; rotacion = _a[7]; direct_t = _a[8]
				paracaidas = _a[9]; key = _a[10]; inup = _a[11]; modo_water = _a[12]; s_scaley = _a[13]
				elem = (array_length(_a) > 14) ? _a[14] : 0
				if ((_o == obj_serpiente_res || _o == obj_tubot_res) && array_length(_a) > 15) ruta = _a[15]
				if (_o == obj_warpbox_res) alarm[1] = -1   // la pareja llega aparte
				break
			case "T":
				size = _a[4]; rotacion = _a[5]; R = _a[5]; direct_t = _a[6]; s_scalex = _a[7]; color = _a[8]; plant = _a[9]
				image_xscale = _a[10]; image_yscale = _a[11]; warp = _a[12]; t_x_pos = _a[13]; t_y_pos = _a[14]; t_size = _a[15]
				t_rotacion = _a[16]; t_direct_t = _a[17]; t_s_scalex = _a[18]; t_color = _a[19]; t_xscale = _a[20]; t_yscale = _a[21]
				if (array_length(_a) > 22) enemigo = _a[22]
				if (array_length(_a) > 23) zona_id = _a[23]
				break
			case "C": direct = _a[4]; d = _a[5]; u = _a[6]; l = _a[7]; r = _a[8]; break
			case "P":
				sprite_index = asset_get_index(_a[4]); color = _a[5]; depth = _a[6]; size_x = _a[7]; size_y = _a[8]
				direct_t = _a[9]; wings = _a[10]
				break
			case "U": door_x = _a[4]; door_y = _a[5]; break
		}
	}
}

// Aplica los cambios de otro jugador (o lo que se deshace): {s: [datos en texto...], b: [claves...]}
function ed_aplicar(_d) {
	ed_activar()
	// Qué instancia hay en cada sitio, para no recorrer el nivel entero por cada pieza
	var _donde = ds_map_create()
	with (obj_parent_resource) if (object_index != obj_tuberia_res || warp != 2) _donde[? object_get_name(object_index) + "|" + string(x) + "|" + string(y)] = id
	with (obj_decoracion_parent) _donde[? object_get_name(object_index) + "|" + string(x) + "|" + string(y)] = id
	var _suelo = [] // sitios donde ha cambiado el suelo: luego se ajustan las piezas de alrededor
	if (variable_struct_exists(_d, "b") && is_array(_d.b))
		for (var i = 0; i < array_length(_d.b); i++)
		{
			var _k = string(_d.b[i])
			if (!is_undefined(global.ed_base)) variable_struct_remove(global.ed_base, _k)
			if (!is_undefined(global.des_base)) variable_struct_remove(global.des_base, _k)   // (lo de los demás no se deshace)
			var _p = string_split(_k, "|")
			if (array_length(_p) < 4) continue
			if (_p[0] == "S") array_push(_suelo, [real(_p[2]), real(_p[3])])
			var _i = _donde[? _p[1] + "|" + _p[2] + "|" + _p[3]]
			if (is_undefined(_i) || !instance_exists(_i)) _i = noone
			if (_i != noone) with (_i) { wb_sola = true; instance_destroy() }
		}
	if (variable_struct_exists(_d, "s") && is_array(_d.s))
		for (var i = 0; i < array_length(_d.s); i++)
		{
			var _v = string(_d.s[i]), _a
			try { _a = json_parse(_v) } catch (_e) { continue }
			if (!is_array(_a) || array_length(_a) < 4) continue
			var _k = ed_clave(_a)
			if (_a[0] == "S") array_push(_suelo, [real(_a[2]), real(_a[3])])
			if (!is_undefined(global.ed_base)) variable_struct_set(global.ed_base, _k, _v)
			if (!is_undefined(global.des_base)) variable_struct_set(global.des_base, _k, _v)
			var _i = _donde[? _a[1] + "|" + string(_a[2]) + "|" + string(_a[3])]
			if (is_undefined(_i) || !instance_exists(_i)) _i = noone
			if (_i != noone)
			{
				// El suelo solo cambia de pieza (autoajuste); lo demás se vuelve a crear
				if (_a[0] == "S") { _i.image_index = _a[4]; if (array_length(_a) > 5) _i.rampa = _a[5]; continue }
				with (_i) { wb_sola = true; instance_destroy() }
			}
			ed_crear(_a)
		}
	// Autoajuste del suelo puesto o quitado y de sus vecinos (como al pintar en el editor)
	ds_map_destroy(_donde)
	if (array_length(_suelo) > 0)
	{
		var _cerca = ds_map_create()
		for (var i = 0; i < array_length(_suelo); i++)
			for (var _u = -1; _u <= 1; _u++) for (var _w = -1; _w <= 1; _w++)
				_cerca[? string(floor(_suelo[i][0] / 16) + _u) + "|" + string(floor(_suelo[i][1] / 16) + _w)] = 1
		suelo_rejilla_abrir()
		with (obj_ground) if (ds_map_exists(_cerca, string(floor(x / 16)) + "|" + string(floor(y / 16)))) event_user(5)
		suelo_rejilla_cerrar()
		ds_map_destroy(_cerca)
	}
}

// Diferencias entre la foto anterior y la de ahora: {s, b} (undefined si no hay)
function ed_diferencias(_vieja, _nueva) {
	var _s = [], _b = []
	var _n = variable_struct_get_names(_nueva)
	for (var i = 0; i < array_length(_n); i++)
	{
		var _v = variable_struct_get(_nueva, _n[i])
		if (variable_struct_get(_vieja, _n[i]) != _v) array_push(_s, _v)
	}
	_n = variable_struct_get_names(_vieja)
	for (var i = 0; i < array_length(_n); i++)
		if (!variable_struct_exists(_nueva, _n[i])) array_push(_b, _n[i])
	if (array_length(_s) == 0 && array_length(_b) == 0) return undefined
	return { s: _s, b: _b }
}

// Soy el anfitrión de la sala
function ed_soy_host() {
	return !is_undefined(global.mp_sala) && global.mp_sala.host == global.mp_sala.yo
}

// Empieza la edición en red (el servidor ha mandado "editar"): el anfitrión abre un nivel vacío y
// los demás le piden el suyo
function ed_empezar() {
	global.ed_red = true
	global.ed_base = undefined
	global.ed_cola = []
	global.ed_pides = []
	global.ed_cur = array_create(4, undefined)
	global.ed_nivel_txt = ""
	global.ed_dentro = false
	global.nm_play = 0
	if (instance_exists(obj_online_mundo)) obj_online_mundo.red_cargando = true
	if (ed_soy_host())
	{
		global.ed_esperando = false
		// obj_load_level abre global.last_level
		global.levelguardabot = ""
		global.last_level = ""
		global.save_changes = 0
		audio_stop_all()
		room_goto(rm_editor)
	}
	else
	{
		global.ed_esperando = true
		global.ed_pide_t = -100000
	}
}

// Salir de la edición en red (al salir del editor o cortarse la conexión)
function ed_terminar() {
	if (!global.ed_red) exit
	global.ed_red = false
	global.ed_esperando = false
	global.ed_base = undefined
	if (web_mp_estado() == 2) mp_enviar({ t: "salir" })
	global.mp_sala = undefined
}

// Cada paso (obj_persistent, después de mp_procesar)
function ed_paso() {
	if (global.ed_ir) { global.ed_ir = false; ed_empezar() }
	if (!global.ed_red) exit
	var _ahora = get_timer() / 1000
	// Sin sala (se ha cortado la conexión): se sigue en el editor, pero ya sin los demás
	if (is_undefined(global.mp_sala))
	{
		global.ed_red = false
		global.ed_esperando = false
		exit
	}
	// Esperando el nivel del anfitrión: se pide cada 3 s hasta que llega y entonces se abre
	if (global.ed_esperando)
	{
		if (global.ed_nivel_txt != "")
		{
			carpeta_niveles()
			SaveStringToFile(global.directorio + ED_ARCHIVO, global.ed_nivel_txt)
			global.ed_nivel_txt = ""
			global.ed_esperando = false
			global.levelguardabot = ED_ARCHIVO
			global.last_level = ED_ARCHIVO
			audio_stop_all()
			room_goto(rm_editor)
		}
		else if (_ahora - global.ed_pide_t > 3000)
		{
			global.ed_pide_t = _ahora
			mp_enviar({ t: "ed_pide" })
		}
		exit
	}
	// Al salir del editor (botón de casa...) se deja la sala
	if (room == rm_editor) global.ed_dentro = true
	else if (global.ed_dentro) { ed_terminar(); exit }
	if (room != rm_editor) exit
	if (!instance_exists(obj_levelmanager) || instance_exists(obj_load_level)) exit
	// Probando el nivel: los cambios esperan a que se vuelva a editar
	if (obj_levelmanager.editor != 1) exit
	// Cursor (20 veces por segundo como mucho, solo si se mueve o cambia la mano)
	var _ci = instance_exists(obj_cursor) ? obj_cursor.i_index : 0
	if (_ahora - global.ed_cur_t > 50 && (mouse_x != global.ed_cur_x || mouse_y != global.ed_cur_y || _ci != global.ed_cur_c))
	{
		global.ed_cur_t = _ahora
		global.ed_cur_x = mouse_x; global.ed_cur_y = mouse_y; global.ed_cur_c = _ci
		mp_enviar({ t: "cur", x: round(mouse_x), y: round(mouse_y), c: _ci })
	}
	if (is_undefined(global.ed_base)) global.ed_base = ed_foto()
	// Cambios de los demás
	while (array_length(global.ed_cola) > 0)
	{
		var _d = global.ed_cola[0]
		array_delete(global.ed_cola, 0, 1)
		try { ed_aplicar(_d) } catch (_e) { show_debug_message("ed_aplicar: " + string(_e)) }
	}
	// Quien espera el nivel (solo responde el anfitrión)
	if (array_length(global.ed_pides) > 0)
	{
		if (ed_soy_host())
		{
			ed_activar()
			var _txt = nivel_serializar()
			for (var i = 0; i < array_length(global.ed_pides); i++) mp_enviar({ t: "ed_nivel", a: global.ed_pides[i], d: _txt })
		}
		global.ed_pides = []
	}
	// Mis cambios: no mientras se arrastra o se pinta (se mandan al soltar)
	if (_ahora - global.ed_foto_t < ED_FOTO_MS) exit
	if (mouse_check_button(mb_left) || mouse_check_button(mb_right)) exit
	var _arr = false
	with (obj_parent_resource) if (drag != 0) { _arr = true; break }
	if (_arr) exit
	global.ed_foto_t = _ahora
	var _f = ed_foto()
	var _dif = ed_diferencias(global.ed_base, _f)
	global.ed_base = _f
	if (!is_undefined(_dif)) mp_enviar({ t: "ed", d: _dif })
}

// Cursores de los demás con su nombre: los dibuja obj_cursor (Draw) justo antes del tuyo, así quedan
// por debajo de tu cursor; con un menú o un panel abierto no se ven (irían encima)
function ed_dibujar_cursores() {
	if (!global.ed_red || room != rm_editor || is_undefined(global.mp_sala)) exit
	if (!instance_exists(obj_levelmanager) || obj_levelmanager.editor != 1) exit
	if (menu_tapa(-100000) || instance_exists(obj_panel_save_load) || instance_exists(obj_apariencia) || instance_exists(obj_bg_selection)
		|| instance_exists(obj_time) || instance_exists(obj_autoavance) || instance_exists(obj_condiciones) || instance_exists(obj_alert_load)
		|| instance_exists(obj_window_alert) || (instance_exists(obj_editormanager) && obj_editormanager.expand_open != 0)) exit
	var _c = view_get_camera(0)
	var _cx = camera_get_view_x(_c), _cy = camera_get_view_y(_c), _cw = camera_get_view_width(_c), _ch = camera_get_view_height(_c)
	var _k = _cw / 384 // con zoom el cursor y el nombre se ven del mismo tamaño
	var _cols = [make_colour_rgb(228, 32, 32), make_colour_rgb(20, 176, 30), make_colour_rgb(24, 84, 222), make_colour_rgb(238, 84, 160)]
	var _sprs = [spr_cursor_mario, spr_cursor_luigi, spr_cursor_toad, spr_cursor_toadette]
	var _ahora = get_timer() / 1000
	draw_set_font(global.font_google)
	for (var s = 0; s < 4; s++)
	{
		var _p = global.ed_cur[s]
		if (is_undefined(_p) || s == global.mp_sala.yo) continue
		var _j = global.mp_sala.jugadores[s]
		if (!is_struct(_j)) continue
		var _al = clamp(1 - (_ahora - _p.t - 8000) / 2000, 0.25, 1) // quieto mucho rato: se ve más flojo
		// Se mueve suave hacia la última posición recibida (llegan unas 20 por segundo)
		_p.dx += (_p.x - _p.dx) * 0.4; _p.dy += (_p.y - _p.dy) * 0.4
		var _x = _p.dx, _y = _p.dy
		if (_x < _cx - 20 || _y < _cy - 20 || _x > _cx + _cw + 20 || _y > _cy + _ch + 20) continue
		var _pj = clamp(_j.pj, 0, 3)
		// El mismo cursor del editor que ve ese jugador (el de su personaje, mano abierta o cerrada)
		draw_sprite_ext(_sprs[_pj], _p.c, _x - _k, _y - _k, _k, _k, 0, c_white, _al)
		draw_set_alpha(_al)
		draw_set_colour(_cols[_pj])
		var _n = string(_j.nombre), _w = (string_width(_n) * 0.75 + 6) * _k
		var _bx = _x + 10 * _k, _by = _y + 14 * _k
		draw_roundrect_ext(_bx, _by, _bx + _w, _by + 11 * _k, 4 * _k, 4 * _k, false)
		draw_set_colour(c_white); draw_set_halign(fa_left); draw_set_valign(fa_top)
		draw_text_transformed(_bx + 3 * _k, _by + _k, _n, _k * 0.75, _k * 0.75, 0)
		draw_set_alpha(1)
	}
}
