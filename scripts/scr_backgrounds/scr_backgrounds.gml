// Fondos NSMBU como en la 3.5.1 (sacado de scr_backgrounds y obj_levelmanager Other_21 del SMM_WE.exe).
// La 3.5.1 usa 16 capas de sala (bg0..bg15). Aquí la capa 0 es la de compatibilidad
// (Compatibility_Background_0, la que usa __background_set) y bg1..bg15 están en rm_editor,
// rm_title y rm_guardabot_play.

/// Capas de fondo: array de 16 ids de capa (-1 si la sala no la tiene)
function scr_bg_capas() {
	var _c = array_create(16, -1);
	var _ls = layer_get_all();
	for (var i = 0; i < array_length(_ls); i++)
	{
		var _n = layer_get_name(_ls[i]);
		if (string_pos("Compatibility_Background_0", _n) == 1) { _c[0] = _ls[i]; break }
	}
	for (var i = 1; i < 16; i++)
		_c[i] = layer_get_id("bg" + string(i));
	return _c;
}

/// Sprites de cada capa para el tema actual en NSMBU (o -1 si no es NSMBU)
function scr_bg_sprites_nsmbu() {
	if (global.apariencia != 3) return -1;
	var _l3 = scr_bg_sprites_3dw();
	if (is_array(_l3)) return _l3;
	if (newer_es()) return newer_fondos();
	var _noche = [bg_NSMBU_night_1, bg_NSMBU_night_2, bg_NSMBU_night_3, bg_NSMBU_night_4, bg_NSMBU_night_5];
	var _n = global.modo_noche;
	switch (global.bg_level)
	{
		case "ground":
			return _n == 0 ? [bg_NSMBU_overworld_0, bg_NSMBU_overworld_1, bg_NSMBU_overworld_2, bg_NSMBU_overworld_3, bg_NSMBU_overworld_4, bg_NSMBU_overworld_5, bg_NSMBU_overworld_6, bg_NSMBU_overworld_7, bg_NSMBU_overworld_8] : _noche;
		case "underground":
			return _n == 0 ? [bg_NSMBU_underground, bg_NSMBU_underground1, bg_NSMBU_underground2, bg_NSMBU_underground3, bg_NSMBU_underground4, bg_NSMBU_underground5] : _noche;
		case "castle":
			return _n == 0 ? [bg_NSMBU_castle_1, bg_NSMBU_castle_2, bg_NSMBU_castle_3, bg_NSMBU_castle_4] : _noche;
		case "underwater":
			if (_n == 0)
				return [bg_NSMBU_underwater_1, bg_NSMBU_underwater_2, bg_NSMBU_underwater_3, bg_NSMBU_underwater_4, bg_NSMBU_underwater_5, bg_NSMBU_underwater_6, bg_NSMBU_underwater_7, bg_NSMBU_underwater_8, bg_NSMBU_underwater_9, bg_NSMBU_underwater_10, bg_NSMBU_underwater_11, bg_NSMBU_underwater_12, bg_NSMBU_underwater_13, bg_NSMBU_underwater_14, bg_NSMBU_underwater_15, bg_NSMBU_underwater_16];
			return [bg_NSMBU_underwater_1_night, bg_NSMBU_underwater_2_night, bg_NSMBU_underwater_3_night, bg_NSMBU_underwater_4_night, bg_NSMBU_underwater_5_night, bg_NSMBU_underwater_6_night, bg_NSMBU_underwater_7_night, bg_NSMBU_underwater_8_night, bg_NSMBU_underwater_9_night, bg_NSMBU_underwater_10_night, bg_NSMBU_underwater_11_night, bg_NSMBU_underwater_12_night, bg_NSMBU_underwater_13_night, bg_NSMBU_underwater_14_night, spr_empty, spr_empty];
		case "ghost":
			return _n == 0 ? [bg_NSMBU_ghost_house_1, bg_NSMBU_ghost_house_2] : [bg_NSMBU_ghost_night_1, bg_NSMBU_ghost_night_2];
		case "airship":
			if (_n == 0)
				return [bg_NSMBU_sky_0, bg_NSMBU_sky_1, bg_NSMBU_sky_2, bg_NSMBU_sky_3, bg_NSMBU_sky_4, bg_NSMBU_sky_5, bg_NSMBU_sky_6];
			return [bg_NSMBU_airship_night_0, bg_NSMBU_airship_night_1, bg_NSMBU_airship_night_2, bg_NSMBU_airship_night_3, bg_NSMBU_airship_night_4, bg_NSMBU_airship_night_5, bg_NSMBU_airship_night_6];
		case "forest":
			return _n == 0 ? [bg_NSMBU_forest_1, bg_NSMBU_forest_2, bg_NSMBU_forest_3, bg_NSMBU_forest_4, bg_NSMBU_forest_5, bg_NSMBU_forest_6, bg_NSMBU_forest_7, bg_NSMBU_forest_8, bg_NSMBU_forest_9, bg_NSMBU_forest_10, bg_NSMBU_forest_11, bg_NSMBU_forest_12] : _noche;
		case "sky":
			return _n == 0 ? [bg_NSMBU_sky_0, bg_NSMBU_sky_1, bg_NSMBU_sky_2, bg_NSMBU_sky_3, bg_NSMBU_sky_4, bg_NSMBU_sky_5, bg_NSMBU_sky_6] : _noche;
		case "desert":
			return _n == 0 ? [bg_NSMBU_desert_1, bg_NSMBU_desert_2, bg_NSMBU_desert_3, bg_NSMBU_desert_4, bg_NSMBU_desert_5, bg_NSMBU_desert_6, bg_NSMBU_desert_7, bg_NSMBU_desert_8, bg_NSMBU_desert_9, bg_NSMBU_desert_10, bg_NSMBU_desert_11, bg_NSMBU_desert_12, bg_NSMBU_desert_13, bg_NSMBU_desert_14, bg_NSMBU_desert_15] : _noche;
		case "snow":
			return _n == 0 ? [bg_NSMBU_snow_0, bg_NSMBU_snow_1, bg_NSMBU_snow_2, bg_NSMBU_snow_3, bg_NSMBU_snow_4, bg_NSMBU_snow_5, bg_NSMBU_snow_6] : _noche;
		case "fall":
			return _n == 0 ? [bg_NSMBU_autumn_1, bg_NSMBU_autumn_2, bg_NSMBU_autumn_3, bg_NSMBU_autumn_4] : _noche;
		case "beach":
			return _n == 0 ? [bg_NSMBU_beach_1, bg_NSMBU_beach_2, bg_NSMBU_beach_3, bg_NSMBU_beach_4, bg_NSMBU_beach_5, bg_NSMBU_beach_6, bg_NSMBU_beach_7, bg_NSMBU_beach_8, bg_NSMBU_beach_9, bg_NSMBU_beach_10] : _noche;
		case "mountain":
			if (_n == 0)
				return [bg_NSMBU_mountain_0, bg_NSMBU_mountain_1, bg_NSMBU_mountain_2, bg_NSMBU_mountain_3, bg_NSMBU_mountain_4, bg_NSMBU_mountain_5, bg_NSMBU_mountain_6];
			return [bg_NSMBU_volcano_0, bg_NSMBU_volcano_1, bg_NSMBU_volcano_2, bg_NSMBU_volcano_3, bg_NSMBU_volcano_4, bg_NSMBU_volcano_5, bg_NSMBU_volcano_6];
	}
	return -1;
}

