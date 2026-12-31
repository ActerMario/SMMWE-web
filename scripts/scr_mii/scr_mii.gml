// ---------- Tu Mii (Niveles Mundiales → Maker → Mii) ----------
// Un Mii son 46 números (el orden de Mii Studio) y el gorro (el 47). Se dibuja aquí mismo, en 3D: scr_mii3d.
// Va con la ropa del personaje: detrás del último número, como decimales que las versiones de antes no notan.
#macro MII_N 46
#macro MII_BARBA_C 0
#macro MII_BARBA 1
#macro MII_PESO 2
#macro MII_OJO_ASP 3
#macro MII_OJO_C 4
#macro MII_OJO_GIRO 5
#macro MII_OJO_TAM 6
#macro MII_OJO 7
#macro MII_OJO_X 8
#macro MII_OJO_Y 9
#macro MII_CEJA_ASP 10
#macro MII_CEJA_C 11
#macro MII_CEJA_GIRO 12
#macro MII_CEJA_TAM 13
#macro MII_CEJA 14
#macro MII_CEJA_X 15
#macro MII_CEJA_Y 16
#macro MII_PIEL 17
#macro MII_MAQUI 18
#macro MII_CARA 19
#macro MII_ARRUGA 20
#macro MII_COLOR 21
#macro MII_GENERO 22
#macro MII_GAFAS_C 23
#macro MII_GAFAS_TAM 24
#macro MII_GAFAS 25
#macro MII_GAFAS_Y 26
#macro MII_PELO_C 27
#macro MII_PELO_GIRO 28
#macro MII_PELO 29
#macro MII_ALTO 30
#macro MII_LUNAR_TAM 31
#macro MII_LUNAR 32
#macro MII_LUNAR_X 33
#macro MII_LUNAR_Y 34
#macro MII_BOCA_ASP 35
#macro MII_BOCA_C 36
#macro MII_BOCA_TAM 37
#macro MII_BOCA 38
#macro MII_BOCA_Y 39
#macro MII_BIGOTE_TAM 40
#macro MII_BIGOTE 41
#macro MII_BIGOTE_Y 42
#macro MII_NARIZ_TAM 43
#macro MII_NARIZ 44
#macro MII_NARIZ_Y 45
#macro MII_GORRO 46              // 0 ninguno, 1-32 los de Super Mario Maker 2
#macro MII_CAMISA 47             // la ropa de Super Mario Maker 2: 0 la del color del Mii, 1-33 camisetas
#macro MII_PANTALON 48           // 0 los de siempre, 1-21
#macro MII_TRAJE 49              // 0 ninguno, 1-28 (tapa la camiseta y el pantalón)
#macro MII_PANTALON_C 50         // color de los de siempre: 0 el suyo, 1-12 los del Mii
#macro MII_T 51                  // cuántos números son en total

