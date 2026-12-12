// Música y efectos de 3D World en las versiones nativas (APK, Windows).
// En la web esto lo hace tools/fix_audio_3dw.py parcheando el runtime HTML5, así que aquí
// solo se cambia el sonido cuando no es navegador. Todo el juego llama a snd3dw_* en vez de
// audio_play_sound / audio_is_playing / audio_stop_sound / audio_pause_sound / audio_resume_sound:
// al tocar un sonido con 3D World activo suena su s3dw_*, y al preguntar o parar el original
// también cuenta el s3dw_*, para que el resto del código siga funcionando igual.

/// El s3dw_ de un sonido (o -1). Se busca por el nombre: en las versiones nativas los sonidos son
/// referencias (no números, is_real da false), así que no sirve un array por índice. Se guarda en
/// un struct por nombre para no buscarlo cada vez.
function snd3dw_de(_s) {
	if (os_browser != browser_not_a_browser) return -1
	if (!variable_global_exists("snd3dw_cache")) global.snd3dw_cache = {}
	if (is_undefined(_s) || is_string(_s) || is_struct(_s) || is_array(_s)) return -1
	if (!audio_exists(_s)) return -1
	var _nm = audio_get_name(_s)
	if (!is_string(_nm) || _nm == "") return -1
	var _t = global.snd3dw_cache[$ _nm]
	if (is_undefined(_t))
	{
		_t = asset_get_index("s3dw_" + _nm)
		global.snd3dw_cache[$ _nm] = _t
		if (_t != -1) show_debug_message("snd3dw: " + _nm + " -> s3dw_" + _nm)
	}
	return _t
}

function snd3dw_activo() {
	return variable_global_exists("e3dw_activo") && global.e3dw_activo;
}

function snd3dw_play(_s, _prio, _loop, _gain = 1, _off = 0, _pitch = 1) {
	if (snd3dw_activo())
	{
		var _t = snd3dw_de(_s);
		if (_t != -1) _s = _t;
	}
	return audio_play_sound(_s, _prio, _loop, _gain, _off, _pitch);
}

function snd3dw_playing(_s) {
	if (audio_is_playing(_s)) return true;
	var _t = snd3dw_de(_s);
	return (_t != -1 && audio_is_playing(_t));
}

function snd3dw_stop(_s) {
	audio_stop_sound(_s);
	var _t = snd3dw_de(_s);
	if (_t != -1) audio_stop_sound(_t);
}

function snd3dw_pause(_s) {
	audio_pause_sound(_s);
	var _t = snd3dw_de(_s);
	if (_t != -1) audio_pause_sound(_t);
}

function snd3dw_resume(_s) {
	audio_resume_sound(_s);
	var _t = snd3dw_de(_s);
	if (_t != -1) audio_resume_sound(_t);
}
