// Niveles dañados: comprobar si un nivel se puede abrir e intentar arreglarlo solo.
// El arreglo no toca el archivo dañado: guarda una copia "<nombre> (reparado).swe".

#macro REP_LISTAS ["SUELO", "DECORACION", "NIVEL", "TUBERIAS", "CANNON", "PLATAFORMAS", "PUERTAS"]

// ¿Está mal ese nivel recién leído (lo que devuelve LoadJSONFromFile)? Solo cuenta lo que impide abrirlo
function nivel_roto(_mundos) {
	if (!swe_351_es_mapa(_mundos) || !ds_map_exists(_mundos, "MAIN")) return true
	if (repara_area_rota(ds_map_find_value(_mundos, "MAIN"))) return true
	if (!ds_map_exists(_mundos, "SUB1")) return false
	var _sub = ds_map_find_value(_mundos, "SUB1")
	return (zona_es_area(_sub) && repara_area_rota(_sub))   // (sin zona 2 va casi vacía)
}

function repara_area_rota(_a) {
	if (swe_351_lista(_a, "AJUSTES") == -1) return true
	var _aj = ds_map_find_value(_a, "AJUSTES"), i, j, _l, _p, _n
	if (ds_list_size(_aj) == 0) return true
	_aj = ds_list_find_value(_aj, 0)
	if (!swe_351_es_mapa(_aj)) return true
	var _k = ["apariencia", "size", "ground2", "ground3_x", "ground3_y"]
	for (i = 0; i < array_length(_k); i++)
		if (!repara_num(ds_map_find_value(_aj, _k[i]))) return true
	if (!is_string(ds_map_find_value(_aj, "entorno")) || !ds_map_exists(_aj, "user")) return true
	var _listas = REP_LISTAS, _vistos = ds_map_create(), _mal = false
	for (i = 0; i < array_length(_listas) && !_mal; i++)
	{
		_l = swe_351_lista(_a, _listas[i])
		if (_l == -1) { _mal = true; break }
		var _obj = (_listas[i] != "SUELO" && _listas[i] != "TUBERIAS"), _t = ds_list_size(_l)
		for (j = 0; j < _t; j++)
		{
			_p = ds_list_find_value(_l, j)
			if (!swe_351_es_mapa(_p) || !repara_num(ds_map_find_value(_p, "x_pos")) || !repara_num(ds_map_find_value(_p, "y_pos"))) { _mal = true; break }
			if (!_obj) continue
			_n = ds_map_find_value(_p, "object")
			if (!is_string(_n)) { _mal = true; break }
			if (ds_map_exists(_vistos, _n)) continue
			ds_map_add(_vistos, _n, 1)
			if (asset_get_type(_n) != asset_object) { _mal = true; break }
		}
	}
	ds_map_destroy(_vistos)
	return _mal
}

function repara_num(_v) {
	if (!is_numeric(_v) || is_bool(_v)) return false
	return !(is_nan(_v) || is_infinity(_v))
}

// Lee el archivo como se pueda. Devuelve { MAIN, SUB1 } (o { S0, SB1 }) en structs, o undefined
function repara_lee(_archivo) {
	if (!file_exists(_archivo)) return undefined
	var _b = buffer_load(_archivo), _n = buffer_get_size(_b)
	if (_n < 8) { buffer_delete(_b); return undefined }
	buffer_seek(_b, buffer_seek_start, 0)
	var _s = string_trim(buffer_read(_b, buffer_string)), _w
	// 1) Entero, pero con la firma mal o sin ella, o sin codificar
	var _largo = string_length(_s)
	if (_largo > 40)
	{
		_w = repara_json64(string_copy(_s, 1, _largo - 40))
		if (is_undefined(_w)) _w = repara_json64(_s)
		if (is_undefined(_w)) _w = repara_json(_s)
		if (!is_undefined(_w)) { buffer_delete(_b); return _w }
	}
	// 2) Roto: se buscan una a una las piezas que se salvan
	_w = repara_busca(_b, _n)
	buffer_delete(_b)
	return _w
}

function repara_json(_t) {
	if (!is_string(_t) || string_length(_t) < 10) return undefined
	try
	{
		var _w = json_parse(_t)
		if (is_struct(_w) && (repara_es_struct(_w, "MAIN") || repara_es_struct(_w, "S0"))) return _w
	}
	catch (_e) {}
	return undefined
}

function repara_json64(_t) {
	var _d = ""
	try { _d = base64_decode(_t) } catch (_e) { return undefined }
	return repara_json(_d)
}