function mii_ini()
{
	if (variable_global_exists("mii_max")) exit
	global.mii = undefined      // los 47 números, o undefined si no tienes
	global.mii_cod = ds_map_create()
	global.mii_usar = 0         // 1 = sales con tu Mii en Niveles Mundiales
	global.mii_tapado = false   // cambiando la ropa o la cara de Mario se ve a Mario
	global.mii_img = ds_map_create()
	global.mii_max = [99, 5, 127, 6, 99, 7, 7, 59, 12, 18, 6, 99, 11, 8, 23, 12, 18, 9, 11, 11, 11, 11, 1, 99, 7, 8, 20, 99, 1, 131, 127, 8, 1, 16, 30, 6, 99, 8, 35, 18, 8, 5, 16, 8, 17, 18, 32, 33, 21, 28, 12]
}
function mii_defecto()
{
	return [8, 0, 64, 3, 8, 4, 4, 2, 2, 12, 3, 1, 6, 4, 6, 2, 10, 0, 0, 0, 0, 0, 0, 8, 4, 0, 10, 1, 0, 33, 64, 4, 0, 2, 20, 3, 19, 4, 23, 13, 4, 0, 10, 4, 1, 9, 0, 0, 0, 0, 0]
}
// Un Mii al azar (las partes en su sitio normal, para que salga una cara)
function mii_azar()
{
	var _m = mii_defecto(), _pelo = choose(1, 2, 3, 4, 5, 6, 8), _g = irandom(1)
	_m[MII_GENERO] = _g
	_m[MII_CARA] = irandom(11)
	_m[MII_PIEL] = irandom(5)
	_m[MII_PELO] = irandom(131)
	_m[MII_PELO_GIRO] = irandom(1)
	_m[MII_PELO_C] = _pelo
	_m[MII_CEJA_C] = _pelo
	_m[MII_BARBA_C] = _pelo
	_m[MII_CEJA] = irandom(23)
	_m[MII_OJO] = irandom(59)
	_m[MII_OJO_C] = 8 + irandom(5)
	_m[MII_NARIZ] = irandom(17)
	_m[MII_BOCA] = irandom(35)
	_m[MII_BOCA_C] = 19 + irandom(4)
	_m[MII_COLOR] = irandom(11)
	_m[MII_PANTALON_C] = irandom(12)
	_m[MII_ALTO] = 30 + irandom(70)
	_m[MII_PESO] = 30 + irandom(70)
	if (irandom(4) == 0) _m[MII_GAFAS] = 1 + irandom(7)
	if (irandom(6) == 0) _m[MII_LUNAR] = 1
	if (irandom(5) == 0) _m[MII_ARRUGA] = irandom(11)
	if (irandom(5) == 0) _m[MII_MAQUI] = irandom(11)
	if (_g == 0 && irandom(4) == 0) { _m[MII_BIGOTE] = irandom(5); _m[MII_BARBA] = irandom(5) }
	if (irandom(3) == 0) _m[MII_GORRO] = 1 + irandom(31)
	if (irandom(3) == 0) _m[MII_TRAJE] = 1 + irandom(27)
	else
	{
		if (irandom(3) > 0) _m[MII_CAMISA] = 1 + irandom(32)
		if (irandom(3) > 0) _m[MII_PANTALON] = 1 + irandom(20)
	}
	return _m
}
function mii_hex2(_v)
{
	var _d = "0123456789abcdef"
	return string_char_at(_d, (_v div 16) + 1) + string_char_at(_d, (_v mod 16) + 1)
}
// Código: el de Mii Studio (47 bytes: cada uno mezclado con el anterior) y uno más por el gorro y cada prenda
function mii_codigo(_m)
{
	var _s = "00", _p = 0
	for (var i = 0; i < MII_T; i++)
	{
		_p = (7 + (_m[i] ^ _p)) & 255
		_s += mii_hex2(_p)
	}
	return _s
}
// Lo que se pega detrás del último número de la ropa: ".", 18 ceros (el número sigue valiendo lo mismo), si se usa y el Mii
function mii_sufijo()
{
	mii_ini()
	if (is_undefined(global.mii)) return ""
	var _s = ".000000000000000000" + string(global.mii_usar)
	for (var i = 0; i < MII_N; i++)
	{
		var _e = global.mii[i]   // el gorro y la ropa van subidos a números pequeños: así el servidor no cambia
		if (i == MII_GENERO) _e += global.mii[MII_GORRO] * 2
		else if (i == MII_COLOR) _e += global.mii[MII_CAMISA] * 12
		else if (i == MII_PELO_GIRO) _e += (global.mii[MII_PANTALON] + global.mii[MII_PANTALON_C] * 22) * 2
		else if (i == MII_LUNAR) _e += global.mii[MII_TRAJE] * 2
		var _n = string(_e)
		while (string_length(_n) < 3) _n = "0" + _n
		_s += _n
	}
	return _s
}
// Texto de la ropa → [se usa, los 46 números], o undefined si no lleva Mii
function mii_de_texto(_s)
{
	mii_ini()
	if (!is_string(_s)) return undefined
	var _p = string_pos(".000000000000000000", _s)
	if (_p == 0 || string_length(_s) < _p + 19 + MII_N * 3) return undefined
	var _m = mii_defecto()
	try
	{
		for (var i = 0; i < MII_N; i++)
		{
			var _v = real(string_copy(_s, _p + 20 + i * 3, 3))
			if (i == MII_GENERO) { _m[MII_GORRO] = clamp(_v div 2, 0, 32); _v = _v mod 2 }
			else if (i == MII_COLOR) { _m[MII_CAMISA] = clamp(_v div 12, 0, 33); _v = _v mod 12 }
			else if (i == MII_PELO_GIRO) { _m[MII_PANTALON] = (_v div 2) mod 22; _m[MII_PANTALON_C] = clamp(_v div 44, 0, 12); _v = _v mod 2 }
			else if (i == MII_LUNAR) { _m[MII_TRAJE] = clamp(_v div 2, 0, 28); _v = _v mod 2 }
			_m[i] = clamp(_v, 0, global.mii_max[i])
		}
		return [(string_char_at(_s, _p + 19) == "1") ? 1 : 0, _m]
	}
	catch (_e) { }
	return undefined
}
// El tuyo, del archivo o de la cuenta (si no lleva, se queda el que haya)
function mii_lee(_s)
{
	var _r = mii_de_texto(_s)
	if (is_undefined(_r)) exit
	global.mii_usar = _r[0]
	global.mii = _r[1]
}
// Código del Mii con el que sale quien lleva esta ropa ("" si va con su personaje)
function mii_de_ropa(_ropa)
{
	mii_ini()
	if (_ropa == global.nm_ropa)
	{
		if (global.mii_usar != 1 || (global.mii_tapado && instance_exists(obj_online_mundo)) || is_undefined(global.mii)) return ""
		return mii_codigo(global.mii)
	}
	return (array_length(_ropa) > 23) ? _ropa[23] : ""
}

