// Compatibilidad con los niveles .swe guardados por SMM:WE 3.5.1 (compilado oficial).
//
// Los dos formatos son base64(JSON) + hash HMAC-SHA1 de 40 caracteres con la misma clave
// (global.drez), así que la verificación del hash no cambia. Lo único distinto es el JSON:
//
//   Formato OpenWE (antiguo)            Formato 3.5.1 (nuevo)
//   MAIN                                S0
//     AJUSTES                             S1
//     SUELO                               S2   {xx, yy, i}
//     DECORACION                          S3   {ID, xx, yy, spr, i}
//     NIVEL                               S4   {ID, xx, yy, rot, dir, scl, w_mode, progress, parachute...}
//     TUBERIAS                            S5   {xx, yy, sz, rot, dir, sclx, clr, msk, xscl, yscl, wrp, t_*}
//     CANNON                              S6   {ID, xx, yy, dir, up, dwn, lft, rht}
//     PLATAFORMAS                         S7   {ID, xx, yy, spr, clr, dph, wth, hht, dir, wings}
//     PUERTAS                             S8   {ID, xx, yy, dr_x, dr_y}
//   SUB1                                SB1  (subárea: OpenWE no la usa)
//
// swe_351_a_openwe() detecta el formato nuevo (clave "S0") y devuelve un ds_map con la
// estructura antigua, de modo que todos los cargadores (editor, Guardabot, importar,
// publicar online) siguen leyendo "MAIN"/"AJUSTES"/... sin cambios. Para cada campo se
// aceptan tanto la clave corta nueva como la antigua, y lo que falta recibe el valor por
// defecto que espera el cargador antiguo. Los campos que OpenWE no tiene se descartan.

// Recibe un ds_map (o el texto JSON) y devuelve siempre un ds_map en formato OpenWE.
// Si recibe un mapa en formato 3.5.1 lo destruye y devuelve uno nuevo. Devuelve 0 si el
// nivel está dañado.
function swe_351_a_openwe(_json) {
	if (is_string(_json))
	{
		_json = json_decode(_json)
	}
	if (!swe_351_es_mapa(_json))
		return 0;
	if (!ds_map_exists(_json, "S0"))
		return _json; // ya está en formato OpenWE
	var _s0 = ds_map_find_value(_json, "S0")
	if (!swe_351_es_mapa(_s0))
	{
		ds_map_destroy(_json)
		return 0;
	}
	var _mundo = ds_map_create()
	ds_map_add_map(_mundo, "MAIN", swe_351_area(_s0))
	// Subárea (SB1): OpenWE solo guarda un AJUSTES vacío y no la carga en ningún sitio
	var _sub1 = ds_map_create()
	ds_map_add_list(_sub1, "AJUSTES", ds_list_create())
	ds_map_add_map(_mundo, "SUB1", _sub1)
	// 3.5.1 numera las piezas del suelo de otra forma: los cargadores las recalculan con scr_auto_tile
	ds_map_add(_mundo, "RECALCULAR_SUELO", 1)
	ds_map_destroy(_json)
	return _mundo;
}

// ¿Es un id válido de ds_map?
function swe_351_es_mapa(_v) {
	return swe_351_es_ds(_v, ds_type_map);
}

// ¿Es un id válido de una estructura ds del tipo indicado? (sirve con números y con refs)
function swe_351_es_ds(_v, _tipo) {
	if (is_undefined(_v) || is_string(_v) || is_array(_v) || is_struct(_v) || is_bool(_v))
		return false;
	try { return ds_exists(_v, _tipo); } catch (_err) { return false; }
}

// Devuelve la lista _clave del mapa _m, o -1 si no existe
function swe_351_lista(_m, _clave) {
	if (!swe_351_es_mapa(_m) || !ds_map_exists(_m, _clave))
		return -1;
	var _v = ds_map_find_value(_m, _clave)
	if (swe_351_es_ds(_v, ds_type_list))
		return _v;
	return -1;
}

// Primer valor encontrado entre varias claves posibles (nueva y antigua), o _def
function swe_351_valor(_m, _claves, _def) {
	if (!swe_351_es_mapa(_m))
		return _def;
	if (!is_array(_claves))
		_claves = [_claves]
	for (var _i = 0; _i < array_length(_claves); _i++)
	{
		if (ds_map_exists(_m, _claves[_i]))
		{
			var _v = ds_map_find_value(_m, _claves[_i])
			if (!is_undefined(_v))
				return _v;
		}
	}
	return _def;
}

