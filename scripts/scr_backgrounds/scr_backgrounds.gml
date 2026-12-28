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

/// Fondos oficiales de Super Mario Maker 2 (NSMBU y 3D World), sacados de sus modelos: una capa por profundidad.
/// Devuelve -1 si el tema no tiene (otoño, playa y montaña, la noche de 3D World o Newer: siguen los de siempre), o:
///   sp  sprites, de lejos a cerca          k   cuánto se mueve la capa por cada píxel de cámara
///   x0  dónde empieza el dibujo            v   deriva propia (px por paso, + = a la derecha)
///   n,t fotogramas y pasos que dura el ciclo   a   brillo que va y viene [mínimo, máximo, pasos] o -1
/// (generado con las medidas de los modelos; se guarda para no rehacerlo en cada paso)
function scr_bg_oficial() {
	if (global.apariencia != 3 || es_glitch()) return -1;
	var _e = (variable_global_exists("estilo_3dw") && global.estilo_3dw == 1) ? "3w_" : "wu_";
	if (_e == "wu_" && newer_es()) return -1;
	var _t = _e + global.bg_level + ((global.modo_noche == 1) ? "_n" : "");
	if (!variable_global_exists("bgo_tema")) { global.bgo_tema = ""; global.bgo_datos = -1; }
	if (global.bgo_tema == _t) return global.bgo_datos;
	var _d = -1;
	switch (_t)
	{
		case "3w_airship":
			_d = { sp: [bgo_3w_airship_00, bgo_3w_airship_01, bgo_3w_airship_02, bgo_3w_airship_03, bgo_3w_airship_04, bgo_3w_airship_05, bgo_3w_airship_06, bgo_3w_airship_07, bgo_3w_airship_08, bgo_3w_airship_09],
				k: [0.0916, 0.1392, 0.147, 0.147, 0.1816, 0.1816, 0.2465, 0.2465, 0.2626, 0.4133], x0: [-28.0898, -117.879, 103.5877, 103.5877, 180.7856, 180.7856, 105.9802, 105.9802, -244.4841, 432],
				v: [0.034, 0.114, 0, 0, 0, 0, 0, 0, 0.62, 1.14], n: [1, 1, 1, 6, 1, 6, 1, 6, 1, 1], t: [0, 0, 0, 60, 0, 60, 0, 60, 0, 0],
				a: [-1, -1, -1, -1, -1, -1, -1, -1, -1, -1] }
			break
		case "3w_castle":
			_d = { sp: [bgo_3w_castle_00, bgo_3w_castle_01, bgo_3w_castle_02, bgo_3w_castle_03, bgo_3w_castle_04, bgo_3w_castle_05],
				k: [0.0256, 0.055, 0.0835, 0.0835, 0.16, 0.2228], x0: [-54.1023, 58.3584, -20.3791, -20.3791, 429, 163.4066],
				v: [0.057, 0, 0, 0, -0.04, 0], n: [1, 1, 1, 6, 1, 1], t: [0, 0, 0, 60, 0, 0],
				a: [-1, -1, -1, -1, -1, -1] }
			break
		case "3w_desert":
			_d = { sp: [bgo_3w_desert_00, bgo_3w_desert_01, bgo_3w_desert_02, bgo_3w_desert_03],
				k: [0.0583, 0.0755, 0.1282, 0.1282], x0: [39.8159, 77.4046, -39.5673, -39.5673],
				v: [0.057, 0, 0, 0], n: [1, 1, 1, 8], t: [0, 0, 0, 335],
				a: [-1, -1, -1, -1] }
			break
		case "3w_forest":
			_d = { sp: [bgo_3w_forest_00, bgo_3w_forest_01, bgo_3w_forest_02, bgo_3w_forest_03],
				k: [0.027, 0.0394, 0.0663, 0.1102], x0: [13.7099, 14.0037, -49.1036, 29.1953],
				v: [0, 0, 0, 0], n: [1, 1, 1, 1], t: [0, 0, 0, 0],
				a: [-1, -1, -1, -1] }
			break
		case "3w_ghost":
			_d = { sp: [bgo_3w_ghost_00],
				k: [0.3801], x0: [210.9026],
				v: [0], n: [1], t: [0],
				a: [-1] }
			break
		case "3w_ground":
			_d = { sp: [bgo_3w_ground_00, bgo_3w_ground_01, bgo_3w_ground_02, bgo_3w_ground_03, bgo_3w_ground_04],
				k: [0.0306, 0.0349, 0.0511, 0.0793, 0.1476], x0: [-22.7312, -43.5479, 172, -44, -76.2968],
				v: [0.051, 0, 0, 0, 0], n: [1, 1, 1, 1, 1], t: [0, 0, 0, 0, 0],
				a: [-1, -1, -1, -1, -1] }
			break
		case "3w_sky":
			_d = { sp: [bgo_3w_sky_00, bgo_3w_sky_01, bgo_3w_sky_02],
				k: [0.2, 0.2929, 0.293], x0: [78.7764, 276.9072, 70.9212],
				v: [0, 0, -0.049], n: [1, 1, 1], t: [0, 0, 0],
				a: [-1, -1, -1] }
			break
		case "3w_snow":
			_d = { sp: [bgo_3w_snow_00, bgo_3w_snow_01, bgo_3w_snow_02, bgo_3w_snow_03, bgo_3w_snow_04, bgo_3w_snow_05],
				k: [0.0332, 0.0387, 0.0614, 0.087, 0.1181, 0.1688], x0: [-166.111, 53.13, 250.1014, 24.1745, 161.8417, 20.3461],
				v: [0, 0, 0, -0.067, -0.158, 0], n: [1, 1, 1, 1, 1, 1], t: [0, 0, 0, 0, 0, 0],
				a: [-1, -1, -1, -1, -1, -1] }
			break
		case "3w_underground":
			_d = { sp: [bgo_3w_underground_00, bgo_3w_underground_01, bgo_3w_underground_02, bgo_3w_underground_03, bgo_3w_underground_04],
				k: [0.1415, 0.1633, 0.2368, 0.2665, 0.3021], x0: [-56.9866, 250.7733, -174.2005, -136.2372, 56.7971],
				v: [0, 0, 0, 0, 0], n: [1, 1, 1, 1, 1], t: [0, 0, 0, 0, 0],
				a: [-1, -1, -1, -1, -1] }
			break
		case "3w_underwater":
			_d = { sp: [bgo_3w_underwater_00, bgo_3w_underwater_01, bgo_3w_underwater_02],
				k: [0.0492, 0.0608, 0.1061], x0: [-12.4377, 17.9064, -62],
				v: [0, 0, 0], n: [1, 1, 1], t: [0, 0, 0],
				a: [-1, -1, -1] }
			break
		case "wu_airship":
			_d = { sp: [bgo_wu_airship_00, bgo_wu_airship_01, bgo_wu_airship_02, bgo_wu_airship_03, bgo_wu_airship_04, bgo_wu_airship_05, bgo_wu_airship_06, bgo_wu_airship_07],
				k: [0.0245, 0.037, 0.0624, 0.0815, 0.1035, 0.2343, 0.3377, 0.505], x0: [-135.5431, 24, 12, 40, -36, 1000, 224, 1020],
				v: [0, 0, 0.155, 0.17, 0.202, 0.545, 0.79, 1.18], n: [1, 1, 1, 1, 1, 1, 1, 1], t: [0, 0, 0, 0, 0, 0, 0, 0],
				a: [-1, -1, -1, -1, -1, -1, -1, -1] }
			break
		case "wu_airship_n":
			_d = { sp: [bgo_wu_airship_n_00, bgo_wu_airship_n_01, bgo_wu_airship_n_02, bgo_wu_airship_n_03, bgo_wu_airship_n_04, bgo_wu_airship_n_05, bgo_wu_airship_n_06, bgo_wu_airship_n_07],
				k: [0.0245, 0.037, 0.0624, 0.0815, 0.1035, 0.2343, 0.3377, 0.505], x0: [-135.5431, 20, 12, 40, -4, 1000, 224, 1020],
				v: [0, 0, 0.155, 0.17, 0.202, 0.545, 0.79, 1.18], n: [1, 1, 1, 1, 1, 1, 1, 1], t: [0, 0, 0, 0, 0, 0, 0, 0],
				a: [-1, -1, -1, -1, -1, -1, -1, -1] }
			break
		case "wu_castle":
			_d = { sp: [bgo_wu_castle_00, bgo_wu_castle_01, bgo_wu_castle_02, bgo_wu_castle_03],
				k: [0.1718, 0.1719, 0.3287, 0.7708], x0: [-335.8789, -335.8789, -298.8339, -400],
				v: [0, 0, 0, 0], n: [1, 1, 1, 1], t: [0, 0, 0, 0],
				a: [-1, [0.35, 1, 1200], -1, -1] }
			break
		case "wu_castle_n":
			_d = { sp: [bgo_wu_castle_n_00, bgo_wu_castle_n_01, bgo_wu_castle_n_02, bgo_wu_castle_n_03],
				k: [0.0256, 0.0525, 0.0646, 0.1163], x0: [-96, -295.3214, -276, -308.1596],
				v: [0, 0, 0, 0], n: [1, 1, 1, 1], t: [0, 0, 0, 0],
				a: [-1, -1, -1, -1] }
			break
		case "wu_desert":
			_d = { sp: [bgo_wu_desert_00, bgo_wu_desert_01, bgo_wu_desert_02, bgo_wu_desert_03, bgo_wu_desert_04, bgo_wu_desert_05, bgo_wu_desert_06, bgo_wu_desert_07, bgo_wu_desert_08],
				k: [0.0409, 0.0434, 0.046, 0.0505, 0.0715, 0.072, 0.1147, 0.117, 0.1612], x0: [-260.4672, -96, -96, -96, -96, -96, -96, -749.1835, -96],
				v: [0.55, 0, 0, 0, 0, 0, 0, 0.18, 0], n: [1, 1, 1, 1, 1, 1, 1, 1, 1], t: [0, 0, 0, 0, 0, 0, 0, 0, 0],
				a: [-1, -1, -1, -1, -1, -1, -1, -1, -1] }
			break
		case "wu_forest":
			_d = { sp: [bgo_wu_forest_00, bgo_wu_forest_01, bgo_wu_forest_02, bgo_wu_forest_03, bgo_wu_forest_04, bgo_wu_forest_05],
				k: [0.0295, 0.0487, 0.0717, 0.1039, 0.1538, 0.3141], x0: [-96, -242.1696, -422.6915, -90.9841, -225.1973, -360.9025],
				v: [0, 0, 0, 0, 0, 0], n: [1, 1, 1, 1, 1, 1], t: [0, 0, 0, 0, 0, 0],
				a: [-1, -1, -1, -1, -1, -1] }
			break
		case "wu_ghost":
			_d = { sp: [bgo_wu_ghost_00, bgo_wu_ghost_01, bgo_wu_ghost_02, bgo_wu_ghost_03],
				k: [0.4323, 0.5327, 0.5327, 0.8872], x0: [-209.5912, -824.0314, -824.0314, -152],
				v: [0, 0, 0, 0], n: [1, 1, 1, 1], t: [0, 0, 0, 0],
				a: [-1, -1, [0.8, 1, 2000], -1] }
			break
		case "wu_ghost_n":
			_d = { sp: [bgo_wu_ghost_n_00, bgo_wu_ghost_n_01],
				k: [0.5331, 0.8872], x0: [52, -152],
				v: [0, 0], n: [1, 1], t: [0, 0],
				a: [-1, -1] }
			break
		case "wu_ground":
			_d = { sp: [bgo_wu_ground_00, bgo_wu_ground_01, bgo_wu_ground_02, bgo_wu_ground_03, bgo_wu_ground_04, bgo_wu_ground_05, bgo_wu_ground_06, bgo_wu_ground_07, bgo_wu_ground_08, bgo_wu_ground_09],
				k: [0.03, 0.032, 0.0445, 0.052, 0.055, 0.0597, 0.0649, 0.0714, 0.1013, 0.1302], x0: [-291.0751, -96, -96, -191.078, 593.2736, -396.785, -96, -96, -96, -96],
				v: [0, 0, 0, 0.026, 0.073, 0.139, 0, 0, 0, 0], n: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1], t: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
				a: [-1, -1, -1, -1, -1, -1, -1, -1, -1, -1] }
			break
		case "wu_underground_n":
		case "wu_forest_n":
		case "wu_sky_n":
		case "wu_desert_n":
		case "wu_snow_n":
		case "wu_fall_n":
		case "wu_beach_n":
		case "wu_ground_n":
			_d = { sp: [bgo_wu_ground_n_00, bgo_wu_ground_n_01, bgo_wu_ground_n_02],
				k: [0.024, 0.029, 0.0301], x0: [-96, -374.4159, -400],
				v: [0, 0.026, 0.026], n: [1, 1, 1], t: [0, 0, 0],
				a: [-1, [0.3, 1, 1000], -1] }
			break
		case "wu_sky":
			_d = { sp: [bgo_wu_sky_00, bgo_wu_sky_01, bgo_wu_sky_02, bgo_wu_sky_03, bgo_wu_sky_04, bgo_wu_sky_05, bgo_wu_sky_06, bgo_wu_sky_07],
				k: [0.0245, 0.037, 0.0624, 0.0815, 0.1035, 0.2343, 0.3377, 0.505], x0: [-135.5431, 24, 12, 40, -36, 156, 224, 892],
				v: [0, 0, 0.077, 0.085, 0.088, 0.41, 0.564, 0.81], n: [1, 1, 1, 1, 1, 1, 1, 1], t: [0, 0, 0, 0, 0, 0, 0, 0],
				a: [-1, -1, -1, -1, -1, -1, -1, -1] }
			break
		case "wu_snow":
			_d = { sp: [bgo_wu_snow_00, bgo_wu_snow_01, bgo_wu_snow_02, bgo_wu_snow_03, bgo_wu_snow_04, bgo_wu_snow_05, bgo_wu_snow_06, bgo_wu_snow_07, bgo_wu_snow_08, bgo_wu_snow_09, bgo_wu_snow_10, bgo_wu_snow_11],
				k: [0.0392, 0.0401, 0.0405, 0.0441, 0.047, 0.0473, 0.052, 0.0707, 0.1106, 0.1379, 0.2582, 0.4154], x0: [-141.616, -96, 28.0791, 485.8007, 391.6337, -239.6437, 328.0651, -185.4089, -34.092, 6.8387, -408.9359, -286.4909],
				v: [0, 0, 0.02, 0.044, 0.086, 0, 0.156, 0, 0, 0, 0, 0], n: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], t: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
				a: [-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1] }
			break
		case "wu_underground":
			_d = { sp: [bgo_wu_underground_00, bgo_wu_underground_01, bgo_wu_underground_02, bgo_wu_underground_03],
				k: [0.45, 0.6, 0.7015, 0.8631], x0: [-300, 136, 492, 692],
				v: [0, 0, 0, 0], n: [1, 1, 1, 1], t: [0, 0, 0, 0],
				a: [-1, -1, -1, -1] }
			break
		case "wu_underwater":
			_d = { sp: [bgo_wu_underwater_00, bgo_wu_underwater_01, bgo_wu_underwater_02, bgo_wu_underwater_03, bgo_wu_underwater_04, bgo_wu_underwater_05],
				k: [0.1897, 0.245, 0.4346, 0.5, 0.5216, 0.6204], x0: [-346.1105, -451.6985, 16.6358, -1419.9261, 63.3735, -1282.7007],
				v: [0, 0, 0, 0, 0, 0], n: [1, 1, 1, 1, 1, 1], t: [0, 0, 0, 0, 0, 0],
				a: [-1, -1, -1, -1, -1, -1] }
			break
		case "wu_underwater_n":
			_d = { sp: [bgo_wu_underwater_n_00, bgo_wu_underwater_n_01, bgo_wu_underwater_n_02, bgo_wu_underwater_n_03, bgo_wu_underwater_n_04, bgo_wu_underwater_n_05],
				k: [0.1897, 0.245, 0.4346, 0.5, 0.5216, 0.6204], x0: [-350.1105, -451.6985, 16.6358, -1419.9261, 63.3735, -1282.7007],
				v: [0, 0, 0, 0, 0, 0], n: [1, 1, 1, 1, 1, 1], t: [0, 0, 0, 0, 0, 0],
				a: [-1, -1, -1, -1, -1, -1] }
			break
	}
	global.bgo_tema = _t;
	global.bgo_datos = _d;
	return _d;
}