// Código → los 47 números
function mii_de_codigo(_cod)
{
	if (ds_map_exists(global.mii_cod, _cod)) return ds_map_find_value(global.mii_cod, _cod)
	if (ds_map_size(global.mii_cod) > 300) ds_map_clear(global.mii_cod)
	var _m = mii_defecto(), _p = 0, _d = "0123456789abcdef"
	for (var i = 0; i < MII_T && string_length(_cod) >= 4 + i * 2; i++)
	{
		var _v = (string_pos(string_char_at(_cod, 3 + i * 2), _d) - 1) * 16 + string_pos(string_char_at(_cod, 4 + i * 2), _d) - 1
		_m[i] = clamp(((_v - 7 + 256) mod 256) ^ _p, 0, global.mii_max[i])
		_p = _v
	}
	ds_map_add(global.mii_cod, _cod, _m)
	return _m
}

// ---- Dibujarlo (en 3D: scr_mii3d) ----
// Cabezas pequeñas (listas, fotos, tu icono): se dibujan una vez y se guardan. Hueco de _w x _h con la esquina en (_x, _y)
function mii_dibujar_cara(_cod, _x, _y, _w, _h)
{
	m3_ini()
	if (!m3_listo()) return true
	var _d = global.hd ? 2 : 1, _k = _cod + "_" + string(_w) + "_" + string(_h) + "_" + string(_d), _s = -1
	if (ds_map_exists(global.mii_img, _k)) _s = ds_map_find_value(global.mii_img, _k)
	else
	{
		var _m = mii_de_codigo(_cod), _gr = _m[MII_GORRO]
		if (_gr > 0) { if (!m3_esta((_gr <= 16) ? global.m3.gor0 : global.m3.gor1, 256)) return true }
		if (ds_map_size(global.mii_img) > 240) mii_vaciar()
		var _pw = round(_w * _d), _ph = round(_h * _d), _e = min(_pw / 7.6, _ph / ((_gr > 0) ? 8.9 : 7.5)), _ca = m3_cara_de(_m, _cod, false), _sf = surface_create(_pw, _ph)
		surface_set_target(_sf)
		draw_clear_alpha(c_black, 0)
		m3_modelo(_m, _ca, _pw / 2, _ph, _e, 0, 0, 0, 0)
		surface_reset_target()
		_s = sprite_create_from_surface(_sf, 0, 0, _pw, _ph, false, false, 0, 0)
		surface_free(_sf)
		ds_map_add(global.mii_img, _k, _s)
	}
	draw_sprite_ext(_s, 0, _x, _y, 1 / _d, 1 / _d, 0, c_white, 1)
	return true
}
function mii_vaciar()
{
	var _k = ds_map_find_first(global.mii_img)
	while (!is_undefined(_k))
	{
		var _s = ds_map_find_value(global.mii_img, _k)
		if (sprite_exists(_s)) sprite_delete(_s)
		_k = ds_map_find_next(global.mii_img, _k)
	}
	ds_map_clear(global.mii_img)
}
// Cuerpo entero, animado, de _alto píxeles (un Mii normal): (_x, _y) = entre los pies. Los grandes se pueden girar (m3_girar_paso)
function mii_dibujar_cuerpo(_cod, _x, _y, _alto)
{
	m3_ini()
	if (!m3_listo()) return true
	var _d = global.hd ? 2 : 1, _m = mii_de_codigo(_cod), _t = ceil(_alto * 0.9) * 2 * _d, _e = 1, _yaw = 0, _pit = 0, _zo = 1, _sm = global.m3.sf
	if (_alto > 90)
	{
		array_push(global.m3_zonas, [_x - _alto * 0.42, _y - _alto * 1.12, _x + _alto * 0.42, _y + 4, global.m3_zoom])
		if (global.m3_zoom) _zo = global.m3_giro.zoom
		global.m3_zoom = false
		_yaw = global.m3_giro.yaw
		_pit = global.m3_giro.pit
	}
	// los muy altos (o con gorro) se dibujan un poco más pequeños para que quepan
	var _total = (_m[MII_ALTO] * 0.77 / 128 + 0.5) * 7.57 + 6.7 + ((_m[MII_GORRO] > 0) ? 1.4 : 0)
	var _mesa = (_alto > 90 && global.m3_mesa)   // la peana de SMM2, vista un poco desde arriba
	global.m3_mesa = false
	if (_mesa) _pit += 10
	_e = _alto * _d / max(13.4, _total / ((_alto > 90) ? 1.12 : 1.04))
	// Al acercarlo, el centro sube del cuerpo a la cabeza
	var _cen = _alto * _d / 2 / _e
	_cen = lerp(_cen, _total - 3.6, clamp((_zo - 1) / 1.4, 0, 1))
	_e *= _zo
	m3_postura()
	var _ca = m3_cara_de(_m, _cod, (current_time mod 3700) < 130), _s = ds_map_exists(_sm, _t) ? ds_map_find_value(_sm, _t) : -1
	if (_s == -1 || !surface_exists(_s))
	{
		_s = surface_create(_t, _t)
		ds_map_replace(_sm, _t, _s)
	}
	surface_set_target(_s)
	draw_clear_alpha(c_black, 0)
	m3_modelo(_m, _ca, _t / 2, _t / 2, _e, _cen, _yaw, _pit, 1, _mesa ? _alto * _zo * _d / 13.4 * 0.685 / _e : 0)
	surface_reset_target()
	if (_zo > 1)   // (acercado, solo lo que cabe en su recuadro)
	{
		var _rw = floor(_alto * 0.67) * _d, _r1 = floor(_alto * 0.62) * _d, _r2 = floor(_alto * 0.54) * _d
		draw_surface_part_ext(_s, _t / 2 - _rw, _t / 2 - _r1, _rw * 2, _r1 + _r2, round(_x * _d) / _d - _rw / _d, round((_y - _alto / 2) * _d) / _d - _r1 / _d, 1 / _d, 1 / _d, c_white, 1)
		return true
	}
	draw_surface_ext(_s, round(_x * _d) / _d - _t / _d / 2, round((_y - _alto / 2) * _d) / _d - _t / _d / 2, 1 / _d, 1 / _d, 0, c_white, 1)
	return true
}