// Igual que swe_351_valor pero asegura un número
function swe_351_num(_m, _claves, _def) {
	var _v = swe_351_valor(_m, _claves, _def)
	if (is_bool(_v))
		return (_v ? 1 : 0);
	if (is_numeric(_v))
		return _v;
	if (is_string(_v))
	{
		try { return real(_v); } catch (_err) { return _def; }
	}
	return _def;
}

// Igual que swe_351_valor pero asegura un texto
function swe_351_txt(_m, _claves, _def) {
	var _v = swe_351_valor(_m, _claves, _def)
	if (is_string(_v))
		return _v;
	return string(_v);
}

// Nombre de objeto válido en OpenWE (o "" si 3.5.1 usa un objeto que aquí no existe)
function swe_351_objeto(_m, _def) {
	var _nombre = swe_351_valor(_m, ["ID", "object"], _def)
	if (!is_string(_nombre) || _nombre == "")
		return "";
	if (asset_get_type(_nombre) != asset_object)
		return "";
	return _nombre;
}

// Nombre de sprite válido; si no existe se usa el sprite del objeto
function swe_351_sprite(_m, _objeto) {
	var _nombre = swe_351_valor(_m, ["spr", "sprite"], "")
	if (is_string(_nombre) && _nombre != "" && asset_get_type(_nombre) == asset_sprite)
		return _nombre;
	var _spr = object_get_sprite(asset_get_index(_objeto))
	if (_spr >= 0)
		return sprite_get_name(_spr);
	return "";
}

// Añade un mapa a una lista marcándolo como mapa (para json/ds_map_destroy)
function swe_351_lista_add(_lista, _m) {
	ds_list_add(_lista, _m)
	ds_list_mark_as_map(_lista, (ds_list_size(_lista) - 1))
}