/// Capas de 3D World (estilo_3dw): el pack se hizo para una versión anterior y organiza las capas de
/// otra forma que la 3.5.1 (la nave usa airship_1..5 y no sky_0..6, la playa empieza en beach_0, la
/// noche es una sola imagen...). Son los sprites NSMBU con el dibujo del pack (scr_estilo_3dw).
/// -1 si no es 3D World o el pack no trae ese fondo (montaña, agua de noche): entonces va el de NSMBU.
function scr_bg_sprites_3dw() {
	if (!(global.apariencia == 3 && variable_global_exists("estilo_3dw") && global.estilo_3dw == 1)) return -1;
	var _n = global.modo_noche;
	switch (global.bg_level)
	{
		case "ground": return _n == 0 ? [bg_NSMBU_overworld_0, bg_NSMBU_overworld_1, bg_NSMBU_overworld_2, bg_NSMBU_overworld_3, bg_NSMBU_overworld_4, bg_NSMBU_overworld_5, bg_NSMBU_overworld_6] : [bg_NSMBU_night];
		case "underground": return _n == 0 ? [bg_NSMBU_underground] : [bg_NSMBU_night];
		case "castle": return _n == 0 ? [bg_NSMBU_castle_1, bg_NSMBU_castle_2, bg_NSMBU_castle_3] : [bg_NSMBU_night];
		case "underwater": return _n == 0 ? [bg_NSMBU_underwater_0] : -1;
		case "ghost": return _n == 0 ? [bg_NSMBU_ghost_house_1, bg_NSMBU_ghost_house_2] : [bg_NSMBU_ghost_night];
		case "airship": return _n == 0 ? [bg_NSMBU_airship_1, bg_NSMBU_airship_2, bg_NSMBU_airship_3, bg_NSMBU_airship_4, bg_NSMBU_airship_5] : [bg_NSMBU_airship_night_1];
		case "forest": return _n == 0 ? [bg_NSMBU_forest_1, bg_NSMBU_forest_2, bg_NSMBU_forest_3, bg_NSMBU_forest_4, bg_NSMBU_forest_5, bg_NSMBU_forest_6, bg_NSMBU_forest_7] : [bg_NSMBU_night];
		case "sky": return _n == 0 ? [bg_NSMBU_sky_1, bg_NSMBU_sky_2, bg_NSMBU_sky_3, bg_NSMBU_sky_4, bg_NSMBU_sky_5, bg_NSMBU_sky_6] : [bg_NSMBU_night];
		case "desert": return _n == 0 ? [bg_NSMBU_desert_1, bg_NSMBU_desert_2, bg_NSMBU_desert_3, bg_NSMBU_desert_4, bg_NSMBU_desert_5] : [bg_NSMBU_night];
		case "snow": return _n == 0 ? [bg_NSMBU_snow_0, bg_NSMBU_snow_1, bg_NSMBU_snow_2, bg_NSMBU_snow_3, bg_NSMBU_snow_4, bg_NSMBU_snow_5] : [bg_NSMBU_night];
		case "fall": return _n == 0 ? [bg_NSMBU_autumn_1, bg_NSMBU_autumn_2, bg_NSMBU_autumn_3, bg_NSMBU_autumn_4] : [bg_NSMBU_night];
		case "beach": return _n == 0 ? [bg_NSMBU_beach_0, bg_NSMBU_beach_1, bg_NSMBU_beach_2, bg_NSMBU_beach_3, bg_NSMBU_beach_4, bg_NSMBU_beach_5] : [bg_NSMBU_night];
	}
	return -1;
}