function repara_es_struct(_s, _k) { return (variable_struct_exists(_s, _k) && is_struct(variable_struct_get(_s, _k))) }

// Busca en los bytes del archivo todos los {…} que se entienden
function repara_busca(_b, _n) {
	var i, k, _c, _tabla = array_create(256, -1), _abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for (i = 0; i < 64; i++) _tabla[ord(string_char_at(_abc, i + 1))] = i
	var _hall = [], _json = false
	// ¿Es el JSON tal cual, sin codificar?
	for (i = 0; i < min(_n, 16); i++)
		if (buffer_peek(_b, i, buffer_u8) == 123) { _json = true; break }
	if (_json) repara_barre(_b, _n, 0, _hall)
	else
	{
		var _seis = buffer_create(_n + 4, buffer_fixed, 1), _t = 0
		for (i = 0; i < _n; i++)
		{
			_c = _tabla[buffer_peek(_b, i, buffer_u8)]
			if (_c >= 0) { buffer_poke(_seis, _t, buffer_u8, _c); _t++ }
		}
		// Si falta o sobra una letra, lo de detrás solo se entiende empezando una, dos o tres letras más allá
		for (k = 0; k < 4; k++)
		{
			var _g = (_t - k) div 4
			if (_g < 1) break
			var _d = buffer_create(_g * 3, buffer_fixed, 1), _p = k, _q = 0
			repeat (_g)
			{
				_c = buffer_peek(_seis, _p, buffer_u8) * 262144 + buffer_peek(_seis, _p + 1, buffer_u8) * 4096 + buffer_peek(_seis, _p + 2, buffer_u8) * 64 + buffer_peek(_seis, _p + 3, buffer_u8)
				buffer_poke(_d, _q, buffer_u8, _c div 65536)
				buffer_poke(_d, _q + 1, buffer_u8, (_c div 256) mod 256)
				buffer_poke(_d, _q + 2, buffer_u8, _c mod 256)
				_p += 4
				_q += 3
			}
			var _basura = repara_barre(_d, _g * 3, k * 0.75, _hall)
			buffer_delete(_d)
			if (k == 0 && !_basura) break
		}
		buffer_delete(_seis)
	}
	if (array_length(_hall) == 0) return undefined
	array_sort(_hall, function(_x, _y) { return sign(_x[0] - _y[0]) })
	return repara_monta(_hall)
}

// Apunta en _hall [posición, clave o struct]. Devuelve si había basura (bytes que un texto no tiene)
function repara_barre(_b, _n, _mas, _hall) {
	var i, _c, _ini = -1, _str = false, _sini = 0, _basura = false, _tmp = buffer_create(1024, buffer_grow, 1), _o, _t, _z = -1
	for (i = 0; i < _n; i++)
	{
		_c = buffer_peek(_b, i, buffer_u8)
		if (_c < 9) { _basura = true; _str = false; _ini = -1; continue }
		if (_str)
		{
			if (_c == 92) i++                                                     // \x
			else if (_c == 34)                                                    // fin del texto: ¿es el nombre de una lista?
			{
				_str = false
				if (i + 2 < _n && i - _sini <= 12 && i > _sini && buffer_peek(_b, i + 1, buffer_u8) == 58)
				{
					_z = i + 2
					while (_z < _n - 1 && buffer_peek(_b, _z, buffer_u8) == 32) _z++
					_c = buffer_peek(_b, _z, buffer_u8)
					if (_c == 91 || _c == 123) array_push(_hall, [_sini + _mas, repara_trozo(_b, _tmp, _sini, i - _sini)])
				}
			}
			else if (_c == 123 && i + 1 < _n && buffer_peek(_b, i + 1, buffer_u8) == 34) { _str = false; _ini = i }   // comilla perdida: aquí empieza otra pieza
			continue
		}
		if (_c == 34) { _str = true; _sini = i + 1 }
		else if (_c == 123) _ini = i
		else if (_c == 125)
		{
			if (_ini >= 0 && i - _ini < 20000)
			{
				_t = repara_trozo(_b, _tmp, _ini, i - _ini + 1)
				_o = undefined
				try { _o = json_parse(_t) } catch (_e) { _o = undefined }
				if (is_struct(_o) && repara_tipo(_o) != "") array_push(_hall, [_ini + _mas, _o])
			}
			_ini = -1
		}
	}
	buffer_delete(_tmp)
	return _basura
}

function repara_trozo(_b, _tmp, _desde, _n) {
	buffer_copy(_b, _desde, _n, _tmp, 0)
	buffer_poke(_tmp, _n, buffer_u8, 0)
	buffer_seek(_tmp, buffer_seek_start, 0)
	return buffer_read(_tmp, buffer_string)
}

