// Estilo Newer Super Mario Bros. Wii (no existe en 3.5.1). Como 3D World (scr_estilo_3dw), por dentro es NSMBU
// (global.apariencia = 3) con global.estilo_3dw = 2: los sprites de newer_lista() y newer_mario_lista()
// (scr_newer_lista) toman el dibujo de su snw_<nombre>, y lo que Newer no tiene se queda como en NSMBU.
// Todo se saca del mod con tools/newer. En los niveles va en la misma clave "estilo_3dw": una versión
// vieja, que solo conoce el 1, los abre como NSMBU.

function newer_es() {
	return global.apariencia == 3 && variable_global_exists("estilo_3dw") && global.estilo_3dw == 2
}

// Con _poner = false solo quita lo que sobre; con true pone lo que falte (ver estilo_3dw_sync)
function newer_sync(_poner) {
	if (!variable_global_exists("nw_activo"))
	{
		global.nw_activo = false
		global.nw_mario = false
		global.nw_copias = []
		global.nw_mcopias = []
	}
	var _q = newer_es()
	// Con otro personaje, él manda (luigi_nsmbu_sync)
	var _m = _q && pj_principal() < 1
	if (_poner && variable_global_exists("lui_puesto") && global.lui_puesto != 0) _m = false
	if (_q == _poner && _q != global.nw_activo)
	{
		glitch_quitar()   // (glitch_sync los vuelve a poner encima)
		newer_cambiar(newer_lista(), global.nw_copias, _q)
		global.nw_activo = _q
	}
	if (_m == _poner && _m != global.nw_mario)
	{
		newer_cambiar(newer_mario_lista(), global.nw_mcopias, _m)
		global.nw_mario = _m
	}
}

// (antes de poner a otro personaje, ver luigi_nsmbu_sync)
function newer_mario_quitar() {
	if (!variable_global_exists("nw_mario") || !global.nw_mario) exit
	newer_cambiar(newer_mario_lista(), global.nw_mcopias, false)
	global.nw_mario = false
}

// Pone los snw_ de la lista guardando lo que había (sprite_assign solo copia referencias), o lo devuelve
function newer_cambiar(_l, _copias, _poner) {
	var _n = array_length(_l)
	for (var i = 0; i < _n; i++)
	{
		var _s = asset_get_index(_l[i])
		if (array_length(_copias) <= i) _copias[@ i] = -1
		if (_s < 0) continue
		if (_poner)
		{
			var _p = asset_get_index("snw_" + _l[i])
			if (_p < 0) continue
			if (_copias[i] < 0) _copias[@ i] = sprite_duplicate(spr_firemaker)
			sprite_assign(_copias[i], _s)
			sprite_assign(_s, _p)
		}
		else if (_copias[i] >= 0) sprite_assign(_s, _copias[i])
	}
}

// Fondos: bg_newer_<tema>_<capa>, de la más lejana a la más cercana. El volcán es la montaña de noche
function newer_fondos() {
	var _t = global.bg_level
	if (_t == "mountain" && global.modo_noche == 1) _t = "volcano"
	var _l = []
	for (var i = 0; i < 4; i++)
	{
		var _s = asset_get_index("bg_newer_" + _t + "_" + string(i))
		if (_s < 0) break
		_l[i] = _s
	}
	if (array_length(_l) == 0) return -1
	return _l
}
// De noche, los mismos fondos en azul oscuro
function newer_fondo_color() {
	if (newer_es() && global.modo_noche == 1 && global.bg_level != "mountain") return make_color_rgb(96, 108, 190)
	return c_white
}