/// Pone los sprites de las capas para el tema actual (llamar después del código viejo de fondos)
function scr_backgrounds() {
	var _c = scr_bg_capas();
	// Capas viejas 1..7 que creaba __background_set: fuera
	var _ls = layer_get_all();
	for (var i = 0; i < array_length(_ls); i++)
	{
		var _nm = layer_get_name(_ls[i]);
		if (string_pos("Compatibility_Background_", _nm) == 1 && string_pos("Compatibility_Background_0", _nm) != 1)
			layer_set_visible(_ls[i], false);
	}
	for (var i = 1; i < 16; i++)
		if (_c[i] != -1) { layer_set_visible(_c[i], false); layer_x(_c[i], 0); layer_y(_c[i], 0) }
	if (_c[0] == -1) return;
	var _b0 = layer_background_get_id(_c[0]);
	// Tema glitch (en todos los estilos): cielo con circuitos, dos capas de lluvia de código, montañas y colinas
	if (es_glitch())
	{
		var _e = glitch_estilo();
		var _g = [];
		for (var i = 0; i < 5; i++)
		{
			_g[i] = asset_get_index("bg_glitch_" + _e + string(i));
			if (_g[i] < 0) _g[i] = asset_get_index("bg_glitch_" + string(i));
		}
		for (var i = 0; i < 5; i++)
		{
			if (_c[i] == -1) continue;
			var _b = (i == 0) ? _b0 : layer_background_get_id(_c[i]);
			if (_b == -1) continue;
			layer_background_sprite(_b, _g[i]);
			layer_background_htiled(_b, true);
			layer_background_vtiled(_b, i <= 2);
			layer_background_visible(_b, true);
			layer_background_index(_b, 0);
			layer_background_speed(_b, 0);
			layer_background_blend(_b, c_white);
			layer_background_alpha(_b, 1);
			if (i > 0) layer_set_visible(_c[i], true);
		}
		scr_bg_paralaje();
		return;
	}
	var _s = scr_bg_sprites_nsmbu();
	if (!is_array(_s))
	{
		// Otros estilos: solo la capa 0 (ya la ha puesto el código viejo con __background_set)
		layer_y(_c[0], 0);
		return;
	}
	for (var i = 0; i < array_length(_s) && i < 16; i++)
	{
		if (_c[i] == -1) continue;
		var _b = (i == 0) ? _b0 : layer_background_get_id(_c[i]);
		if (_b == -1) continue;
		layer_background_sprite(_b, _s[i]);
		layer_background_htiled(_b, true);
		layer_background_vtiled(_b, true);
		layer_background_visible(_b, true);
		layer_background_index(_b, 0);
		layer_background_speed(_b, 0);
		layer_background_blend(_b, newer_fondo_color());
		if (i > 0) layer_set_visible(_c[i], true);
	}
	// Como en la 3.5.1: la capa 4 no se repite en horizontal en el desierto
	if (_c[4] != -1 && layer_background_get_id(_c[4]) != -1)
		layer_background_htiled(layer_background_get_id(_c[4]), global.bg_level != "desert");
	scr_bg_paralaje();
}