// ---- Importar: código de Mii Studio, CharInfo (Switch) o FFSD (Wii U y 3DS), en hexadecimal o base64 ----
function mii_bytes(_s)
{
	_s = string_replace_all(string_replace_all(string_replace_all(string_replace_all(_s, " ", ""), "\n", ""), "\r", ""), "\t", "")
	var _p = string_pos("data=", _s)
	if (_p > 0)
	{
		_s = string_delete(_s, 1, _p + 4)
		_p = string_pos("&", _s)
		if (_p > 0) _s = string_copy(_s, 1, _p - 1)
	}
	var _n = string_length(_s), _b = [], _mi = string_lower(_s), _hex = (_n >= 92 && _n mod 2 == 0)
	for (var i = 1; i <= _n && _hex; i++) if (string_pos(string_char_at(_mi, i), "0123456789abcdef") == 0) _hex = false
	if (_hex)
	{
		for (var i = 1; i < _n; i += 2)
			array_push(_b, (string_pos(string_char_at(_mi, i), "0123456789abcdef") - 1) * 16 + string_pos(string_char_at(_mi, i + 1), "0123456789abcdef") - 1)
		return _b
	}
	var _l = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", _ac = 0, _bi = 0
	for (var i = 1; i <= _n; i++)
	{
		var _c = string_char_at(_s, i)
		if (_c == "=") break
		if (_c == "-") _c = "+"
		if (_c == "_") _c = "/"
		var _v = string_pos(_c, _l) - 1
		if (_v < 0) return []
		_ac = (_ac * 64 + _v) mod 65536
		_bi += 6
		if (_bi >= 8)
		{
			_bi -= 8
			var _pot = power(2, _bi)
			array_push(_b, (_ac div _pot) mod 256)
			_ac = _ac mod _pot
		}
	}
	return _b
}
function mii_trozo(_v, _desde, _n) { return (_v div power(2, _desde)) mod power(2, _n) }
function mii_importar(_s)
{
	mii_ini()
	var _b = mii_bytes(_s), _n = array_length(_b), _m = mii_defecto()
	if (_n == 46) array_copy(_m, 0, _b, 0, 46)
	else if (_n == 47)
	{
		var _p = _b[0]
		for (var i = 0; i < 46; i++)
		{
			_m[i] = ((_b[i + 1] - 7 + 256) mod 256) ^ _p
			_p = _b[i + 1]
		}
	}
	else if (_n == 88)
	{
		// CharInfo: los mismos números en otro orden
		var _o = [MII_COLOR, MII_GENERO, MII_ALTO, MII_PESO, -1, -1, MII_CARA, MII_PIEL, MII_ARRUGA, MII_MAQUI, MII_PELO, MII_PELO_C, MII_PELO_GIRO,
			MII_OJO, MII_OJO_C, MII_OJO_TAM, MII_OJO_ASP, MII_OJO_GIRO, MII_OJO_X, MII_OJO_Y, MII_CEJA, MII_CEJA_C, MII_CEJA_TAM, MII_CEJA_ASP, MII_CEJA_GIRO, MII_CEJA_X, MII_CEJA_Y,
			MII_NARIZ, MII_NARIZ_TAM, MII_NARIZ_Y, MII_BOCA, MII_BOCA_C, MII_BOCA_TAM, MII_BOCA_ASP, MII_BOCA_Y, MII_BARBA_C, MII_BARBA, MII_BIGOTE, MII_BIGOTE_TAM, MII_BIGOTE_Y,
			MII_GAFAS, MII_GAFAS_C, MII_GAFAS_TAM, MII_GAFAS_Y, MII_LUNAR, MII_LUNAR_TAM, MII_LUNAR_X, MII_LUNAR_Y]
		for (var i = 0; i < array_length(_o); i++) if (_o[i] >= 0) _m[_o[i]] = _b[39 + i]
	}
	else if (_n >= 72 && _n <= 96)
	{
		// FFSD: los números van apretados por bits; los colores, con los de la Wii U
		var _pc = [8, 1, 2, 3, 4, 5, 6, 7], _gc = [8, 14, 15, 16, 17, 18, 0, 0]
		var _fl = _b[24] + _b[25] * 256, _oj = _b[52] + _b[53] * 256 + _b[54] * 65536 + _b[55] * 16777216, _ce = _b[56] + _b[57] * 256 + _b[58] * 65536 + _b[59] * 16777216
		var _na = _b[60] + _b[61] * 256, _bo = _b[62] + _b[63] * 256, _b2 = _b[64] + _b[65] * 256, _ba = _b[66] + _b[67] * 256, _ga = _b[68] + _b[69] * 256, _lu = _b[70] + _b[71] * 256
		_m[MII_GENERO] = mii_trozo(_fl, 0, 1); _m[MII_COLOR] = mii_trozo(_fl, 10, 4)
		_m[MII_ALTO] = _b[46]; _m[MII_PESO] = _b[47]
		_m[MII_CARA] = mii_trozo(_b[48], 1, 4); _m[MII_PIEL] = mii_trozo(_b[48], 5, 3)
		_m[MII_ARRUGA] = mii_trozo(_b[49], 0, 4); _m[MII_MAQUI] = mii_trozo(_b[49], 4, 4)
		_m[MII_PELO] = _b[50]; _m[MII_PELO_C] = _pc[mii_trozo(_b[51], 0, 3)]; _m[MII_PELO_GIRO] = mii_trozo(_b[51], 3, 1)
		_m[MII_OJO] = mii_trozo(_oj, 0, 6); _m[MII_OJO_C] = 8 + mii_trozo(_oj, 6, 3); _m[MII_OJO_TAM] = mii_trozo(_oj, 9, 4); _m[MII_OJO_ASP] = mii_trozo(_oj, 13, 3)
		_m[MII_OJO_GIRO] = mii_trozo(_oj, 16, 5); _m[MII_OJO_X] = mii_trozo(_oj, 21, 4); _m[MII_OJO_Y] = mii_trozo(_oj, 25, 5)
		_m[MII_CEJA] = mii_trozo(_ce, 0, 5); _m[MII_CEJA_C] = _pc[mii_trozo(_ce, 5, 3)]; _m[MII_CEJA_TAM] = mii_trozo(_ce, 8, 4); _m[MII_CEJA_ASP] = mii_trozo(_ce, 12, 3)
		_m[MII_CEJA_GIRO] = mii_trozo(_ce, 16, 4); _m[MII_CEJA_X] = mii_trozo(_ce, 21, 4); _m[MII_CEJA_Y] = mii_trozo(_ce, 25, 5)
		_m[MII_NARIZ] = mii_trozo(_na, 0, 5); _m[MII_NARIZ_TAM] = mii_trozo(_na, 5, 4); _m[MII_NARIZ_Y] = mii_trozo(_na, 9, 5)
		_m[MII_BOCA] = mii_trozo(_bo, 0, 6); _m[MII_BOCA_C] = 19 + min(4, mii_trozo(_bo, 6, 3)); _m[MII_BOCA_TAM] = mii_trozo(_bo, 9, 4); _m[MII_BOCA_ASP] = mii_trozo(_bo, 13, 3)
		_m[MII_BOCA_Y] = mii_trozo(_b2, 0, 5); _m[MII_BIGOTE] = mii_trozo(_b2, 5, 3)
		_m[MII_BARBA] = mii_trozo(_ba, 0, 3); _m[MII_BARBA_C] = _pc[mii_trozo(_ba, 3, 3)]; _m[MII_BIGOTE_TAM] = mii_trozo(_ba, 6, 4); _m[MII_BIGOTE_Y] = mii_trozo(_ba, 10, 5)
		_m[MII_GAFAS] = mii_trozo(_ga, 0, 4); _m[MII_GAFAS_C] = _gc[mii_trozo(_ga, 4, 3)]; _m[MII_GAFAS_TAM] = mii_trozo(_ga, 7, 4); _m[MII_GAFAS_Y] = mii_trozo(_ga, 11, 5)
		_m[MII_LUNAR] = mii_trozo(_lu, 0, 1); _m[MII_LUNAR_TAM] = mii_trozo(_lu, 1, 4); _m[MII_LUNAR_X] = mii_trozo(_lu, 5, 5); _m[MII_LUNAR_Y] = mii_trozo(_lu, 10, 5)
	}
	else return false
	for (var i = 0; i < MII_N; i++) if (_m[i] > global.mii_max[i]) return false   // no es un Mii
	global.mii = _m
	return true
}

