/// @description Colocar los mandos táctiles, como en la 5.0.0 (medido en sus vídeos): se arrastran y se les cambia el tamaño y la opacidad
fase = 0          // 0 se cierra el círculo, 1 editando, 2 se abre
t = 0
sel = 0
coge = -1         // botón que se arrastra
coge_x = 0
coge_y = 0
barra = -1        // barra que se arrastra
hover = ""
anim = 0
txt_rei = tr("Reiniciar", "Reset", "Reiniciar", "Ripristina", "重置")
txt_gua = tr("Guardar", "Save", "Salvar", "Salva", "保存")
// Se apaga lo que sonaba y entra su música
var _v = global.musica_voces
for (var _i = 0; _i < array_length(_v); _i++) if (audio_is_playing(_v[_i][0])) audio_sound_gain(_v[_i][0], 0, 200)
audio_stop_sound(s3dw_snd_NSMBU_editor_sky)
voz = audio_play_sound(s3dw_snd_NSMBU_editor_sky, 99, true)
audio_sound_gain(voz, global.vol_musica, 0)
barra_valor = function(_n) {   // de 0 a 1
	var _e = tactil_estilo(), _q = global.tactil[_e][sel], _ps = tactil_piezas(_e), _p = _ps[sel]
	if (_n == 0) return _q[2] / _p[3] * 0.33;
	if (_n == 1) return _q[3] / _p[4] * 0.33;
	return _q[4];
}
barra_pon = function(_n, _v) {
	var _e = tactil_estilo(), _q = global.tactil[_e][sel], _ps = tactil_piezas(_e), _p = _ps[sel]
	_v = clamp(round(_v * 100) / 100, (_n == 2) ? 0.05 : 0.1, 1)
	if (_n == 2) { _q[@ 4] = _v; exit }
	// crece desde su centro
	var _a = tactil_caja(sel), _b
	if (_n == 0) _q[@ 2] = _p[3] * _v / 0.33
	else _q[@ 3] = _p[4] * _v / 0.33
	_b = tactil_caja(sel)
	_q[@ 0] += _a[0] + _a[2] / 2 - _b[0] - _b[2] / 2
	_q[@ 1] += _a[1] + _a[3] / 2 - _b[1] - _b[3] / 2
}