// A qué lista pertenece una pieza, por los datos que lleva ("" = no es de un nivel)
function repara_tipo(_o) {
	var _h = function(_s, _k) { return variable_struct_exists(_s, _k) }
	var _aj = "AJUSTES"   // (en una variable: al compilar la web se retoca el texto si va detrás de return)
	if (_h(_o, "apariencia") || _h(_o, "ground3_x")) return _aj
	if (_h(_o, "gamestyle") || _h(_o, "goal_x")) return "S1"
	if (_h(_o, "x_pos") && _h(_o, "y_pos"))
	{
		if (!_h(_o, "object")) return _h(_o, "size") ? "TUBERIAS" : (_h(_o, "index") ? "SUELO" : "")
		if (_h(_o, "door_x")) return "PUERTAS"
		if (_h(_o, "width")) return "PLATAFORMAS"
		if (_h(_o, "sprite")) return "DECORACION"
		if (_h(_o, "direct")) return "CANNON"
		return "NIVEL"
	}
	if (_h(_o, "xx") && _h(_o, "yy"))
	{
		if (!_h(_o, "ID")) return _h(_o, "sz") ? "S5" : (_h(_o, "i") ? "S2" : "")
		if (_h(_o, "dr_x")) return "S8"
		if (_h(_o, "wth")) return "S7"
		if (_h(_o, "spr")) return "S3"
		if (_h(_o, "dwn")) return "S6"
		return "S4"
	}
	return ""
}

// Con lo encontrado, en orden, vuelve a montar el nivel
function repara_monta(_hall) {
	var i, _e, _t, _areas = [{}, {}], _z = 0, _primera = -1, _antes = 0, _nuevo = 0, _claves = {}
	for (i = 0; i < array_length(_hall); i++)
	{
		_e = _hall[i][1]
		if (is_string(_e))
		{
			if (_e == "MAIN" || _e == "S0" || _e == "SUB1" || _e == "SB1")
			{
				_t = (_e == "SUB1" || _e == "SB1") ? 1 : 0
				if (_primera == -1) { _primera = _t; if (_antes > 0 && _t == 0) { _areas[1] = _areas[0]; _areas[0] = {} } }
				_z = _t
				_claves = {}
			}
			else if (_e == "SUELO" || _e == "NIVEL" || _e == "TUBERIAS" || _e == "S2" || _e == "S4" || _e == "S5")
			{
				// La misma lista otra vez: el nombre de la zona se ha perdido y esta es la otra
				if (variable_struct_exists(_claves, _e)) { _z = 1 - _z; _claves = {} }
				variable_struct_set(_claves, _e, 1)
			}
			continue
		}
		_t = repara_tipo(_e)
		if (string_length(_t) > 2) _nuevo++; else _nuevo--
		if (_primera == -1) _antes++
		if (!variable_struct_exists(_areas[_z], _t)) variable_struct_set(_areas[_z], _t, [])
		array_push(variable_struct_get(_areas[_z], _t), _e)
	}
	if (variable_struct_names_count(_areas[0]) == 0) { _areas[0] = _areas[1]; _areas[1] = {} }
	if (_nuevo < 0) return { S0: _areas[0], SB1: _areas[1] }
	return { MAIN: _areas[0], SUB1: _areas[1] }
}