// Convierte un área 3.5.1 (S0) al "MAIN" de OpenWE
function swe_351_area(_s) {
	var _wrapper = ds_map_create()
	var _origen, _destino, _e, _m, _i, _obj, _x, _y

	// --- AJUSTES (S1) ---
	_origen = swe_351_lista(_s, "S1")
	var _a = -1
	if (_origen != -1 && ds_list_size(_origen) > 0)
		_a = ds_list_find_value(_origen, 0)
	var _size = swe_351_num(_a, ["size"], 1152)
	_m = ds_map_create()
	ds_map_add(_m, "user", swe_351_txt(_a, ["user"], ""))
	ds_map_add(_m, "etiqueta1", swe_351_num(_a, ["label_1", "etiqueta1"], -1))
	ds_map_add(_m, "etiqueta2", swe_351_num(_a, ["label_2", "etiqueta2"], -1))
	ds_map_add(_m, "apariencia", swe_351_num(_a, ["gamestyle", "apariencia"], 0))
	ds_map_add(_m, "entorno", swe_351_txt(_a, ["gametheme", "entorno"], "ground"))
	ds_map_add(_m, "cronometro", swe_351_num(_a, ["timer", "cronometro"], 300))
	ds_map_add(_m, "autoavance", swe_351_num(_a, ["autoscroll", "autoavance"], 0))
	ds_map_add(_m, "modo_noche", swe_351_num(_a, ["nightmode", "modo_noche"], 0))
	// Suelo de inicio (obj_ground2) y de meta (obj_ground3)
	ds_map_add(_m, "ground2", swe_351_num(_a, ["start_y", "ground2"], 400))
	ds_map_add(_m, "ground3_x", swe_351_num(_a, ["goal_x", "ground3_x"], (_size - 160)))
	ds_map_add(_m, "ground3_y", swe_351_num(_a, ["goal_y", "ground3_y"], 400))
	ds_map_add(_m, "size", _size)
	ds_map_add(_m, "water_level", swe_351_num(_a, ["wl", "water_level"], 416))
	ds_map_add(_m, "water_level_limit", swe_351_num(_a, ["wl_limit", "water_level_limit"], 416))
	ds_map_add(_m, "water_level_speed", swe_351_num(_a, ["wl_speed", "water_level_speed"], 0.2))
	ds_map_add(_m, "date", swe_351_txt(_a, ["date"], ""))
	ds_map_add(_m, "time", swe_351_txt(_a, ["time"], ""))
	ds_map_add(_m, "condiciones", swe_351_num(_a, ["conditions", "condiciones"], 0))
	ds_map_add(_m, "condiciones_type", swe_351_num(_a, ["t_conditions", "condiciones_type"], 0))
	ds_map_add(_m, "condiciones_object", swe_351_num(_a, ["o_conditions", "condiciones_object"], 0))
	ds_map_add(_m, "condiciones_count", swe_351_num(_a, ["c_conditions", "condiciones_count"], 0))
	ds_map_add(_m, "ds_s", swe_351_num(_a, ["ds_s"], 0))
	ds_map_add(_m, "meteorites", swe_351_num(_a, ["mtrs", "meteorites"], 0))
	ds_map_add(_m, "description", swe_351_txt(_a, ["desc", "description"], ""))
	// "t" (3.5.1) no tiene equivalente conocido en OpenWE: se descarta
	_destino = ds_list_create()
	swe_351_lista_add(_destino, _m)
	ds_map_add_list(_wrapper, "AJUSTES", _destino)

	// --- SUELO (S2) ---
	_origen = swe_351_lista(_s, "S2")
	_destino = ds_list_create()
	if (_origen != -1)
	{
		for (_i = 0; _i < ds_list_size(_origen); _i++)
		{
			_e = ds_list_find_value(_origen, _i)
			if (!swe_351_es_mapa(_e))
				continue
			_m = ds_map_create()
			ds_map_add(_m, "x_pos", swe_351_num(_e, ["xx", "x_pos"], 0))
			ds_map_add(_m, "y_pos", swe_351_num(_e, ["yy", "y_pos"], 0))
			ds_map_add(_m, "index", swe_351_num(_e, ["i", "index"], 0))
			swe_351_lista_add(_destino, _m)
		}
	}
	ds_map_add_list(_wrapper, "SUELO", _destino)

	// --- DECORACION (S3) ---
	_origen = swe_351_lista(_s, "S3")
	_destino = ds_list_create()
	if (_origen != -1)
	{
		for (_i = 0; _i < ds_list_size(_origen); _i++)
		{
			_e = ds_list_find_value(_origen, _i)
			if (!swe_351_es_mapa(_e))
				continue
			_obj = swe_351_objeto(_e, "")
			if (_obj == "")
				continue
			_m = ds_map_create()
			ds_map_add(_m, "object", _obj)
			ds_map_add(_m, "x_pos", swe_351_num(_e, ["xx", "x_pos"], 0))
			ds_map_add(_m, "y_pos", swe_351_num(_e, ["yy", "y_pos"], 0))
			ds_map_add(_m, "sprite", swe_351_sprite(_e, _obj))
			ds_map_add(_m, "index", swe_351_num(_e, ["i", "index"], 0))
			swe_351_lista_add(_destino, _m)
		}
	}
	ds_map_add_list(_wrapper, "DECORACION", _destino)

	// --- NIVEL (S4) ---
	// Elementales de los enemigos (fire, ice, rock, air, energy): van juntos en elem (scr_elementales)
	// Sin equivalente en OpenWE (se descartan): pinkcoin, claw, can_complement, sierra, bumper
	_origen = swe_351_lista(_s, "S4")
	_destino = ds_list_create()
	if (_origen != -1)
	{
		for (_i = 0; _i < ds_list_size(_origen); _i++)
		{
			_e = ds_list_find_value(_origen, _i)
			if (!swe_351_es_mapa(_e))
				continue
			_obj = swe_351_objeto(_e, "")
			if (_obj == "")
				continue
			_m = ds_map_create()
			ds_map_add(_m, "object", _obj)
			ds_map_add(_m, "x_pos", swe_351_num(_e, ["xx", "x_pos"], 0))
			ds_map_add(_m, "y_pos", swe_351_num(_e, ["yy", "y_pos"], 0))
			ds_map_add(_m, "sprout", swe_351_num(_e, ["sprout"], 0))
			ds_map_add(_m, "progresivo", swe_351_num(_e, ["progress", "progresivo"], 0))
			ds_map_add(_m, "wings", swe_351_num(_e, ["wings"], 0))
			ds_map_add(_m, "rotacion", swe_351_num(_e, ["rot", "rotacion"], 0))
			ds_map_add(_m, "direct_t", swe_351_num(_e, ["dir", "direct_t"], 0))
			ds_map_add(_m, "paracaidas", swe_351_num(_e, ["parachute", "paracaidas"], 0))
			ds_map_add(_m, "key", swe_351_num(_e, ["key"], 0))
			ds_map_add(_m, "inup", swe_351_num(_e, ["inup"], 0))
			ds_map_add(_m, "modo_water", swe_351_num(_e, ["w_mode", "modo_water"], 0))
			ds_map_add(_m, "s_scaley", swe_351_num(_e, ["scl", "s_scaley"], 1))
			var _el = swe_351_num(_e, ["elem"], 0)
			if (_el == 0 && elem_niveles(asset_get_index(_obj), 0) > 0 && string_pos("thwomp", _obj) == 0)
				_el = clamp(swe_351_num(_e, ["fire"], 0), 0, 4) + clamp(swe_351_num(_e, ["ice"], 0), 0, 4) * 10 + clamp(swe_351_num(_e, ["rock"], 0), 0, 100) * 100 + clamp(swe_351_num(_e, ["air"], 0), 0, 1) * 100000 + clamp(swe_351_num(_e, ["energy"], 0), 0, 2) * 1000000
			if (_el != 0) ds_map_add(_m, "elem", _el)
			swe_351_lista_add(_destino, _m)
		}
	}
	ds_map_add_list(_wrapper, "NIVEL", _destino)

	// --- TUBERIAS (S5) ---
	_origen = swe_351_lista(_s, "S5")
	_destino = ds_list_create()
	if (_origen != -1)
	{
		for (_i = 0; _i < ds_list_size(_origen); _i++)
		{
			_e = ds_list_find_value(_origen, _i)
			if (!swe_351_es_mapa(_e))
				continue
			// warp 2 = tubería de destino generada por otra; OpenWE tampoco la guarda
			if (swe_351_num(_e, ["wrp", "warp"], 0) == 2)
				continue
			_x = swe_351_num(_e, ["xx", "x_pos"], 0)
			_y = swe_351_num(_e, ["yy", "y_pos"], 0)
			_m = ds_map_create()
			ds_map_add(_m, "x_pos", _x)
			ds_map_add(_m, "y_pos", _y)
			ds_map_add(_m, "size", swe_351_num(_e, ["sz", "size"], 0))
			ds_map_add(_m, "rotacion", swe_351_num(_e, ["rot", "rotacion"], 0))
			ds_map_add(_m, "direct_t", swe_351_num(_e, ["dir", "direct_t"], 0))
			ds_map_add(_m, "scalex", swe_351_num(_e, ["sclx", "scalex", "s_scalex"], 1))
			ds_map_add(_m, "color", swe_351_num(_e, ["clr", "color"], 0))
			ds_map_add(_m, "mask", swe_351_num(_e, ["msk", "mask"], 0))
			ds_map_add(_m, "xscale", swe_351_num(_e, ["xscl", "xscale"], 1))
			ds_map_add(_m, "yscale", swe_351_num(_e, ["yscl", "yscale"], 1))
			ds_map_add(_m, "warp", swe_351_num(_e, ["wrp", "warp"], 0))
			ds_map_add(_m, "t_x_pos", swe_351_num(_e, ["t_x_pos"], (_x + 32)))
			ds_map_add(_m, "t_y_pos", swe_351_num(_e, ["t_y_pos"], _y))
			ds_map_add(_m, "t_size", swe_351_num(_e, ["t_sz", "t_size"], 0))
			ds_map_add(_m, "t_rotacion", swe_351_num(_e, ["t_rot", "t_rotacion"], 0))
			ds_map_add(_m, "t_direct_t", swe_351_num(_e, ["t_dir", "t_direct_t"], 0))
			ds_map_add(_m, "t_s_scalex", swe_351_num(_e, ["t_s_sclx", "t_s_scalex"], 1))
			ds_map_add(_m, "t_color", swe_351_num(_e, ["t_clr", "t_color"], 0))
			ds_map_add(_m, "t_xscale", swe_351_num(_e, ["t_xscl", "t_xscale"], 1))
			ds_map_add(_m, "t_yscale", swe_351_num(_e, ["t_yscl", "t_yscale"], 1))
			swe_351_lista_add(_destino, _m)
		}
	}
	ds_map_add_list(_wrapper, "TUBERIAS", _destino)

	// --- CANNON (S6) ---
	_origen = swe_351_lista(_s, "S6")
	_destino = ds_list_create()
	if (_origen != -1)
	{
		for (_i = 0; _i < ds_list_size(_origen); _i++)
		{
			_e = ds_list_find_value(_origen, _i)
			if (!swe_351_es_mapa(_e))
				continue
			_obj = swe_351_objeto(_e, "obj_cannon_res")
			if (_obj == "")
				continue
			_m = ds_map_create()
			ds_map_add(_m, "object", _obj)
			ds_map_add(_m, "x_pos", swe_351_num(_e, ["xx", "x_pos"], 0))
			ds_map_add(_m, "y_pos", swe_351_num(_e, ["yy", "y_pos"], 0))
			ds_map_add(_m, "direct", swe_351_num(_e, ["dir", "direct"], 0))
			ds_map_add(_m, "down", swe_351_num(_e, ["dwn", "down"], 0))
			ds_map_add(_m, "up", swe_351_num(_e, ["up"], 0))
			ds_map_add(_m, "left", swe_351_num(_e, ["lft", "left"], 0))
			ds_map_add(_m, "right", swe_351_num(_e, ["rht", "right"], 0))
			swe_351_lista_add(_destino, _m)
		}
	}
	ds_map_add_list(_wrapper, "CANNON", _destino)

	// --- PLATAFORMAS (S7) ---
	_origen = swe_351_lista(_s, "S7")
	_destino = ds_list_create()
	if (_origen != -1)
	{
		for (_i = 0; _i < ds_list_size(_origen); _i++)
		{
			_e = ds_list_find_value(_origen, _i)
			if (!swe_351_es_mapa(_e))
				continue
			_obj = swe_351_objeto(_e, "")
			if (_obj == "")
				continue
			_m = ds_map_create()
			ds_map_add(_m, "object", _obj)
			ds_map_add(_m, "x_pos", swe_351_num(_e, ["xx", "x_pos"], 0))
			ds_map_add(_m, "y_pos", swe_351_num(_e, ["yy", "y_pos"], 0))
			ds_map_add(_m, "sprite", swe_351_sprite(_e, _obj))
			ds_map_add(_m, "color", swe_351_num(_e, ["clr", "color"], 0))
			ds_map_add(_m, "depth", swe_351_num(_e, ["dph", "depth"], -19))
			ds_map_add(_m, "width", swe_351_num(_e, ["wth", "width"], 3))
			ds_map_add(_m, "height", swe_351_num(_e, ["hht", "height"], 3))
			ds_map_add(_m, "direct_t", swe_351_num(_e, ["dir", "direct_t"], 0))
			ds_map_add(_m, "wings", swe_351_num(_e, ["wings"], 0))
			swe_351_lista_add(_destino, _m)
		}
	}
	ds_map_add_list(_wrapper, "PLATAFORMAS", _destino)

	// --- PUERTAS (S8) ---
	_origen = swe_351_lista(_s, "S8")
	_destino = ds_list_create()
	if (_origen != -1)
	{
		for (_i = 0; _i < ds_list_size(_origen); _i++)
		{
			_e = ds_list_find_value(_origen, _i)
			if (!swe_351_es_mapa(_e))
				continue
			_obj = swe_351_objeto(_e, "obj_door_res")
			if (_obj == "")
				continue
			_x = swe_351_num(_e, ["xx", "x_pos"], 0)
			_y = swe_351_num(_e, ["yy", "y_pos"], 0)
			_m = ds_map_create()
			ds_map_add(_m, "object", _obj)
			ds_map_add(_m, "x_pos", _x)
			ds_map_add(_m, "y_pos", _y)
			ds_map_add(_m, "door_x", swe_351_num(_e, ["dr_x", "door_x"], (_x + 16)))
			ds_map_add(_m, "door_y", swe_351_num(_e, ["dr_y", "door_y"], _y))
			swe_351_lista_add(_destino, _m)
		}
	}
	ds_map_add_list(_wrapper, "PUERTAS", _destino)

	return _wrapper;
}