/// Los fondos miden dos pantallas de alto. En una zona vertical se recorren enteros de abajo arriba: esto es lo
/// que hay que bajarlos con la cámara donde está (0 en los niveles normales)
function fondo_vertical(_cam) {
	if (!zona_es_vertical()) return 0;
	var _ch = camera_get_view_height(_cam) + 2 * global.vly, _m = room_height - _ch;   // (vdy: lo que se ve de más en 4:3)
	if (_m <= 0 || _ch >= 432) return 0;
	var _y = camera_get_view_y(_cam) - global.vly;
	return _y - _y * (432 - _ch) / _m;
}

/// Paralaje NSMBU (cada paso, desde obj_levelmanager Other_21). Devuelve false si no es NSMBU.
/// _avanza = false: solo recolocar las capas (Draw Begin). La cámara se mueve después del último paso y
/// las capas iban un fotograma por detrás: al parar la cámara el fondo pegaba un golpe.
function scr_bg_paralaje(_avanza = true) {
	var _cam = _avanza ? view_camera[0] : view_camera[view_current];
	// En la 3.5.1 la sala es negra por detrás; en la web salía blanca por los huecos del dibujo (subterráneo NSMBU)
	if (!_avanza && view_current == 0) draw_clear(c_black);
	if (_avanza) global.lfx_on = false;
	if (es_glitch()) { glitch_paralaje(_avanza, _cam); return true; }
	if (global.apariencia != 3)
	{
		if (zona_es_vertical())
		{
			var _ls = layer_get_all();
			var _fy0 = suave_cy(fondo_vertical(_cam));
			for (var i = 0; i < array_length(_ls); i++)
				if (string_pos("Compatibility_Background_", layer_get_name(_ls[i])) == 1) layer_y(_ls[i], _fy0);
		}
		return false;
	}
	var _c = scr_bg_capas();
	if (_c[0] == -1) return true;
	var _lv = global.bg_level, _n = global.modo_noche;
	var _ed = instance_exists(obj_levelmanager) ? obj_levelmanager.editor : 1;
	var _fx = [], _sx = [], _fy = [], _oy = [], _deriva = true;
	if (_lv == "ground" && _n == 0)
	{ _fx = [0.99, 0.98, 0.97, 0.95, 0.98, 0.97, 0.96, 0.93, 0.91, 0.89]; _sx = [0, 0, 0.4, 0.7]; _fy = [0.99, 0.98, 0.97, 0.96, 0.95, 0.94, 0.93, 0.92, 0.91, 0.9] }
	else if (_lv == "underground" && _n == 0)
	{ _fx = [0.9, 0.8, 0.7, 0.6, 0.5, 0.4]; _sx = [0, 0, 0, 1, 0, 1]; _fy = _fx; _oy = [0, 0, 0, -1, -1, -1] }
	else if (_lv == "forest" && _n == 0)
	{ _fx = [0.99, 0.94, 0.89, 0.84, 0.79, 0.74, 0.69, 0.64, 0.59, 0.54, 0.49, 0.44]; _fy = _fx; _deriva = false }
	else if (_lv == "snow" && _n == 0)
	{ _fx = [0.99, 0.94, 0.94, 0.89, 0.85, 0.77, 0.73]; _sx = [0, 1]; _fy = [0.99, 0.94, 0.89, 0.84, 0.79, 0.74, 0.69] }
	else if (_lv == "underwater")
	{ _fx = [0.99, 0.97, 0.95, 0.93, 0.91, 0.89, 0.87, 0.85, 0.83, 0.81, 0.79, 0.77, 0.75, 0.73, 0.71, 0.69]; _sx = [0, 0, 0, 0, 0, 0, 0, 4]; _fy = _fx }
	else if (_lv == "desert" && _n == 0)
	{ _fx = [0.99, 0.97, 0.95, 0.93, 0.91, 0.89, 0.87, 0.85, 0.83, 0.81, 0.79, 0.77, 0.75, 0.73, 0.71]; _sx = [0, 0, 3.6, 3.7]; _fy = _fx; _oy = [0, 0, 3.5, 3.5] }
	else if (_lv == "beach" && _n == 0)
	{ _fx = [0.99, 0.94, 0.89, 0.84, 0.79, 0.74, 0.69, 0.64, 0.59, 0.54]; _sx = [0, 1, 2, 3]; _fy = _fx }
	else if (_lv == "sky" || _lv == "airship")
	{ _fx = [0.99, 0.94, 0.89, 0.85, 0.81, 0.77, 0.73]; _sx = [0, 1, 2, 3, 4, 5, 6]; _fy = [0.99, 0.94, 0.89, 0.84, 0.79, 0.74, 0.69] }
	else if (_lv == "mountain" && _n == 0)
	{ _fx = [0.99, 0.94, 0.89, 0.85, 0.81, 0.77, 0.73]; _sx = [0, 1, 2, 3]; _fy = [0.99, 0.94, 0.89, 0.84, 0.79, 0.74, 0.69] }
	else if (_lv == "mountain")
	{ _fx = [0.99, 0.94, 0.89, 0.84, 0.79, 0.74, 0.69]; _fy = _fx; _deriva = false }
	else if (_lv == "fall" && _n == 0)
	{ _fx = [0.9, 0.7, 0.4, 0.3]; _fy = _fx; _deriva = false }
	else if (_lv == "castle" && _n == 0)
	{ _fx = [0.8, 0.7, 0.6, 0.5]; _sx = [1]; _fy = [0.9, 0.8, 0.7, 0.6] }
	else if (_lv == "ghost")
	{ _fx = [0.8, 0.7, 0.6]; _fy = [0.9, 0.8, 0.7]; _deriva = false }
	else if (_n == 1)
	{ _fx = [1, 1, 1, 1, 1]; _sx = [0, 0, -0.5, -1, -1.5]; _fy = [1, 1, 1, 1, 1]; _oy = [-0.15, 0, -0.5, -0.7, -0.7] }
	// Newer: sus capas, de la más lejana a la más cercana, y ninguna se mueve sola
	var _nw = newer_es();
	if (_nw) { _fx = [0.98, 0.93, 0.87, 0.8]; _sx = []; _fy = _fx; _oy = []; _deriva = false }
	if (!variable_global_exists("bg_spd")) global.bg_spd = 0;
	if (_avanza && _deriva && _ed == 0) global.bg_spd += 0.1;
	var spd = global.bg_spd;
	// En 3D World las capas que en NSMBU son nubes llevan otras partes del paisaje: no se desplazan solas
	if (variable_global_exists("e3dw_activo") && global.e3dw_activo) spd = 0;

	var _cx = camera_get_view_x(_cam);
	var _dv = fondo_vertical(_cam);
	var _cy = camera_get_view_y(_cam) + global.vly - _dv;   // el borde de abajo, el que se ve de verdad
	var _ch = camera_get_view_height(_cam);
	// En el editor con el zoom alejado el fondo se queda quieto en vertical
	var _sigue = !instance_exists(obj_editormanager) || obj_editormanager.zoom == 0;
	for (var i = 0; i < array_length(_fx) && i < 16; i++)
	{
		if (_c[i] == -1) continue;
		var _s = (i < array_length(_sx)) ? _sx[i] : 0;
		layer_x(_c[i], suave_c(_cx * _fx[i] - spd * _s));
	}
	for (var i = 0; i < array_length(_fy) && i < 16; i++)
	{
		if (_c[i] == -1) continue;
		var _o = (i < array_length(_oy)) ? _oy[i] : 0;
		var _y = _sigue ? (_cy * _fy[i] + _ch + _ch * (1 - _fy[i]) + spd * _o) : spd * _o;
		layer_y(_c[i], suave_cy(_y + _dv));
	}
	if (!_avanza) return true;
	// Capas animadas: solo se mueven jugando
	if (_n == 0 && !_nw)
	{
		var _vel = (_ed == 1) ? 0 : 15;
		var _anim = -1;
		switch (_lv)
		{
			case "castle": _anim = [3]; break
			case "snow": _anim = [1]; break
			case "ground": _anim = [2, 3]; break
			case "underwater": _anim = [7]; break
		}
		if (is_array(_anim))
			for (var i = 0; i < array_length(_anim); i++)
				if (_c[_anim[i]] != -1 && layer_background_get_id(_c[_anim[i]]) != -1)
					layer_background_speed(layer_background_get_id(_c[_anim[i]]), _vel);
	}
	// Distorsión "lfx" de la 3.5.1 (obj_levelmanager Other_21): agua, castillo y desierto de día
	// y volcán de noche, solo si el efecto de estrella (ajustes) está activado
	if (!variable_global_exists("bg_spd2")) global.bg_spd2 = 0;
	global.bg_spd2 += 0.1;
	var _d = -1;
	if (_lv == "underwater") _d = [0.02, 0.05, 2.5];
	else if (_lv == "desert" && _n == 0) _d = [0, 0.008, 2];
	else if (_lv == "castle" && _n == 0) _d = [0.015, 0.08, 2];
	else if (_lv == "mountain" && _n == 1) _d = [0.01, 0.12, 2];
	global.lfx_on = is_array(_d) && global.effect_star == 1;
	if (global.lfx_on)
	{
		global.lfx_ox = global.bg_spd2 * _d[0];
		global.lfx_oy = global.bg_spd2 * _d[1];
		global.lfx_amt = _d[2];
		scr_lfx_capas();
	}
	return true;
}