// Quita lo que no vale y rellena lo que falta de una zona. _c = { piezas, fuera, ajustes }
function repara_area(_a, _c) {
	var i, j, _l, _p, _n, _ok, _q, _def, _k, _o, _listas = REP_LISTAS, _maxx = 0, _estilo = -1
	var _defs = {
		SUELO: { index: 0 },
		DECORACION: { index: 0 },
		NIVEL: { sprout: 0, progresivo: 0, wings: 0, rotacion: 0, direct_t: 0, paracaidas: 0, key: 0, inup: 0, modo_water: 0, s_scaley: 1 },
		TUBERIAS: { size: 0, rotacion: 0, direct_t: 0, scalex: 1, color: 0, mask: 0, xscale: 1, yscale: 1, warp: 0, t_size: 0, t_rotacion: 0, t_direct_t: 0, t_s_scalex: 1, t_color: 0, t_xscale: 1, t_yscale: 1 },
		CANNON: { direct: 0, down: 0, up: 0, left: 0, right: 0 },
		PLATAFORMAS: { color: 0, depth: 0, width: 1, height: 1, direct_t: 0, wings: 0 },
		PUERTAS: {}
	}
	for (i = 0; i < array_length(_listas); i++)
	{
		_n = _listas[i]
		_l = variable_struct_exists(_a, _n) ? variable_struct_get(_a, _n) : []
		if (!is_array(_l)) _l = []
		_q = []
		_def = variable_struct_get(_defs, _n)
		_k = variable_struct_get_names(_def)
		for (j = 0; j < array_length(_l); j++)
		{
			_p = _l[j]
			_ok = is_struct(_p)
			if (_ok) _ok = (repara_num(repara_dato(_p, "x_pos")) && repara_num(repara_dato(_p, "y_pos")))
			if (_ok) _ok = (_p.x_pos > -1000 && _p.x_pos < 9216 + 1000 && _p.y_pos > -1000 && _p.y_pos < ZONA_ALTO_MAX + 1000)
			if (_ok && _n != "SUELO" && _n != "TUBERIAS")
			{
				_o = repara_dato(_p, "object")
				_ok = (is_string(_o) && asset_get_type(_o) == asset_object)
				if (_ok) _ok = object_is_ancestor(asset_get_index(_o), (_n == "DECORACION") ? obj_decoracion_parent : obj_parent_resource)
				if (_ok && (_n == "DECORACION" || _n == "PLATAFORMAS"))
				{
					var _spr = repara_dato(_p, "sprite")
					if (is_string(_spr) && asset_get_type(_spr) == asset_sprite)
					{
						if (_estilo == -1)
						{
							if (string_pos("NSMBU", _spr) > 0) _estilo = 3
							else if (string_pos("SMW", _spr) > 0) _estilo = 2
							else if (string_pos("SMB3", _spr) > 0) _estilo = 1
						}
					}
					else
					{
						_spr = object_get_sprite(asset_get_index(_o))
						if (_spr >= 0) _p.sprite = sprite_get_name(_spr); else _ok = false
					}
				}
			}
			if (!_ok) { _c.fuera++; continue }
			for (var h = 0; h < array_length(_k); h++)
				if (is_undefined(repara_dato(_p, _k[h]))) variable_struct_set(_p, _k[h], variable_struct_get(_def, _k[h]))
			if (_n == "PUERTAS")
			{
				if (!repara_num(repara_dato(_p, "door_x"))) _p.door_x = _p.x_pos + 32
				if (!repara_num(repara_dato(_p, "door_y"))) _p.door_y = _p.y_pos
			}
			if (_n == "TUBERIAS")
			{
				if (!repara_num(repara_dato(_p, "t_x_pos"))) _p.t_x_pos = _p.x_pos + 32
				if (!repara_num(repara_dato(_p, "t_y_pos"))) _p.t_y_pos = _p.y_pos
			}
			_maxx = max(_maxx, _p.x_pos)
			array_push(_q, _p)
		}
		_c.piezas += array_length(_q)
		variable_struct_set(_a, _n, _q)
	}
	// Los ajustes de la zona
	_l = repara_dato(_a, "AJUSTES")
	_p = (is_array(_l) && array_length(_l) > 0 && is_struct(_l[0])) ? _l[0] : {}
	if (variable_struct_names_count(_p) == 0) _c.ajustes = true
	var _ancho = repara_dato(_p, "size")
	if (!repara_num(_ancho)) _ancho = clamp(ceil((_maxx + 192) / 16) * 16, 1152, 9216)
	if (_estilo == -1) _estilo = 0
	var _d = { user: string(global.my1), etiqueta1: -1, etiqueta2: -1, apariencia: _estilo, estilo_3dw: 0, entorno: "ground", cronometro: 300, autoavance: 0, modo_noche: 0,
		ground2: 400, ground3_x: _ancho - 160, ground3_y: 400, size: _ancho, water_level: 416, water_level_limit: 416, water_level_speed: 0.2, date: "", time: "",
		condiciones: 0, condiciones_type: 0, condiciones_object: 0, condiciones_count: 0, ds_s: 0, meteorites: 0, description: "" }
	_k = variable_struct_get_names(_d)
	for (i = 0; i < array_length(_k); i++)
	{
		var _v = repara_dato(_p, _k[i]), _w = variable_struct_get(_d, _k[i])
		if (is_string(_w) ? !is_string(_v) : !repara_num(_v)) variable_struct_set(_p, _k[i], _w)
	}
	if (_p.user == "") { _p.user = string(global.my1); _c.ajustes = true }
	_a.AJUSTES = [_p]
}

function repara_dato(_s, _k) { return variable_struct_exists(_s, _k) ? variable_struct_get(_s, _k) : undefined }

