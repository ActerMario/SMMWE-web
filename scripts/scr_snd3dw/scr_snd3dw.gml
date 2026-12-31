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
	var _t = -1, _clave = string(_s), _orig = _s;
	sonido_red_pon(_s, _loop)
	if (snd3dw_activo()) _t = snd3dw_de(_s);
	else if (newer_es()) _t = snd3dw_de(_s, "snw_");
	if (_t != -1) _s = _t;
	// Luigi, Toad y Toadette con su voz (vl_, vt_, ve_ + el nombre del sonido)
	if (variable_global_exists("jugador") && global.jugador >= 1 && global.jugador <= 3)
	{
		var _pv = (global.jugador == 1) ? "vl_" : ((global.jugador == 2) ? "vt_" : "ve_");
		var _vz = snd3dw_de(_s, _pv);
		if (_vz == -1) _vz = snd3dw_de(_orig, _pv);   // (sin la suya de este estilo: la de siempre, nunca la de Mario)
		if (_vz != -1) _s = _vz;
	}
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

/// Del segundo _seg de la canción _de al mismo punto en _a (editor <-> nivel): van por el mismo segundo, dando la
/// vuelta si una es más corta (musica_tabla() guarda lo que dura cada una y si la del nivel tiene otra entrada)
function musica_pareja(_de, _a, _seg) {
	var _pre = ""
	if (global.apariencia == 3 && global.estilo_3dw == 1) _pre = "s3dw_"
	if (global.apariencia == 3 && global.estilo_3dw == 2) return _seg   // las de Newer van a la par
	var _t = musica_tabla(), _n1 = audio_get_name(_de), _n2 = audio_get_name(_a), _ida = true
	var _r = _t[$ _pre + _n1 + "|" + _pre + _n2]
	if (is_undefined(_r))
	{
		_r = _t[$ _pre + _n2 + "|" + _pre + _n1]
		_ida = false
	}
	if (is_undefined(_r)) return _seg
	var _of = _r[2]
	if (_ida)
	{
		// En qué repetición iba la del editor, para volver a esa misma
		var _p = (_seg mod _r[0]) + _of
		if (_p < 0) _p += _r[1]
		global.musica_rep = floor(_p / _r[1])
		return _p mod _r[1]
	}
	var _k = variable_global_exists("musica_rep") ? global.musica_rep : 0
	var _q = (_seg mod _r[1]) - _of
	if (_q + _k * _r[1] < _r[0]) _q += _k * _r[1]
	return ((_q mod _r[0]) + _r[0]) mod _r[0]
}

/// Pasa de una canción a otra sin perder el compás: para la primera y sigue la segunda por el mismo punto.
/// _seg y _t0: por dónde iba la primera y cuándo se miró (get_timer)
function musica_cambia(_de, _a, _seg, _t0) {
	snd3dw_stop(_de)
	return musica_desde(_a, musica_pareja(_de, _a, _seg + (get_timer() - _t0) / 1000000))
}

/// Pone una canción en bucle por el segundo que se le diga (si dura menos, da la vuelta)
function musica_desde(_s, _seg) {
	var _v = snd3dw_play(_s, 99, true)
	var _dur = audio_sound_length(_v)
	if (_dur > 0 && _seg > 0) audio_sound_set_track_position(_v, _seg mod _dur)
	return _v
}

// En red, el juego no puede preguntar al altavoz si algo suena todavía (en un equipo puede tardar en cargar y en otro no, y el
// botón P acabaría en momentos distintos): se cuenta en fotogramas. La duración, en centésimas, es igual en todas las versiones
function sonido_red() { return variable_global_exists("mp_red") && global.mp_red }
function sonido_red_pon(_s, _loop) {
	if (!sonido_red()) exit
	if (_loop && _s != scr_snd_switchsong()) exit   // (la música y los demás bucles no deciden nada en el juego)
	variable_struct_set(global.mp_sonido, string(_s), _loop ? 1000000000 : web_mp_frame() + ceil(round(audio_sound_length(_s) * 100) * 0.6) + 1)
}
function snd3dw_playing(_s) {
	if (sonido_red())
	{
		var _k = string(_s)
		if (variable_struct_exists(global.mp_sonido, _k)) return web_mp_frame() < variable_struct_get(global.mp_sonido, _k)
		if (_s == scr_snd_switchsong()) return false
	}
	if (audio_is_playing(_s)) return true;
	var _t = snd3dw_de(_s), _u = snd3dw_de(_s, "snw_");
	return (_t != -1 && audio_is_playing(_t)) || (_u != -1 && audio_is_playing(_u));
}

function snd3dw_pausado(_s) {
	var _t = snd3dw_de(_s), _u = snd3dw_de(_s, "snw_")
	return audio_is_paused(_s) || (_t != -1 && audio_is_paused(_t)) || (_u != -1 && audio_is_paused(_u))
}

function snd3dw_stop(_s) {
	audio_stop_sound(_s);
	if (sonido_red() && variable_struct_exists(global.mp_sonido, string(_s))) variable_struct_remove(global.mp_sonido, string(_s))
	var _t = snd3dw_de(_s), _u = snd3dw_de(_s, "snw_");
	if (_t != -1) audio_stop_sound(_t);
	if (_u != -1) audio_stop_sound(_u);
	// y las voces de los otros personajes
	if (os_browser != browser_not_a_browser) exit
	var _pv = ["vl_", "vt_", "ve_"];
	for (var i = 0; i < 3; i++)
	{
		var _a = snd3dw_de(_s, _pv[i]), _b = (_t != -1) ? snd3dw_de(_t, _pv[i]) : -1;
		if (_a != -1) audio_stop_sound(_a);
		if (_b != -1) audio_stop_sound(_b);
	}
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