/// Sprites de cada capa para el tema actual en NSMBU (o -1 si no es NSMBU)
function scr_bg_sprites_nsmbu() {
	if (global.apariencia != 3) return -1;
	var _of = scr_bg_oficial();
	if (is_struct(_of)) return _of.sp;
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
		layer_background_alpha(_b, 1);
		if (i > 0) layer_set_visible(_c[i], true);
	}
	// Como en la 3.5.1: la capa 4 no se repite en horizontal en el desierto
	if (_c[4] != -1 && layer_background_get_id(_c[4]) != -1)
		layer_background_htiled(layer_background_get_id(_c[4]), global.bg_level != "desert" || is_struct(scr_bg_oficial()));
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
	// Fondos oficiales: cada capa con la profundidad de su modelo
	var _of = scr_bg_oficial(), _nof = 0;
	if (is_struct(_of))
	{
		_nof = array_length(_of.k);
		_fx = array_create(_nof, 0); _sx = array_create(_nof, 0); _oy = []; _deriva = true;
		for (var i = 0; i < _nof; i++) { _fx[i] = 1 - _of.k[i]; _sx[i] = -10 * _of.v[i]; }
		_fy = _fx;
	}
	if (!variable_global_exists("bg_spd")) global.bg_spd = 0;
	if (_avanza && _deriva && _ed == 0) global.bg_spd += 0.1;
	var spd = global.bg_spd;
	// En 3D World las capas que en NSMBU son nubes llevan otras partes del paisaje: no se desplazan solas
	if (variable_global_exists("e3dw_activo") && global.e3dw_activo && _nof == 0) spd = 0;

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
		var _x0 = (_nof > 0) ? _of.x0[i] : 0;
		layer_x(_c[i], suave_c(_cx * _fx[i] + _x0 - spd * _s));
	}
	for (var i = 0; i < array_length(_fy) && i < 16; i++)
	{
		if (_c[i] == -1) continue;
		var _o = (i < array_length(_oy)) ? _oy[i] : 0;
		var _y = _sigue ? (_cy * _fy[i] + _ch + _ch * (1 - _fy[i]) + spd * _o) : spd * _o;
		layer_y(_c[i], suave_cy(_y + _dv));
	}
	if (!_avanza) return true;
	if (_nof > 0) efx_capas();
	// Fondos oficiales: fotogramas (banderas, arena) y luces que van y vienen, al compás de la deriva
	for (var i = 0; i < _nof && i < 16; i++)
	{
		if (_c[i] == -1) continue;
		var _bo = layer_background_get_id(_c[i]);
		if (_bo == -1) continue;
		if (_of.n[i] > 1) layer_background_index(_bo, floor(spd * 10 * _of.n[i] / _of.t[i]) mod _of.n[i]);
		var _al = _of.a[i];
		if (is_array(_al)) layer_background_alpha(_bo, _al[0] + (_al[1] - _al[0]) * (0.5 - 0.5 * cos(spd * 10 * 2 * pi / _al[2])));
	}
	// Capas animadas: solo se mueven jugando
	if (_n == 0 && !_nw && _nof == 0)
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