// Intenta arreglar _archivo y lo guarda en _destino. Devuelve { ok, piezas, fuera }
function nivel_repara(_archivo, _destino) {
	var _c = { ok: false, piezas: 0, fuera: 0, ajustes: false }, _w = repara_lee(_archivo)
	if (is_undefined(_w)) return _c
	if (repara_es_struct(_w, "S0"))
	{
		// De la 3.5.1: el conversor ya rellena lo que falta
		var _m = swe_351_a_openwe(json_stringify(_w))
		if (!swe_351_es_mapa(_m)) return _c
		_w = json_parse(json_encode(_m))
		// El suelo de la 3.5.1 se recalcula al abrirlo
		ds_map_destroy(_m)
	}
	if (!repara_es_struct(_w, "MAIN")) return _c
	repara_area(_w.MAIN, _c)
	// La zona 2, solo si tiene algo
	var _sub = repara_dato(_w, "SUB1"), _hay = false
	if (is_struct(_sub))
	{
		var _l = REP_LISTAS
		for (var i = 0; i < array_length(_l); i++)
		{
			var _q = repara_dato(_sub, _l[i])
			if (is_array(_q) && array_length(_q) > 0) { _hay = true; break }
		}
	}
	if (_hay) repara_area(_sub, _c); else _sub = { AJUSTES: [] }
	_w.SUB1 = _sub
	if (_c.piezas == 0) return _c
	var _t = base64_encode(json_stringify(_w))
	SaveStringToFile(_destino, _t + sha1_string_utf8_hmac(global.drez, _t))
	// Y se comprueba que ahora sí se puede abrir
	var _p = LoadJSONFromFile(_destino)
	_c.ok = !nivel_roto(_p)
	if (swe_351_es_mapa(_p)) ds_map_destroy(_p)
	return _c
}

// Nombre libre para la copia arreglada
function repara_nombre(_nombre) {
	var _b = string_copy(_nombre, 1, string_length(_nombre) - 4) + tr(" (reparado)", " (repaired)", " (reparado)", " (riparato)", "（已修复）"), _n = _b + ".swe", i = 2
	while (file_exists(global.directorio + _n)) { _n = _b + " " + string(i) + ".swe"; i++ }
	return _n
}

function repara_texto(_c) {
	var _n = string(_c.piezas)
	if (_c.fuera > 0) return tr("¡Arreglado! Piezas salvadas: ", "Repaired! Parts saved: ", "Consertado! Peças salvas: ", "Riparato! Pezzi salvati: ", "已修复！保留的部件：") + _n + tr(", quitadas: ", ", removed: ", ", removidas: ", ", rimossi: ", "，移除：") + string(_c.fuera)
	return tr("¡Arreglado! Piezas salvadas: ", "Repaired! Parts saved: ", "Consertado! Peças salvas: ", "Riparato! Pezzi salvati: ", "已修复！保留的部件：") + _n
}

function repara_texto_no() {
	return tr("No se ha podido arreglar el nivel", "The level couldn't be repaired", "Não foi possível consertar o nível", "Impossibile riparare il livello", "无法修复该关卡")
}

// Arregla un nivel guardado (o _archivo, que se llamará así) en una copia aparte. Devuelve el nombre de la copia, o "" si no se puede
function repara_guardado(_nombre, _archivo = _nombre) {
	var _n = repara_nombre(_nombre), _c = nivel_repara(global.directorio + _archivo, global.directorio + _n)
	if (!_c.ok)
	{
		if (file_exists(global.directorio + _n)) { if (IS_WEB) web_file_delete(global.directorio + _n); else file_delete(global.directorio + _n) }
		snd3dw_play(snd_wrong, 0, false)
		scr_toast(1, repara_texto_no())
		return ""
	}
	global.repara_aviso = repara_texto(_c)
	return _n
}

// "El nivel está dañado. ¿Intentar arreglarlo?" _accion = función que se ejecuta con Sí
function repara_pregunta(_accion) {
	if (instance_exists(obj_ventana_verificar)) exit
	with (instance_create_depth(0, 0, -1000, obj_ventana_verificar))
	{
		texto = tr("El nivel está dañado y no se puede abrir.\n¿Quieres intentar arreglarlo automáticamente?", "This level is damaged and can't be opened.\nDo you want to try to repair it automatically?",
			"O nível está danificado e não pode ser aberto.\nQuer tentar consertá-lo automaticamente?", "Il livello è danneggiato e non si può aprire.\nVuoi provare a ripararlo automaticamente?", "该关卡已损坏，无法打开。\n要尝试自动修复吗？")
		accion = _accion
	}
	snd3dw_play(snd_open_windows, 0, false)
}
