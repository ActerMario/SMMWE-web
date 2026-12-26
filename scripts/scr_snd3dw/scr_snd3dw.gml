// Música y efectos de 3D World en las versiones nativas (APK, Windows).
// En la web esto lo hace tools/fix_audio_3dw.py parcheando el runtime HTML5, así que aquí
// solo se cambia el sonido cuando no es navegador. Todo el juego llama a snd3dw_* en vez de
// audio_play_sound / audio_is_playing / audio_stop_sound / audio_pause_sound / audio_resume_sound:
// al tocar un sonido con 3D World activo suena su s3dw_*, y al preguntar o parar el original
// también cuenta el s3dw_*, para que el resto del código siga funcionando igual.

/// El s3dw_ de un sonido (o -1). Se busca por el nombre: en las versiones nativas los sonidos son
/// referencias (no números, is_real da false), así que no sirve un array por índice. Se guarda en
/// un struct por nombre para no buscarlo cada vez.
function snd3dw_de(_s, _pre = "s3dw_") {
	if (os_browser != browser_not_a_browser) return -1
	if (!variable_global_exists("snd3dw_cache")) global.snd3dw_cache = {}
	if (is_undefined(_s) || is_string(_s) || is_struct(_s) || is_array(_s)) return -1
	if (!audio_exists(_s)) return -1
	var _nm = audio_get_name(_s)
	if (!is_string(_nm) || _nm == "") return -1
	var _t = global.snd3dw_cache[$ _pre + _nm]
	if (is_undefined(_t))
	{
		_t = asset_get_index(_pre + _nm)
		global.snd3dw_cache[$ _pre + _nm] = _t
		if (_t != -1) show_debug_message("snd3dw: " + _nm + " -> " + _pre + _nm)
	}
	return _t
}

function snd3dw_activo() {
	return variable_global_exists("e3dw_activo") && global.e3dw_activo;
}

// Lo mismo con Newer (scr_newer): sus sonidos son los snw_*
function snd3dw_play(_s, _prio, _loop, _gain = 1, _off = 0, _pitch = 1) {
	var _t = -1, _clave = string(_s);
	if (snd3dw_activo()) _t = snd3dw_de(_s);
	else if (newer_es()) _t = snd3dw_de(_s, "snw_");
	if (_t != -1) _s = _t;
	var _mus = musica_es(_clave, _s, _prio, _loop)   // la música tiene su propio volumen en Ajustes (3.6.0)
	var _v = audio_play_sound(_s, _prio, _loop, _mus ? _gain * global.vol_musica : _gain, _off, _pitch);
	if (_mus) array_push(global.musica_voces, [_v, _gain])
	if (_loop)   // para saber luego por dónde va la canción (musica_segundo)
	{
		if (!variable_global_exists("bucle_voz")) global.bucle_voz = {}
		global.bucle_voz[$ _clave] = _v
		var _bu = sfx_bucle(_s)   // las canciones con entrada vuelven a empezar después de ella
		if (_bu > 0) audio_sound_loop_start(_v, _bu)
	}
	return _v;
}

/// ¿Es música (y no un efecto en bucle)? Las canciones se ponen con prioridad 99 o con el nombre "music"
function musica_es(_clave, _s, _prio, _loop) {
	if (!variable_global_exists("vol_musica")) { global.vol_musica = 1; global.musica_voces = [] }
	if (_prio >= 99) return true;
	if (!variable_global_exists("musica_nom")) global.musica_nom = {}
	var _r = global.musica_nom[$ _clave]
	if (is_undefined(_r))
	{
		var _n = audio_get_name(_s)
		_r = is_string(_n) && (string_pos("music", _n) > 0 || string_pos("bgm_", _n) == 1)
		global.musica_nom[$ _clave] = _r
	}
	return _r || (_loop && instance_exists(obj_levelmanager) && string(obj_levelmanager.levelmusic) == _clave);
}
/// Cambia el volumen de la música, también el de la que ya está sonando
function musica_volumen(_v) {
	global.vol_musica = _v
	for (var i = array_length(global.musica_voces) - 1; i >= 0; i--)
	{
		var _m = global.musica_voces[i]
		if (audio_is_playing(_m[0])) audio_sound_gain(_m[0], _m[1] * _v, 0)
		else array_delete(global.musica_voces, i, 1)
	}
}

/// Por qué segundo va una canción que está sonando; si no suena, por dónde iría la última que se guardó
function musica_segundo(_s) {
	var _p = -1
	if (variable_global_exists("bucle_voz"))
	{
		var _v = global.bucle_voz[$ string(_s)]
		if (!is_undefined(_v) && audio_is_playing(_v)) _p = audio_sound_get_track_position(_v)
	}
	if (_p < 0)
	{
		_p = 0
		if (variable_global_exists("musica_seg")) _p = global.musica_seg + (current_time - global.musica_seg_t) / 1000
	}
	global.musica_seg = _p
	global.musica_seg_t = current_time
	return _p
}

/// Pone una canción en bucle por el segundo que se le diga (si dura menos, da la vuelta)
function musica_desde(_s, _seg) {
	var _v = snd3dw_play(_s, 99, true)
	var _dur = audio_sound_length(_v)
	if (_dur > 0 && _seg > 0) audio_sound_set_track_position(_v, _seg mod _dur)
	return _v
}

function snd3dw_playing(_s) {
	if (audio_is_playing(_s)) return true;
	var _t = snd3dw_de(_s), _u = snd3dw_de(_s, "snw_");
	return (_t != -1 && audio_is_playing(_t)) || (_u != -1 && audio_is_playing(_u));
}

function snd3dw_stop(_s) {
	audio_stop_sound(_s);
	var _t = snd3dw_de(_s), _u = snd3dw_de(_s, "snw_");
	if (_t != -1) audio_stop_sound(_t);
	if (_u != -1) audio_stop_sound(_u);
}

function snd3dw_pause(_s) {
	audio_pause_sound(_s);
	var _t = snd3dw_de(_s), _u = snd3dw_de(_s, "snw_");
	if (_t != -1) audio_pause_sound(_t);
	if (_u != -1) audio_pause_sound(_u);
}

function snd3dw_resume(_s) {
	audio_resume_sound(_s);
	var _t = snd3dw_de(_s), _u = snd3dw_de(_s, "snw_");
	if (_t != -1) audio_resume_sound(_t);
	if (_u != -1) audio_resume_sound(_u);
}
