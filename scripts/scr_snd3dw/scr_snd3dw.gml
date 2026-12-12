// Música y efectos de 3D World en las versiones nativas (APK, Windows).
// En la web esto lo hace tools/fix_audio_3dw.py parcheando el runtime HTML5, así que aquí
// solo se cambia el sonido cuando no es navegador. Todo el juego llama a snd3dw_* en vez de
// audio_play_sound / audio_is_playing / audio_stop_sound / audio_pause_sound / audio_resume_sound:
// al tocar un sonido con 3D World activo suena su s3dw_*, y al preguntar o parar el original
// también cuenta el s3dw_*, para que el resto del código siga funcionando igual.

/// Índice del s3dw_ de un sonido (o -1). Se calcula una vez.
function snd3dw_de(_s) {
	if (!variable_global_exists("snd3dw_mapa"))
	{
		global.snd3dw_mapa = [];
		if (os_browser == browser_not_a_browser)
		{
			var i = 0;
			while (audio_exists(i))
			{
				global.snd3dw_mapa[i] = asset_get_index("s3dw_" + audio_get_name(i));
				i++;
			}
		}
	}
	if (!is_real(_s) || _s < 0 || _s >= array_length(global.snd3dw_mapa)) return -1;
	return global.snd3dw_mapa[_s];
}

function snd3dw_activo() {
	return variable_global_exists("e3dw_activo") && global.e3dw_activo;
}

function snd3dw_play(_s, _prio, _loop, _gain = 1, _off = 0, _pitch = 1) {
	if (snd3dw_activo())
	{
		var _t = snd3dw_de(_s);
		if (_t >= 0) _s = _t;
	}
	return audio_play_sound(_s, _prio, _loop, _gain, _off, _pitch);
}

function snd3dw_playing(_s) {
	if (audio_is_playing(_s)) return true;
	var _t = snd3dw_de(_s);
	return (_t >= 0 && audio_is_playing(_t));
}

function snd3dw_stop(_s) {
	audio_stop_sound(_s);
	var _t = snd3dw_de(_s);
	if (_t >= 0) audio_stop_sound(_t);
}

function snd3dw_pause(_s) {
	audio_pause_sound(_s);
	var _t = snd3dw_de(_s);
	if (_t >= 0) audio_pause_sound(_t);
}

function snd3dw_resume(_s) {
	audio_resume_sound(_s);
	var _t = snd3dw_de(_s);
	if (_t >= 0) audio_resume_sound(_t);
}