/// Crea (una vez por sala) las dos capas que encierran los fondos para distorsionarlos:
/// la primera, por detrás de todo, empieza a dibujar en una superficie; la segunda, delante
/// de bg15 y detrás de las instancias (como la capa lfx de profundidad 400), la dibuja con sh_lfx
function scr_lfx_capas() {
	if (layer_get_id("lfx_ini") == -1)
	{
		var _l = layer_create(2147483600, "lfx_ini");
		layer_script_begin(_l, scr_lfx_begin);
	}
	if (layer_get_id("lfx_fin") == -1)
	{
		var _l = layer_create(9000, "lfx_fin");
		layer_script_begin(_l, scr_lfx_end);
	}
}

function scr_lfx_begin() {
	if (event_type != ev_draw || event_number != 0) return;
	global.lfx_drawing = false;
	if (!global.lfx_on) return;
	var _w = surface_get_width(application_surface), _h = surface_get_height(application_surface);
	if (!variable_global_exists("lfx_surf") || !surface_exists(global.lfx_surf)
		|| surface_get_width(global.lfx_surf) != _w || surface_get_height(global.lfx_surf) != _h)
	{
		if (variable_global_exists("lfx_surf") && surface_exists(global.lfx_surf)) surface_free(global.lfx_surf);
		global.lfx_surf = surface_create(_w, _h);
	}
	surface_set_target(global.lfx_surf);
	draw_clear_alpha(c_black, 0);
	camera_apply(view_camera[0]);
	global.lfx_drawing = true;
}