// ---- Editor ----
// Cada pestaña: partes [número, primera opción, cuántas], colores [número, lista] y ajustes [número, icono de menos, icono de más]
function mii_editor_ini()
{
	mii_ini()
	if (variable_global_exists("mii_pest")) exit
	var _pelo = [8, 1, 2, 3, 4, 5, 6, 7]
	var _c = function(_h) { return make_colour_rgb(_h div 65536, (_h div 256) mod 256, _h mod 256) }
	global.mii_rgb = []
	var _co = [0x2d2828, 0x402010, 0x5c180a, 0x7c3a14, 0x787880, 0x4e3e10, 0x885818, 0xd0a04a, 0x000000, 0x6c7070, 0x663c2c, 0x605e30, 0x4654a8, 0x387058, 0x603810, 0xa81008, 0x203068, 0xa86000, 0x787068, 0xd85208, 0xf00c08, 0xf54848, 0xf09a74, 0x8c5040]
	for (var i = 0; i < array_length(_co); i++) global.mii_rgb[i] = _c(_co[i])
	global.mii_rgb_piel = []
	_co = [0xffd3ad, 0xffb66b, 0xde7942, 0xffaa8c, 0xad5129, 0x632c18, 0xffbeA5, 0xffc58f, 0x8c3c23, 0x3c2d23]
	for (var i = 0; i < 10; i++) global.mii_rgb_piel[i] = _c(_co[i])
	global.mii_rgb_ropa = []
	_co = [0xd21e14, 0xff6e19, 0xffd820, 0x78d220, 0x007830, 0x0a48b4, 0x3caade, 0xf55a7d, 0x7328ad, 0x483818, 0xe0e0e0, 0x181814]
	for (var i = 0; i < 12; i++) global.mii_rgb_ropa[i] = _c(_co[i])
	global.mii_pest = [
		{ p: [[MII_CARA, 0, 12], [MII_ARRUGA, 12, 12], [MII_MAQUI, 24, 12]], c: [MII_PIEL], l: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9], a: [] },
		{ p: [[MII_PELO, 36, 132]], c: [MII_PELO_C], l: _pelo, a: [[MII_PELO_GIRO, 10, 11]] },
		{ p: [[MII_CEJA, 168, 24]], c: [MII_CEJA_C], l: _pelo, a: [[MII_CEJA_Y, 0, 1], [MII_CEJA_X, 2, 3], [MII_CEJA_TAM, 4, 5], [MII_CEJA_GIRO, 6, 7], [MII_CEJA_ASP, 8, 9]] },
		{ p: [[MII_OJO, 192, 60]], c: [MII_OJO_C], l: [8, 9, 10, 11, 12, 13], a: [[MII_OJO_Y, 0, 1], [MII_OJO_X, 2, 3], [MII_OJO_TAM, 4, 5], [MII_OJO_GIRO, 6, 7], [MII_OJO_ASP, 8, 9]] },
		{ p: [[MII_NARIZ, 252, 18]], c: [], l: [], a: [[MII_NARIZ_Y, 0, 1], [MII_NARIZ_TAM, 4, 5]] },
		{ p: [[MII_BOCA, 270, 36]], c: [MII_BOCA_C], l: [19, 20, 21, 22, 23], a: [[MII_BOCA_Y, 0, 1], [MII_BOCA_TAM, 4, 5], [MII_BOCA_ASP, 8, 9]] },
		{ p: [[MII_GAFAS, 306, 9]], c: [MII_GAFAS_C], l: [8, 14, 15, 16, 17, 18], a: [[MII_GAFAS_Y, 0, 1], [MII_GAFAS_TAM, 4, 5]] },
		{ p: [[MII_BIGOTE, 315, 6], [MII_BARBA, 321, 6]], c: [MII_BARBA_C], l: _pelo, a: [[MII_BIGOTE_Y, 0, 1], [MII_BIGOTE_TAM, 4, 5]] },
		{ p: [[MII_LUNAR, 327, 2]], c: [], l: [], a: [[MII_LUNAR_Y, 0, 1], [MII_LUNAR_X, 12, 13], [MII_LUNAR_TAM, 4, 5]] },
		{ p: [[MII_GENERO, 329, 2]], c: [MII_COLOR], l: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11], a: [[MII_ALTO, 1, 0], [MII_PESO, 9, 8]] },
		{ p: [[MII_GORRO, 0, 33]], c: [], l: [], a: [] },
		{ p: [[MII_CAMISA, 0, 34]], c: [MII_COLOR], l: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11], a: [] },
		{ p: [[MII_PANTALON, 0, 22]], c: [MII_PANTALON_C], l: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12], a: [] },
		{ p: [[MII_TRAJE, 0, 29]], c: [MII_COLOR], l: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11], a: [] }
	]
}
// Cuántos colores se enseñan: los de la ropa, solo con la lisa puesta
function mii_pest_col(_t)
{
	if (_t == 11 || _t == 13) { if (global.mii[MII_CAMISA] > 0 || global.mii[MII_TRAJE] > 0) return 0 }
	if (_t == 12) { if (global.mii[MII_PANTALON] > 0 || global.mii[MII_TRAJE] > 0) return 0 }
	return array_length(global.mii_pest[_t].l)
}
// Páginas de una pestaña: cada una, [parte, primera opción, cuántas] (12 por página; las listas cortas no se mezclan)
function mii_paginas(_t)
{
	var _r = [], _p = global.mii_pest[_t].p
	for (var i = 0; i < array_length(_p); i++)
		for (var j = 0; j < _p[i][2]; j += 12) array_push(_r, [_p[i], j, min(12, _p[i][2] - j)])
	return _r
}
function mii_color(_q, _v)
{
	if (_q == MII_PIEL) return global.mii_rgb_piel[_v]
	if (_q == MII_COLOR) return global.mii_rgb_ropa[_v]
	if (_q == MII_PANTALON_C) return (_v == 0) ? make_colour_rgb(80, 72, 66) : global.mii_rgb_ropa[_v - 1]
	return global.mii_rgb[min(_v, array_length(global.mii_rgb) - 1)]
}
