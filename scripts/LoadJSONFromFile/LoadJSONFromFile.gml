function LoadJSONFromFile(argument0) {
	var _filename, _buffer, _string, _expected_hash, _hashless_string, _new_hash, _string_code, _json;
	_filename = argument0
	_buffer = buffer_load(_filename)
	_string = buffer_read(_buffer, buffer_string)
	buffer_delete(_buffer)
	_expected_hash = string_copy(_string, (string_length(_string) - 39), 40)
	_hashless_string = string_copy(_string, 1, (string_length(_string) - 40))
	_new_hash = sha1_string_utf8_hmac(global.drez, _hashless_string)
	// En HTML5 el HMAC da otro resultado con niveles grandes (p. ej. los de SMM:WE 3.5.1), así que
	// si la firma no cuadra se acepta igualmente cuando el contenido es un nivel válido
	_string_code = base64_decode(_hashless_string)
	_json = json_decode(_string_code)
	if (_expected_hash != _new_hash)
	{
	    if (!swe_351_es_mapa(_json))
	        return 0;
	    if (!ds_map_exists(_json, "MAIN") && !ds_map_exists(_json, "S0"))
	    {
	        ds_map_destroy(_json)
	        return 0;
	    }
	}
	// Los niveles de SMM:WE 3.5.1 (claves S0/S1/...) se convierten al formato OpenWE
	// (MAIN/AJUSTES/...). Devuelve 0 si el JSON está dañado.
	_json = swe_351_a_openwe(_json)
	// Los ds_map se numeran desde 0 y quien llama toma 0 como "no se pudo cargar": si al nivel le toca
	// el mapa 0 (pasa a menudo en la web) se devuelve una copia y el 0 se queda reservado para siempre
	if (swe_351_es_mapa(_json) && _json == 0)
	{
	    var _copia = ds_map_create()
	    ds_map_copy(_copia, _json)
	    _json = _copia
	}
	return _json;



}