function scr_lfx_end() {
	if (event_type != ev_draw || event_number != 0) return;
	if (!variable_global_exists("lfx_drawing") || !global.lfx_drawing) return;
	global.lfx_drawing = false;
	surface_reset_target();
	camera_apply(view_camera[0]);
	var _s = global.lfx_surf;
	shader_set(sh_lfx);
	shader_set_uniform_f(shader_get_uniform(sh_lfx, "u_dim"), global.gw * 2, global.gh * 2);
	shader_set_uniform_f(shader_get_uniform(sh_lfx, "u_off"), global.lfx_ox, global.lfx_oy);
	shader_set_uniform_f(shader_get_uniform(sh_lfx, "u_amt"), global.lfx_amt);
	var _uv = sprite_get_uvs(ef_warp, 0);
	shader_set_uniform_f(shader_get_uniform(sh_lfx, "u_uvs"), _uv[0], _uv[1], _uv[2], _uv[3]);
	texture_set_stage(shader_get_sampler_index(sh_lfx, "u_warp"), sprite_get_texture(ef_warp, 0));
	var _cam = view_camera[0];
	draw_surface_stretched(_s, vista_x(), vista_y(), vista_w(), vista_h());
	shader_reset();
}

/// Paralaje del tema glitch: cada capa se mueve más despacio que la cámara y la lluvia de código cae sola
function glitch_paralaje(_avanza, _cam) {
	var _c = scr_bg_capas();
	if (!variable_global_exists("glitch_lluvia")) global.glitch_lluvia = 0;
	if (_avanza) global.glitch_lluvia += 1;
	var _cx = camera_get_view_x(_cam);
	var _cy = camera_get_view_y(_cam);
	var _ch = camera_get_view_height(_cam);
	var _sigue = !instance_exists(obj_editormanager) || obj_editormanager.zoom == 0;
	var _fx = [0.97, 0.94, 0.9, 0.85, 0.7];
	var _ll = [0, 0.35, 0.9, 0, 0];
	for (var i = 0; i < 5; i++)
	{
		if (_c[i] == -1) continue;
		layer_x(_c[i], _cx * _fx[i]);
		var _arriba = _sigue ? (_cy + global.vly + _ch - 432) : 0;
		layer_y(_c[i], _arriba + (global.glitch_lluvia * _ll[i]) mod 432);
	}
}
