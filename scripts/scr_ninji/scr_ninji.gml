// Contrarrelojes Ninji (como los de SMM2): un nivel por semana; tu recorrido queda guardado y los demás lo
// ven como un ninji que corre con ellos.
// Un recorrido es una muestra cada décima de segundo: [x, y de los pies, zona]. Viaja como texto: dos letras por
// muestra (lo que se ha movido, de -40 a 40) o "!x,y,zona;" cuando salta más lejos.
#macro NJ_MS 100
#macro NJ_MAX 3000
function nj_iniciar() {
	global.nj_activo = 0      // se está corriendo una contrarreloj
	global.nj_abrir = 0
	global.nj_semana = 0
	global.nj_fantasmas = []
	global.nj_rec = []
	global.nj_res = undefined // lo que contestó el servidor al último tiempo: { ms, record, pos }
	global.nj_req = -1
	global.nj_mejor = 0       // tu mejor tiempo
}
function nj_texto(_r) {
	var _s = "", _x = 0, _y = 0, _z = -9
	for (var _i = 0; _i < array_length(_r); _i++)
	{
		var _m = _r[_i], _dx = _m[0] - _x, _dy = _m[1] - _y
		if (_m[2] != _z || abs(_dx) > 40 || abs(_dy) > 40) _s += "!" + string(_m[0]) + "," + string(_m[1]) + "," + string(_m[2]) + ";"
		else _s += chr(80 + _dx) + chr(80 + _dy)
		_x = _m[0]
		_y = _m[1]
		_z = _m[2]
	}
	return _s;
}
function nj_lee(_s) {
	var _r = [], _n = string_length(_s), _i = 1, _x = 0, _y = 0, _z = 0
	while (_i <= _n && array_length(_r) < NJ_MAX)
	{
		if (string_char_at(_s, _i) == "!")
		{
			var _v = [0, 0, 0], _ok = true
			_i++
			for (var _k = 0; _k < 3; _k++)
			{
				var _t = ""
				while (_i <= _n && string_pos(string_char_at(_s, _i), "-0123456789") > 0) { _t += string_char_at(_s, _i); _i++ }
				if (string_digits(_t) == "") _ok = false
				else _v[_k] = real(_t)
				_i++
			}
			if (!_ok) break
			_x = _v[0]; _y = _v[1]; _z = _v[2]
		}
		else
		{
			if (_i + 1 > _n) break
			_x += ord(string_char_at(_s, _i)) - 80
			_y += ord(string_char_at(_s, _i + 1)) - 80
			_i += 2
		}
		array_push(_r, [_x, _y, _z])
	}
	return _r;
}
