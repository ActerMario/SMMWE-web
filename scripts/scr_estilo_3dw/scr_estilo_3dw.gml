// Estilo Super Mario 3D World (no existe en 3.5.1). Por dentro es NSMBU (global.apariencia = 3)
// con global.estilo_3dw = 1: cada sprite NSMBU de la lista toma el dibujo de su s3dw_<nombre>
// (importados del pack con tools/importar_3dw.py) y al volver a NSMBU recupera una copia del
// original. Así el resto del juego no cambia: las comprobaciones de "apariencia == 3" siguen igual.
// El nivel lo guarda en la clave "estilo_3dw" (los que no la tienen son NSMBU).

// Pone o quita los sprites de 3D World y de Newer según el estilo actual (se llama cada paso desde
// obj_persistent y al elegir estilo en el editor). Newer (scr_newer) se quita antes y se pone después,
// para que las copias de los originales sean siempre las de NSMBU
function estilo_3dw_sync() {
	// Al cambiar de estilo se sueltan los dibujos del anterior: si no, se iban sumando y, tras un nivel de Wii, iba todo lento
	static _antes = -1
	if (!IS_WEB)
	{
		var _e = global.apariencia * 10 + (variable_global_exists("estilo_3dw") ? global.estilo_3dw : 0)
		if (_antes != -1 && _antes != _e) dibujos_suelta()
		_antes = _e
	}
	newer_sync(false)
	estilo_3dw_poner()
	newer_sync(true)
}
function estilo_3dw_poner() {
	if (!variable_global_exists("estilo_3dw")) global.estilo_3dw = 0
	if (!variable_global_exists("e3dw_activo"))
	{
		global.e3dw_activo = false
		global.e3dw_copias = []
	}
	var _quiero = (global.estilo_3dw == 1 && global.apariencia == 3)
	estilo_3dw_mario_sync(_quiero)
	if (_quiero == global.e3dw_activo) exit
	// Con el tema glitch puesto, primero se quitan sus sprites (glitch_sync los vuelve a poner luego)
	glitch_quitar()
	var _l = estilo_3dw_lista()
	var _n = array_length(_l)
	// La primera vez se guardan los originales. sprite_duplicate copia cada fotograma a un canvas
	// nuevo (con 316 sprites y fondos grandes congelaba el móvil), así que se duplica un sprite
	// diminuto para tener el hueco y sprite_assign le pasa el original, que solo copia referencias
	if (array_length(global.e3dw_copias) == 0)
	{
		for (var i = 0; i < _n; i++)
		{
			var _s0 = asset_get_index(_l[i])
			var _c = -1
			if (_s0 >= 0)
			{
				_c = sprite_hueco()
				sprite_assign(_c, _s0)
			}
			global.e3dw_copias[i] = _c
		}
	}
	for (var i = 0; i < _n; i++)
	{
		var _s = asset_get_index(_l[i])
		if (_s < 0) continue
		if (_quiero)
		{
			var _p = asset_get_index("s3dw_" + _l[i])
			if (_p >= 0) sprite_assign(_s, _p)
		}
		else if (global.e3dw_copias[i] >= 0)
			sprite_assign(_s, global.e3dw_copias[i])
	}
	global.e3dw_activo = _quiero
}

// Suelta las láminas de dibujos cargadas en la gráfica; las que hagan falta vuelven solas al dibujarlas
function dibujos_suelta() {
	if (IS_WEB) exit
	var _g = texturegroup_get_names()
	for (var i = 0; i < array_length(_g); i++)
	{
		if (string_copy(_g[i], 1, 2) == "__") continue   // (las del motor)
		var _t = texturegroup_get_textures(_g[i])
		for (var j = 0; j < array_length(_t); j++) texture_flush(_t[j])
	}
}

// Mario de 3D World (aparte: con otro personaje manda él; ver luigi_nsmbu_sync)
function estilo_3dw_mario_sync(_estilo) {
	if (!variable_global_exists("e3dw_mario")) { global.e3dw_mario = false; global.e3dw_mcopias = [] }
	var _quiero = _estilo && !(pj_principal() >= 1 && global.apariencia == 3)
	if (_quiero == global.e3dw_mario && array_length(global.e3dw_mcopias) > 0) exit
	var _l = estilo_3dw_mario_lista()
	var _n = array_length(_l)
	// Los originales se guardan la primera vez (al arrancar, antes de que Luigi cambie nada)
	if (array_length(global.e3dw_mcopias) == 0)
		for (var i = 0; i < _n; i++)
		{
			var _s0 = asset_get_index(_l[i])
			var _c = -1
			if (_s0 >= 0) { _c = sprite_hueco(); sprite_assign(_c, _s0) }
			global.e3dw_mcopias[i] = _c
		}
	if (_quiero == global.e3dw_mario) exit
	// Con Luigi aún puesto se espera a que lo quite (si no, se mezclarían)
	if (_quiero && variable_global_exists("lui_puesto") && global.lui_puesto != 0) exit
	for (var i = 0; i < _n; i++)
	{
		var _s = asset_get_index(_l[i])
		if (_s < 0) continue
		if (_quiero)
		{
			var _p = asset_get_index("s3dw_" + _l[i])
			if (_p >= 0) sprite_assign(_s, _p)
		}
		else if (global.e3dw_mcopias[i] >= 0)
			sprite_assign(_s, global.e3dw_mcopias[i])
	}
	global.e3dw_mario = _quiero
}
// (antes de poner a otro personaje, ver luigi_nsmbu_sync)
function estilo_3dw_mario_quitar() {
	if (!variable_global_exists("e3dw_mario") || !global.e3dw_mario) exit
	var _l = estilo_3dw_mario_lista(), _n = array_length(_l)
	for (var i = 0; i < _n; i++)
	{
		var _s = asset_get_index(_l[i])
		if (_s >= 0 && global.e3dw_mcopias[i] >= 0) sprite_assign(_s, global.e3dw_mcopias[i])
	}
	global.e3dw_mario = false
}

// Estilo guardado en un nivel: 1 = 3D World, 2 = Newer (0 si no tiene)
function estilo_3dw_de(_map) {
	var _v = ds_map_find_value(_map, "estilo_3dw")
	if (is_undefined(_v)) return 0
	_v = real(_v)
	if (_v == 1 || _v == 2) return _v
	return 0
}

// Fotograma del logo del estilo actual en spr_carteles (5 = 3D World, 6 = Newer)
function estilo_logo() {
	if (global.apariencia == 3 && variable_global_exists("estilo_3dw") && global.estilo_3dw == 1) return 5
	if (newer_es()) return 6
	return global.apariencia
}

// Sprites NSMBU que cambian en 3D World
function estilo_3dw_lista() {
	return [
		"bg_NSMBU_airship_1", "bg_NSMBU_airship_2", "bg_NSMBU_airship_3", "bg_NSMBU_airship_4",
		"bg_NSMBU_airship_5", "bg_NSMBU_airship_night_1", "bg_NSMBU_airship_night_2", "bg_NSMBU_airship_night_3",
		"bg_NSMBU_airship_night_4", "bg_NSMBU_airship_night_5", "bg_NSMBU_airship_night_6", "bg_NSMBU_autumn_1",
		"bg_NSMBU_autumn_2", "bg_NSMBU_autumn_3", "bg_NSMBU_autumn_4", "bg_NSMBU_beach_0",
		"bg_NSMBU_beach_1", "bg_NSMBU_beach_2", "bg_NSMBU_beach_3", "bg_NSMBU_beach_4",
		"bg_NSMBU_beach_5", "bg_NSMBU_castle_1", "bg_NSMBU_castle_2", "bg_NSMBU_castle_3",
		"bg_NSMBU_desert_1", "bg_NSMBU_desert_2", "bg_NSMBU_desert_3", "bg_NSMBU_desert_4",
		"bg_NSMBU_desert_5", "bg_NSMBU_forest_1", "bg_NSMBU_forest_2", "bg_NSMBU_forest_3",
		"bg_NSMBU_forest_4", "bg_NSMBU_forest_5", "bg_NSMBU_forest_6", "bg_NSMBU_forest_7",
		"bg_NSMBU_ghost_house_1", "bg_NSMBU_ghost_house_2", "bg_NSMBU_ghost_night", "bg_NSMBU_night",
		"bg_NSMBU_night", "bg_NSMBU_overworld_0", "bg_NSMBU_overworld_1", "bg_NSMBU_overworld_2",
		"bg_NSMBU_overworld_3", "bg_NSMBU_overworld_4", "bg_NSMBU_overworld_5", "bg_NSMBU_overworld_6",
		"bg_NSMBU_sky_1", "bg_NSMBU_sky_2", "bg_NSMBU_sky_3", "bg_NSMBU_sky_4",
		"bg_NSMBU_sky_5", "bg_NSMBU_sky_6", "bg_NSMBU_snow_0", "bg_NSMBU_snow_1",
		"bg_NSMBU_snow_2", "bg_NSMBU_snow_3", "bg_NSMBU_snow_4", "bg_NSMBU_snow_5",
		"bg_NSMBU_underground", "bg_NSMBU_underwater_0", "bg_NSMBU_underwater_0", "spr_arrow_res",
		"spr_billbanzai_red_i", "spr_billbanzai_red_res", "spr_billbanzai_red", "spr_blooper_res",
		"spr_boo_stretch_res", "spr_bumper_res", "spr_cards_NSMBU", "spr_chainchomp_b_res",
		"spr_chainchomp_night_b_res", "spr_chainchomp_night_res", "spr_chainchomp_res", "spr_charginchuck_res",
		"spr_door_lock_res", "spr_DSM_NSMBU_lives", "spr_firebar_base", "spr_galoomba2_deads",
		"spr_galoomba_deads", "spr_goomba_b_res", "spr_goomba_res", "spr_goombrat_res",
		"spr_grinder_res", "spr_grinder", "spr_koopa_red_res", "spr_koopa_res",
		"spr_noteblock_s", "spr_NSMBU_1up", "spr_NSMBU_angrysun_idle", "spr_NSMBU_arrow_start",
		"spr_NSMBU_banzaibill", "spr_NSMBU_block_dark", "spr_NSMBU_block_gold", "spr_NSMBU_block_ice",
		"spr_NSMBU_block_night", "spr_NSMBU_block_rock", "spr_NSMBU_block", "spr_NSMBU_blooper",
		"spr_NSMBU_blooper_up", "spr_NSMBU_boo_ghost_hidden", "spr_NSMBU_boo_ghost_res", "spr_NSMBU_boo_ghost",
		"spr_NSMBU_boo_light", "spr_NSMBU_boo_overworld_hidden", "spr_NSMBU_boo_overworld_res", "spr_NSMBU_boo_overworld",
		"spr_NSMBU_boo_stretch_hide", "spr_NSMBU_boo_stretch", "spr_NSMBU_bouncycloud_b", "spr_NSMBU_bouncycloud_idle",
		"spr_NSMBU_bumper", "spr_NSMBU_cannonball", "spr_NSMBU_cannon_anim", "spr_NSMBU_cannon_red_anim",
		"spr_NSMBU_cannon_red", "spr_NSMBU_cannon_smoke", "spr_NSMBU_cannon", "spr_NSMBU_castle_front",
		"spr_NSMBU_castle", "spr_NSMBU_chainchomp_b", "spr_NSMBU_chainchomp_deads", "spr_NSMBU_chainchomp",
		"spr_NSMBU_chain_b", "spr_NSMBU_chain", "spr_NSMBU_champicoptero_res", "spr_NSMBU_champicoptero", "spr_NSMBU_superacorn", "spr_NSMBU_superacorn_res", "spr_NSMBU_penguin", "spr_NSMBU_penguin_suit_res",
		"spr_NSMBU_charginchuck_damage", "spr_NSMBU_charginchuck_jump", "spr_NSMBU_charginchuck_stop", "spr_NSMBU_charginchuck",
		"spr_NSMBU_charginchuck_wakeup", "spr_NSMBU_charginchuck_walk", "spr_NSMBU_claw_chain", "spr_NSMBU_claw",
		"spr_NSMBU_coin", "spr_NSMBU_decoracion_1_night", "spr_NSMBU_decoracion_1", "spr_NSMBU_decoracion_2_night",
		"spr_NSMBU_decoracion_2", "spr_NSMBU_decoracion_3_night", "spr_NSMBU_decoracion_3", "spr_NSMBU_decoracion_4_night",
		"spr_NSMBU_decoracion_4", "spr_NSMBU_decoracion_beach_night", "spr_NSMBU_decoracion_beach", "spr_NSMBU_donut_fall",
		"spr_NSMBU_donut", "spr_NSMBU_doorlock_anim_key", "spr_NSMBU_doorlock_anim", "spr_NSMBU_doorlock_unlock_close",
		"spr_NSMBU_doorlock_unlock", "spr_NSMBU_door_close", "spr_NSMBU_door", "spr_NSMBU_door_switch_close",
		"spr_NSMBU_door_switch_outline", "spr_NSMBU_door_switch", "spr_NSMBU_effect_powerup", "spr_NSMBU_explotion",
		"spr_NSMBU_flagpole", "spr_NSMBU_flag_base", "spr_NSMBU_floruga_angry_body", "spr_NSMBU_floruga_angry_head",
		"spr_NSMBU_floruga_body", "spr_NSMBU_floruga_head", "spr_NSMBU_goomba_b", "spr_NSMBU_goomba_deads",
		"spr_NSMBU_goomba_stomped", "spr_NSMBU_goomba", "spr_NSMBU_goombrat_stomped", "spr_NSMBU_goombrat",
		"spr_NSMBU_grinder_support", "spr_NSMBU_ground10", "spr_NSMBU_ground11", "spr_NSMBU_ground12",
		"spr_NSMBU_ground13", "spr_NSMBU_ground14", "spr_NSMBU_ground2", "spr_NSMBU_ground3",
		"spr_NSMBU_ground4", "spr_NSMBU_ground5", "spr_NSMBU_ground6_night", "spr_NSMBU_ground6",
		"spr_NSMBU_ground7", "spr_NSMBU_ground8", "spr_NSMBU_ground9", "spr_NSMBU_ground_night",
		"spr_NSMBU_ground", "spr_NSMBU_happymoon", "spr_NSMBU_hoja", "spr_NSMBU_ice_coinblock",
		"spr_NSMBU_ice_coin", "spr_NSMBU_key_deads", "spr_NSMBU_key", "spr_NSMBU_keyflip", "spr_NSMBU_koopa_red",
		"spr_NSMBU_koopa_red_wakeup", "spr_NSMBU_koopa", "spr_NSMBU_koopa_wakeup", "spr_NSMBU_mp1_overworld",
		"spr_NSMBU_mp2_overworld", "spr_NSMBU_mp3_overworld", "spr_NSMBU_mushroom", "spr_NSMBU_musicblock",
		"spr_NSMBU_noteblock", "spr_NSMBU_nube", "spr_NSMBU_oneway", "spr_NSMBU_onoffblock_off",
		"spr_NSMBU_onoffblock_on", "spr_NSMBU_onoffblock_verde", "spr_NSMBU_onoffblock_rosa", "spr_riel_bola", "spr_NSMBU_onoffplatform_blue", "spr_NSMBU_onoffplatform_verde", "spr_NSMBU_onoffplatform_rosa", "spr_NSMBU_onoffplatform", "spr_NSMBU_pblock",
		"spr_NSMBU_pinchos_night", "spr_NSMBU_pinchos", "spr_NSMBU_spikeblock", "spr_NSMBU_balancin", "spr_NSMBU_pboton", "spr_NSMBU_dashpanel", "spr_NSMBU_nswitch", "spr_NSMBU_pink_coin", "spr_NSMBU_pipes_part",
		"spr_NSMBU_pipes", "spr_NSMBU_platform_blue", "spr_NSMBU_platform", "spr_NSMBU_podoboo_b",
		"spr_NSMBU_podoboo", "spr_NSMBU_points", "spr_NSMBU_pow_explode", "spr_NSMBU_pow",
		"spr_NSMBU_pplant_deads", "spr_NSMBU_pplant", "spr_NSMBU_pswitch", "spr_NSMBU_qblock_dark",
		"spr_NSMBU_qblock_empty", "spr_NSMBU_qblock_night", "spr_NSMBU_qblock", "spr_NSMBU_shard",
		"spr_NSMBU_shell_deads", "spr_NSMBU_shell_red", "spr_NSMBU_shell_spiny_deads", "spr_NSMBU_shell_spiny_empty_deads",
		"spr_NSMBU_shell", "spr_NSMBU_smoke_floruga", "spr_NSMBU_sparkles_coin", "spr_NSMBU_spike_ball_b",
		"spr_NSMBU_spike_ball_part", "spr_NSMBU_spike_ball", "spr_NSMBU_spike", "spr_NSMBU_spike_throw_snow",
		"spr_NSMBU_spike_throw", "spr_NSMBU_spinthump", "spr_NSMBU_spiny_dead", "spr_NSMBU_spiny",
		"spr_NSMBU_spiny_wings", "spr_NSMBU_spring_end", "spr_NSMBU_spring_land", "spr_NSMBU_spring",
		"spr_NSMBU_ssp1_airship_night", "spr_NSMBU_ssp1_airship", "spr_NSMBU_ssp1_autumn", "spr_NSMBU_ssp1_beach",
		"spr_NSMBU_ssp1_castle", "spr_NSMBU_ssp1_desert", "spr_NSMBU_ssp1_forest", "spr_NSMBU_ssp1_ghost",
		"spr_NSMBU_ssp1_mountain", "spr_NSMBU_ssp1_overworld_night", "spr_NSMBU_ssp1_overworld", "spr_NSMBU_ssp1_sky",
		"spr_NSMBU_ssp1_snow", "spr_NSMBU_ssp1_underground", "spr_NSMBU_ssp2_airship_night", "spr_NSMBU_ssp2_airship",
		"spr_NSMBU_ssp2_autumn", "spr_NSMBU_ssp2_beach", "spr_NSMBU_ssp2_castle", "spr_NSMBU_ssp2_desert",
		"spr_NSMBU_ssp2_forest", "spr_NSMBU_ssp2_ghost", "spr_NSMBU_ssp2_mountain", "spr_NSMBU_ssp2_overworld_night",
		"spr_NSMBU_ssp2_overworld", "spr_NSMBU_ssp2_sky", "spr_NSMBU_ssp2_snow", "spr_NSMBU_ssp2_underground",
		"spr_NSMBU_ssp3_airship_night", "spr_NSMBU_ssp3_airship", "spr_NSMBU_ssp3_autumn", "spr_NSMBU_ssp3_beach",
		"spr_NSMBU_ssp3_castle", "spr_NSMBU_ssp3_desert", "spr_NSMBU_ssp3_forest", "spr_NSMBU_ssp3_ghost",
		"spr_NSMBU_ssp3_mountain", "spr_NSMBU_ssp3_overworld_night", "spr_NSMBU_ssp3_overworld", "spr_NSMBU_ssp3_sky",
		"spr_NSMBU_ssp3_snow", "spr_NSMBU_ssp3_underground", "spr_NSMBU_star", "spr_NSMBU_thwomp_h",
		"spr_NSMBU_thwomp", "spr_NSMBU_thwomp_rojo", "spr_NSMBU_thwomp_h_rojo", "spr_SMW_thwomp_res_rojo", "spr_NSMBU_thwomp_hielo", "spr_NSMBU_thwomp_h_hielo", "spr_SMW_thwomp_res_hielo", "spr_NSMBU_thwomp_morado", "spr_NSMBU_thwomp_h_morado", "spr_SMW_thwomp_res_morado", "spr_NSMBU_torbellino", "spr_NSMBU_water", "spr_oneway_res",
		"spr_pipebase", "spr_base_vacia", "spr_coinbase", "spr_keybase", "spr_podoboo_res", "spr_pplant_res", "spr_skewer_base",
		"spr_skewer_res", "spr_SMW_thwomp_res", "spr_spike_ball_b_res", "spr_spike_ball_night_res",
		"spr_spike_ball_res", "spr_spike_deads", "spr_spike_res", "spr_spiny_res",
		"spr_spring_land_res", "spr_tile_grid", "spr_water_beach_down", "spr_water_down"
	]
}

// Relieve del suelo en 3D World (ver obj_relieve_3dw). Como si la cámara estuviera un poco por
// arriba: el fondo de cada bloque se va hacia un punto de fuga en el centro, cerca de lo alto de
// la pantalla. Lo de abajo enseña más la cara de arriba y lo de arriba se ve casi plano; lo de los
// lados enseña un poco el lateral que mira al centro.
// Jugando, el frente del suelo se dibuja medio relieve hacia delante y el fondo medio hacia atrás:
// así Mario, los enemigos y las decoraciones (que no se mueven) quedan pisando en medio de la cara
// de arriba, como en 3D World. global.rel_a/rel_vx/rel_vy los pone obj_relieve_3dw al empezar a dibujar
#macro RELIEVE_FY 0.07      // cuánto se ve la cara de arriba por cada píxel por debajo del horizonte
#macro RELIEVE_FX 0.03      // y el lateral por cada píxel de separación del centro
#macro RELIEVE_HORIZONTE 16 // píxeles desde lo alto de la pantalla

// Hay relieve ahora mismo (jugando)
function relieve_3dw_on() {
	return variable_global_exists("rel_juego") && global.rel_juego == true && global.rel_a > 0
}
// En el editor, mientras sale o se va el relieve (el suelo va adelantado igual que jugando, para que
// al cambiar entre jugar y editar no pegue un salto)
function relieve_3dw_ed() {
	return variable_global_exists("rel_juego") && global.rel_juego == false && global.rel_a > 0
}
// Desplazamiento entero del fondo de un bloque con centro (_cx, _cy)
function relieve_3dw_dx(_cx) { return (global.rel_vx - _cx) * RELIEVE_FX * global.rel_a }
function relieve_3dw_dy(_cy) { return min(0, (global.rel_vy - _cy) * RELIEVE_FY) * global.rel_a }

// Dibuja una pieza desplazada t veces su relieve (t = -0.5 el frente jugando, hasta 0.5 el fondo).
// Se calculan las esquinas (no el centro) y la pieza se estira hasta ellas: dos piezas vecinas
// comparten borde y no quedan rendijas de 1 píxel entre ellas al redondear
function relieve_3dw_pinta(_spr, _img, _x, _y, _t, _col, _alpha) {
	var _w = sprite_get_width(_spr), _h = sprite_get_height(_spr)
	var _xo = sprite_get_xoffset(_spr), _yo = sprite_get_yoffset(_spr)
	var _l = _x - _xo, _tp = _y - _yo
	// De lado solo se va hacia el fondo (el frente no se mueve de lado: si no, se despegaba del
	// borde de la pantalla) y lo que toca el borde del nivel tampoco
	var _tx = max(_t, 0)
	var _L = round(_l + ((_l <= 0) ? 0 : relieve_3dw_dx(_l) * _tx)), _R = round(_l + _w + ((_l + _w >= room_width) ? 0 : relieve_3dw_dx(_l + _w) * _tx))
	var _T = round(_tp + relieve_3dw_dy(_tp) * _t), _B = round(_tp + _h + relieve_3dw_dy(_tp + _h) * _t)
	var _sx = (_R - _L) / _w, _sy = (_B - _T) / _h
	draw_sprite_ext(_spr, _img, _L + _xo * _sx, _T + _yo * _sy, _sx, _sy, 0, _col, _alpha)
}

// Tabla: con _n capas, cuál toca en cada rel_capa (0 = ninguna). Antes se buscaba en cada pieza y cada capa
function relieve_3dw_ks() {
	var _t = array_create(36, 0)
	for (var _n = 1; _n <= 5; _n++)
		for (var _k = 1; _k <= _n; _k++)
			_t[_n * 6 + ceil(_k / _n * 5)] = _k
	return _t
}

// Dibuja una pieza de suelo con su relieve detrás. _t0 = dónde va el frente (en fracciones del
// relieve: -0.5 jugando, 0 en el editor) ; _frente = dibujar también el frente
function relieve_3dw_dibujar(_spr, _img, _x, _y, _xs, _ys, _alpha, _t0, _frente) {
	var _w = sprite_get_width(_spr), _h = sprite_get_height(_spr)
	var _cx = _x - sprite_get_xoffset(_spr) + _w / 2, _cy = _y - sprite_get_yoffset(_spr) + _h / 2
	// Una capa cada 2 píxeles (como mucho 5): se ve igual y se dibuja la mitad
	var _n = min(5, ceil(max(abs(relieve_3dw_dx(_cx)), abs(relieve_3dw_dy(_cy))) / 2))
	var _k1 = 1, _k2 = _n
	// El suelo se dibuja capa a capa, de la del fondo a la de delante (rel_capa, 5 a 1): pieza a pieza, el lateral
	// oscuro de una quedaba encima de la de al lado y salían rayitas verticales en las uniones de las rampas
	if (global.rel_capa > 0)
	{
		_k1 = global.rel_ks[_n * 6 + global.rel_capa]
		_k2 = _k1
		if (_k1 == 0) exit
	}
	for (var k = _k2; k >= _k1; k--)
	{
		var _v = round(215 - (k / _n) * 70)
		relieve_3dw_pinta(_spr, _img, _x, _y, _t0 + k / _n, make_color_rgb(_v, _v, _v), _alpha)
	}
	if (_frente) relieve_3dw_pinta(_spr, _img, _x, _y, _t0, c_white, _alpha)
}

// ¿Es una pieza de suelo? (las decoraciones, obj_modelbgo_dec, también salen del suelo, pero solo
// las rampas llevan rel_suelo)
function relieve_3dw_es_suelo() {
	return object_index == obj_modelbgo || object_index == obj_modelsolid || variable_instance_exists(id, "rel_suelo")
}
// Dibujo normal de una pieza (obj_modelsolid / obj_modelbgo): con relieve, el frente va adelantado
function relieve_3dw_frente() {
	// Solo las piezas de suelo: las decoraciones (obj_modelbgo_dec, hija de obj_modelbgo) se quedan
	// donde están, encima del suelo
	if (!relieve_3dw_on()) { draw_self(); exit }
	// La valla / el arco: por delante de Mario, adelantado como el frente del suelo
	if (variable_instance_exists(id, "dec_frente"))
	{
		relieve_3dw_pinta(sprite_index, image_index, x, y, -0.5, image_blend, image_alpha)
		exit
	}
	// (las demás decoraciones las dibuja obj_relieve_3dw, en la parte de atrás del relieve)
	if (!relieve_3dw_es_suelo()) exit
	relieve_3dw_pinta(sprite_index, image_index, x, y, -0.5, image_blend, image_alpha)
}

// Todas las piezas de suelo de la cola (se vacía) y el suelo de la salida/meta, capa a capa
function relieve_3dw_capas(_pq, _x1, _y1, _x2, _y2) {
	var _l = [], _n = 0
	while (!ds_priority_empty(_pq))
	{
		// (solo las que tienen borde: casi todas son de dentro del suelo y las tapan sus vecinas)
		var _p = ds_priority_delete_max(_pq), _si = false
		with (_p) _si = relieve_3dw_vale(_x1, _y1, _x2, _y2)
		if (_si)
		{
			_l[_n] = _p
			_n++
		}
	}
	ds_priority_destroy(_pq)
	for (var c = 5; c >= 1; c--)
	{
		global.rel_capa = c
		for (var i = 0; i < _n; i++)
		{
			var _q = _l[i]
			with (_q) relieve_3dw_dibujar(sprite_index, image_index, x, y, image_xscale, image_yscale, image_alpha, -0.5, false)
		}
		with (obj_ground2) relieve_3dw_suelo2(_x1, _x2, -0.5)
		with (obj_ground3) relieve_3dw_suelo2(_x1, _x2, -0.5)
	}
	global.rel_capa = 0
}

// ¿Lleva relieve esta pieza? (lo dibuja obj_relieve_3dw por detrás de todo el suelo)
function relieve_3dw_vale(_x1, _y1, _x2, _y2) {
	if (x < _x1 || x > _x2 || y < _y1 || y > _y2 || !visible || sprite_index < 0) return false
	if (!relieve_3dw_es_suelo() && object_index != obj_ground) return false   // las decoraciones no tienen relieve
	var _w = sprite_get_width(sprite_index), _h = sprite_get_height(sprite_index)
	var _xo = x - sprite_get_xoffset(sprite_index), _yo = y - sprite_get_yoffset(sprite_index)
	// ¿Tiene algún hueco arriba o a los lados? (se mira una vez; las de dentro las tapan sus vecinas)
	// (las del editor se pueden mover: se vuelve a mirar cada vez que el relieve sale o se va, no en cada capa de cada
	// fotograma, que iba a tirones)
	if (object_index == obj_ground)
	{
		if (!variable_instance_exists(id, "rel_vez") || rel_vez != global.rel_vez)
		{
			rel_vez = global.rel_vez
			relieve_3dw_borde(_xo, _yo, _w, _h)
		}
	}
	else if (!variable_instance_exists(id, "rel_borde"))
		relieve_3dw_borde(_xo, _yo, _w, _h)
	return rel_borde
}
// ¿La pieza tiene algún hueco arriba o a los lados? (si no, el relieve lo tapan sus vecinas)
// ¿Hay una pieza de suelo (obj_modelbgo) en ese punto? Las decoraciones encima no cuentan: si no,
// la pieza de debajo no se tomaba por borde y salía un agujero en el relieve
function relieve_3dw_tapa(_px, _py) {
	var _l = ds_list_create(), _n = instance_position_list(_px, _py, obj_modelbgo, _l, false), _r = false
	for (var i = 0; i < _n; i++)
		with (_l[| i]) if (relieve_3dw_es_suelo()) _r = true
	ds_list_destroy(_l)
	return _r
}
function relieve_3dw_borde(_xo, _yo, _w, _h) {
	{
		var _o1 = object_index
		rel_borde = false
		var _px = [_xo + _w / 2, _xo + _w + 2, _xo - 2, _xo + _w + 2, _xo - 2], _py = [_yo - 2, _yo + _h / 2, _yo + _h / 2, _yo - 2, _yo - 2]
		for (var i = 0; i < 5; i++)
			// (las rampas son obj_modelbgo_dec, igual que las decoraciones: ahí solo vale relieve_3dw_tapa,
			// que distingue el suelo; si no, una decoración encima cortaba el relieve)
			if ((_o1 == obj_modelbgo_dec || !position_meeting(_px[i], _py[i], _o1)) && !position_meeting(_px[i], _py[i], obj_modelsolid) && !relieve_3dw_tapa(_px[i], _py[i]) && !position_meeting(_px[i], _py[i], obj_ground) && !position_meeting(_px[i], _py[i], obj_ground2) && !position_meeting(_px[i], _py[i], obj_ground3))
				rel_borde = true
	}
}

// Relieve de un obj_ground2 (el suelo de la salida/meta): solo las piezas del borde
function relieve_3dw_suelo2(_x1, _x2, _t0) {
	if (x + size_x * 16 < _x1 || x > _x2 || !visible) exit
	if (global.rel_capa == 5 || !variable_instance_exists(id, "rel_pz")) rel_pz = suelo_piezas()   // (una vez por fotograma, no en cada capa)
	var _pz = rel_pz
	for (var v = 0; v < size_y; v++)
		for (var h = 0; h < size_x; h++)
		{
			if (v != 0 && h != 0 && h != size_x - 1) continue
			relieve_3dw_dibujar(sprite_index, _pz[v * size_x + h], x + (h * 16), y + (v * 16), 1, 1, 1, _t0, false)
		}
}

// Bloques con relieve. Los que se dibujan con draw_sprite_custom_origin llevan el frente adelantado
// como el suelo (rel_b, ver ese script); los que usan el dibujo normal no se mueven
function relieve_3dw_bloque_adelanta(_o) {
	return (_o == obj_block || _o == obj_block_gold || _o == obj_block_multicoin || _o == obj_flipblock || _o == obj_musicblock || _o == obj_noteblock || _o == obj_onoffblock)
}
function relieve_3dw_es_bloque(_o) {
	return relieve_3dw_bloque_adelanta(_o) || _o == obj_blockcoin || _o == obj_block_ice || _o == obj_block_rock || _o == obj_pblock || _o == obj_anti_pblock || _o == obj_block_coinchain
}
function relieve_3dw_bloque(_x1, _y1, _x2, _y2) {
	if (x < _x1 || x > _x2 || y < _y1 || y > _y2 || !visible || sprite_index < 0) exit
	var _ad = relieve_3dw_bloque_adelanta(object_index)
	rel_b = _ad
	// Los bloques se rompen y se mueven: el hueco se vuelve a mirar cada 20 pasos
	if (!variable_instance_exists(id, "rel_borde_t") || rel_borde_t != (current_time div 333))
	{
		rel_borde_t = current_time div 333
		var _w = sprite_get_width(sprite_index), _h = sprite_get_height(sprite_index)
		var _xo = x - sprite_get_xoffset(sprite_index), _yo = y - sprite_get_yoffset(sprite_index)
		rel_borde = false
		var _px = [_xo + _w / 2, _xo + _w + 2, _xo - 2, _xo + _w + 2, _xo - 2], _py = [_yo - 2, _yo + _h / 2, _yo + _h / 2, _yo - 2, _yo - 2]
		for (var i = 0; i < 5; i++)
			if (!position_meeting(_px[i], _py[i], obj_solid)) rel_borde = true
	}
	if (!rel_borde) exit
	relieve_3dw_dibujar(sprite_index, image_index, x, y, 1, 1, image_alpha, _ad ? -0.5 : 0, false)
}

// ── Árbol de 3D World ───────────────────────────────────────────────────────────────────────────
// En 3D World la enredadera puesta en el editor (obj_vine_res / obj_vine_green) es un árbol: tronco
// que se trepa como la enredadera y copa arriba (en SMM2 cada tema tiene la suya: ver arbol_tipo). Dentro de la copa Mario queda
// detrás y se ve gris con puntitos; al llegar arriba del todo se queda encima, se gira con los
// lados y al saltar sale disparado dando vueltas hacia donde mira
function arbol_3dw() {
	return global.apariencia == 3 && variable_global_exists("estilo_3dw") && global.estilo_3dw == 1
}
// Árbol de cada tema: 0 campana, 1 pino nevado, 2 palmera, 3 de hojas, 4 esponjoso
function arbol_tipo() {
	switch (global.bg_level)
	{
		case "snow": return 1
		case "desert": case "beach": return 2
		case "forest": return 3
		case "underwater": return 4
	}
	return 0
}
// Alto y medio ancho de la copa
function arbol_copa_alto() {
	var _h = [60, 82, 36, 56, 59]
	return _h[arbol_tipo()]
}
function arbol_copa_medio() {
	var _w = [32, 35, 38, 36, 27]
	return _w[arbol_tipo()]
}
// Lo mínimo que mide (en trozos) para que por debajo de la copa asome tronco
function arbol_min() { return ceil((arbol_copa_alto() + 10) / 16) }
// Lo que sube la copa cuando el tronco es más corto que eso (enredaderas de otros estilos): se ve como uno del mínimo
function arbol_alza(_n) { return max(0, arbol_min() - _n) * 16 }
// (en un obj_vine_res) deja en size_y / y lo que ya se ve, para que al estirarlo la copa no se mueva
function arbol_ajusta() {
	var _q = arbol_min() - size_y
	if (_q <= 0) exit
	size_y += _q
	y -= _q * 16
	y_draw = y
	image_yscale = size_y
	mask_index = spr_square
}
// Sombra: la copa y el tronco que asoma por debajo de ella (sin repetir donde se juntan), hasta el suelo
function arbol_sombra(_x, _y, _n) {
	var _a = 0.4 * image_alpha, _q = arbol_tipo(), _t = _q * 9, _c = [58, 69, 34, 51, 56]
	var _cy = _y - arbol_alza(_n), _y1 = _cy + _c[_q] + 3, _y2 = _y + _n * 16
	draw_sprite_ext(spr_3dw_arbol_copa, _q, _x + 11, _cy + 3, 1, 1, 0, c_black, _a)
	for (var v = 0; v < _n; v++)
	{
		var _f = v mod 6, _p = _y + v * 16 + 3
		if (v == _n - 1) _f = 7
		else if (v == _n - 2) _f = 6
		var _s = max(0, _y1 - _p), _b = min(16, _y2 - _p)
		if (_b > _s) draw_sprite_part_ext(spr_3dw_arbol_tronco, _t + _f, 0, _s, 28, _b - _s, _x - 3, _p + _s, 1, 1, c_black, _a)
	}
}
// Tronco (los dos últimos trozos son la base) y, si _copa, la copa encima
function arbol_dibujar(_x, _y, _n, _copa) {
	var _t = arbol_tipo() * 9, _e = arbol_alza(_n)
	for (var v = (_t == 18) ? 2 : 1; v < _n; v++)
	{
		var _f = v mod 6
		if (v == _n - 1) _f = 7
		else if (v == _n - 2) _f = 6
		draw_sprite(spr_3dw_arbol_tronco, _t + _f, _x, _y + v * 16)
	}
	if (_copa) draw_sprite(spr_3dw_arbol_copa, arbol_tipo(), _x + 8, _y - _e)
}
// (en un obj_vine_green, en Fin de dibujo) la copa por delante de Mario y los que están dentro de
// ella, en gris con puntitos
function arbol_copa_dibujar() {
	var _cx = x + 8, _w = arbol_copa_medio(), _cy = y - arbol_alza(size_y)
	draw_sprite(spr_3dw_arbol_copa, arbol_tipo(), _cx, _cy)
	var _x1 = _cx - _w, _y1 = _cy, _x2 = _cx + _w, _y2 = _cy + arbol_copa_alto()
	with (obj_marioU)
		if (visible && arbol_suelto() && arbol_toca(_x1, _y1 + 2, _x2, _y2)) arbol_silueta(_cx, _cy)
	with (obj_mario)
		if (visible && arbol_suelto() && arbol_toca(_x1, _y1 + 2, _x2, _y2)) arbol_silueta(_cx, _cy)
	// (la copa va en el Fin de dibujo, después del cursor: si el cursor pasa por encima, se vuelve a dibujar)
	with (obj_cursor)
		if (visible && mouse_x > _x1 - 16 && mouse_x < _x2 + 16 && mouse_y > _y1 - 16 && mouse_y < _y2 + 16)
			draw_sprite(cursor, i_index, (mouse_x - 1), (mouse_y - 1))
}
// ¿El dibujo (no la máscara, que en Mario va más abajo) toca el rectángulo?
function arbol_toca(_x1, _y1, _x2, _y2) {
	if (sprite_index < 0) return false
	var _t = y - sprite_get_yoffset(sprite_index) + sprite_get_bbox_top(sprite_index)
	var _b = y - sprite_get_yoffset(sprite_index) + sprite_get_bbox_bottom(sprite_index)
	return (x + 6 > _x1 && x - 6 < _x2 && _b > _y1 && _t < _y2)
}
function arbol_suelto() {
	return !variable_instance_exists(id, "arbol") || arbol == noone
}
// (en un Mario) se dibuja otra vez encima de la copa en gris, con un punto sí y otro no
function arbol_silueta(_copa_x, _copa_y) {
	if (!variable_global_exists("arbol_sup") || !surface_exists(global.arbol_sup)) global.arbol_sup = surface_create(96, 96)
	if (!variable_global_exists("arbol_puntos"))
	{
		var _p = surface_create(2, 2)
		surface_set_target(_p)
		draw_clear_alpha(c_black, 0)
		draw_set_color(c_white)
		draw_rectangle(0, 0, 0, 0, false)
		draw_rectangle(1, 1, 1, 1, false)
		surface_reset_target()
		global.arbol_puntos = sprite_create_from_surface(_p, 0, 0, 2, 2, false, false, 0, 0)
		surface_free(_p)
	}
	var _xs = variable_instance_exists(id, "direct") ? direct : image_xscale
	surface_set_target(global.arbol_sup)
	draw_clear_alpha(c_black, 0)
	shader_set(sha_blendreplace)   // todo del mismo gris (como el parpadeo de la estrella)
	draw_sprite_ext(sprite_index, image_index, 48, 64, _xs, 1, 0, make_color_rgb(175, 175, 175), 1)
	shader_reset()
	// Deja solo los píxeles que caen en los puntos y dentro de la copa (multiplica por la
	// transparencia del damero y de la copa)
	gpu_set_blendmode_ext(bm_zero, bm_src_alpha)
	draw_sprite_tiled(global.arbol_puntos, 0, (round(x) + round(y)) mod 2, 0)
	draw_sprite(spr_3dw_arbol_copa, arbol_tipo(), _copa_x - round(x) + 48, _copa_y - round(y) - 1 + 64)
	// y lo que queda fuera de la caja de la copa se borra (multiplicar por transparencia 0)
	var _l = _copa_x - 40 - round(x) + 48, _t = _copa_y - round(y) - 1 + 64
	draw_set_alpha(0)
	draw_rectangle(-1, -1, 97, _t - 1, false)
	draw_rectangle(-1, _t + 84, 97, 97, false)
	draw_rectangle(-1, -1, _l - 1, 97, false)
	draw_rectangle(_l + 80, -1, 97, 97, false)
	draw_set_alpha(1)
	gpu_set_blendmode(bm_normal)
	surface_reset_target()
	draw_surface(global.arbol_sup, round(x) - 48, round(y) + 1 - 64)
}
// (en un obj_vine_green, en su Step) quien llega trepando a lo alto del árbol se queda encima
function arbol_step() {
	var _a = id
	with (obj_marioU)
		if (state == 3 && arbol_suelto() && place_meeting(x, y, _a) && bbox_top <= _a.y + 2 && mj_k(global.arriba))
			arbol_subir(_a)
}
function arbol_ini() {
	if (!variable_instance_exists(id, "arbol"))
	{
		arbol = noone; arbol_ang = 0; arbol_giro = 0; arbol_vuelta = 0; arbol_dir = 1; arbol_t = 0; arbol_mov = ""
	}
}
function arbol_subir(_a) {
	arbol_ini()
	arbol = _a
	arbol_t = 0
	arbol_mov = "pino0"   // hace el pino, como en SMM2 (TreeHandStand)
	state = 0; jumpnow = 0; vspeed = 0; hspeed = 0; gravity = 0
	if (snd3dw_playing(snd_NSMBU_vine_up)) snd3dw_stop(snd_NSMBU_vine_up)
}
// Sprite con el que se dibuja Mario: el del gato si hace algo suyo; al salir disparado del árbol, el
// del salto girando (va cambiando de dibujo, sin girar la imagen) hasta que toca el suelo
function mario_spr() {
	var _g = gato_spr()
	if (_g >= 0) return _g
	_g = martillo_spr()
	if (_g >= 0) return _g
	if (variable_instance_exists(id, "arbol_giro") && arbol_giro > 0) return scr_NSMBU_spinjump()
	return sprite_index
}
function mario_img() {
	if (gato_spr() >= 0) return gato_img()
	if (martillo_spr() >= 0) return martillo_img()
	if (variable_instance_exists(id, "arbol_giro") && arbol_giro > 0) return arbol_giro div 2
	return image_index
}
// (al empezar el Step de obj_marioU) true = está encima de un árbol y el resto del Step no toca
function arbol_paso() {
	arbol_ini()
	// Salió disparado: un poco hacia donde mira, girando (ver mario_spr) hasta que toca el suelo
	if (arbol_giro > 0)
	{
		arbol_giro++
		if (arbol_giro < 18) hspeed = 2.6 * arbol_dir
		// (en el suelo para: state < 2, o pisando algo aunque aún no haya cambiado state)
		var _suelo = vspeed >= 0 && (place_meeting(x, y + 1, obj_solid) || collision_rectangle(bbox_left, bbox_bottom + 1, bbox_right, bbox_bottom + 1, obj_solidtop, false, true))
		if ((arbol_giro > 6 && (state < 2 || _suelo)) || state == 3 || arbol_giro > 300) { arbol_giro = 0; arbol_mov = "" }
	}
	if (arbol == noone) return false
	if (!instance_exists(arbol)) { arbol = noone; arbol_mov = ""; return false }
	hspeed = 0; vspeed = 0; gravity = 0; state = 0
	arbol_t++
	// Arriba del todo, haciendo el pino (a3_dibuja, con arbol_mov); el sprite de siempre es solo por si aún no ha llegado
	sprite_index = scr_NSMBU_crouch_idle()
	image_speed = 0
	image_index = 0
	x = arbol.x + 8
	y += (arbol.y + 1 - arbol_alza(arbol.size_y)) - bbox_bottom
	// A los lados: solo mira hacia ese lado
	var _lado = mj_kp(global.izquierda) ? -1 : (mj_kp(global.derecha) ? 1 : 0)
	if (_lado != 0 && _lado != direct)
	{
		direct = _lado
		if (arbol_t > 33) { arbol_mov = (arbol_mov == "pinogira") ? "pinogira2" : "pinogira"; arbol_t = 34 }
	}
	// Saltar: sale disparado girando hacia donde mira
	if (mj_kp(global.saltar) || mj_kp(global.saltar_spin))
	{
		arbol = noone
		arbol_mov = "pinosalta"
		state = 2
		jumpnow = 1
		vspeed = -4.5
		arbol_dir = direct
		hspeed = 2.6 * direct
		arbol_giro = 1
		y -= 2
		snd3dw_play(scr_jump(), 0, false)
	}
	return true
}

// (en obj_lava_water) la superficie de la lava o el agua hacia el fondo: se repite su borde de
// arriba (con su animación, sin oscurecer) hasta medio relieve por detrás. Lo dibuja obj_relieve_3dw
// antes que el relieve del suelo, así solo se ve donde no hay suelo ni bloques
function relieve_3dw_lava(_x1, _x2) {
	if (instance_exists(obj_water_move) || !visible || sprite_index < 0) exit
	if (global.apariencia == 3 && global.bg_level == "forest" && global.modo_noche == 1) exit
	var _rd = relieve_3dw_dy(y)
	var _n = min(10, ceil(abs(_rd)))
	if (_n < 1) exit
	var _w = num_tile_ancho
	var _i1 = max(0, floor(_x1 / _w)), _i2 = ceil(_x2 / _w)
	for (var k = _n; k >= 1; k--)
		for (var i = _i1; i < _i2; i++)
			draw_sprite_ext(sprite_index, image_index, i * _w, round(y - 12 + _rd * (k / _n - 0.5)), 1, 1, 0, c_white, image_alpha)
}

// Sprites de Mario NSMBU que cambian en 3D World (del pack 3DW[WE] (1).zip; lo que no trae, sacado
// de lo más parecido del pack, y el de fuego recoloreado: tools/importar_3dw.py)
function estilo_3dw_mario_lista() {
	return [
		"spr_NSMBU_mario_big_acrouch", "spr_NSMBU_mario_big_airspin1", "spr_NSMBU_mario_big_climb",
		"spr_NSMBU_mario_big_climb_pole", "spr_NSMBU_mario_big_climb_start", "spr_NSMBU_mario_big_crouch",
		"spr_NSMBU_mario_big_crouch_fall", "spr_NSMBU_mario_big_crouch_idle", "spr_NSMBU_mario_big_crouch_jump",
		"spr_NSMBU_mario_big_dead1", "spr_NSMBU_mario_big_dead2", "spr_NSMBU_mario_big_drill_spin",
		"spr_NSMBU_mario_big_drybones", "spr_NSMBU_mario_big_flip", "spr_NSMBU_mario_big_flip_start",
		"spr_NSMBU_mario_big_goalpole", "spr_NSMBU_mario_big_ground_idle", "spr_NSMBU_mario_big_groundpound",
		"spr_NSMBU_mario_big_groundpound_canceled", "spr_NSMBU_mario_big_hold", "spr_NSMBU_mario_big_hold_airspin",
		"spr_NSMBU_mario_big_hold_ground", "spr_NSMBU_mario_big_hold_jump", "spr_NSMBU_mario_big_hold_spinjump",
		"spr_NSMBU_mario_big_idle", "spr_NSMBU_mario_big_jump1", "spr_NSMBU_mario_big_jump2",
		"spr_NSMBU_mario_big_jump3", "spr_NSMBU_mario_big_jump_star", "spr_NSMBU_mario_big_kick",
		"spr_NSMBU_mario_big_run", "spr_NSMBU_mario_big_runmax", "spr_NSMBU_mario_big_skid",
		"spr_NSMBU_mario_big_skid_left", "spr_NSMBU_mario_big_skid_right", "spr_NSMBU_mario_big_spincrouch",
		"spr_NSMBU_mario_big_spinjump", "spr_NSMBU_mario_big_standup", "spr_NSMBU_mario_big_standup_pole",
		"spr_NSMBU_mario_big_stun", "spr_NSMBU_mario_big_swim", "spr_NSMBU_mario_big_swim_fall",
		"spr_NSMBU_mario_big_swim_float", "spr_NSMBU_mario_big_swim_ground", "spr_NSMBU_mario_big_swim_hold",
		"spr_NSMBU_mario_big_swim_idle", "spr_NSMBU_mario_big_swim_kick", "spr_NSMBU_mario_big_swim_walk",
		"spr_NSMBU_mario_big_triple_jump0", "spr_NSMBU_mario_big_triple_jump1", "spr_NSMBU_mario_big_triple_jump2",
		"spr_NSMBU_mario_big_triple_jump3", "spr_NSMBU_mario_big_walk", "spr_NSMBU_mario_big_walkhold",
		"spr_NSMBU_mario_big_walkhome", "spr_NSMBU_mario_big_walkpipes", "spr_NSMBU_mario_big_wall_slide",
		"spr_NSMBU_mario_arcon_acrouch", "spr_NSMBU_mario_arcon_airspin", "spr_NSMBU_mario_arcon_climb",
		"spr_NSMBU_mario_arcon_climb_pole", "spr_NSMBU_mario_arcon_crouch", "spr_NSMBU_mario_arcon_crouch_fall",
		"spr_NSMBU_mario_arcon_crouch_idle", "spr_NSMBU_mario_arcon_crouch_jump", "spr_NSMBU_mario_arcon_dead1",
		"spr_NSMBU_mario_arcon_dead2", "spr_NSMBU_mario_arcon_doblejump", "spr_NSMBU_mario_arcon_drybones",
		"spr_NSMBU_mario_arcon_flip", "spr_NSMBU_mario_arcon_flip_start", "spr_NSMBU_mario_arcon_fly",
		"spr_NSMBU_mario_arcon_fly_d", "spr_NSMBU_mario_arcon_fly_fall", "spr_NSMBU_mario_arcon_fly_start",
		"spr_NSMBU_mario_arcon_fly_turn", "spr_NSMBU_mario_arcon_flyhold", "spr_NSMBU_mario_arcon_flyhold_start",
		"spr_NSMBU_mario_arcon_goalpole", "spr_NSMBU_mario_arcon_ground_idle", "spr_NSMBU_mario_arcon_groundpound_canceled",
		"spr_NSMBU_mario_arcon_groundpount", "spr_NSMBU_mario_arcon_hold", "spr_NSMBU_mario_arcon_hold_airspin",
		"spr_NSMBU_mario_arcon_hold_ground", "spr_NSMBU_mario_arcon_hold_jump", "spr_NSMBU_mario_arcon_hold_spinjump",
		"spr_NSMBU_mario_arcon_idle", "spr_NSMBU_mario_arcon_jump1", "spr_NSMBU_mario_arcon_jump2",
		"spr_NSMBU_mario_arcon_jump3", "spr_NSMBU_mario_arcon_jump_star", "spr_NSMBU_mario_arcon_kick",
		"spr_NSMBU_mario_arcon_run", "spr_NSMBU_mario_arcon_runmax", "spr_NSMBU_mario_arcon_skid",
		"spr_NSMBU_mario_arcon_skid_left", "spr_NSMBU_mario_arcon_skid_right", "spr_NSMBU_mario_arcon_spinjump",
		"spr_NSMBU_mario_arcon_standup", "spr_NSMBU_mario_arcon_standup_pole", "spr_NSMBU_mario_arcon_stun",
		"spr_NSMBU_mario_arcon_swim", "spr_NSMBU_mario_arcon_swim_fall", "spr_NSMBU_mario_arcon_swim_float",
		"spr_NSMBU_mario_arcon_swim_ground", "spr_NSMBU_mario_arcon_swim_hold", "spr_NSMBU_mario_arcon_swim_idle",
		"spr_NSMBU_mario_arcon_swim_walk", "spr_NSMBU_mario_arcon_triple_jump0", "spr_NSMBU_mario_arcon_triple_jump1",
		"spr_NSMBU_mario_arcon_triple_jump2", "spr_NSMBU_mario_arcon_triple_jump3", "spr_NSMBU_mario_arcon_walk",
		"spr_NSMBU_mario_arcon_walkhold", "spr_NSMBU_mario_arcon_walkhome", "spr_NSMBU_mario_arcon_walkpipes",
		"spr_NSMBU_mario_arcon_wallslide_l", "spr_NSMBU_mario_arcon_wallslide_r",
		"spr_NSMBU_mario_editor", "spr_NSMBU_mario_fire_acrouch", "spr_NSMBU_mario_fire_airspin1",
		"spr_NSMBU_mario_fire_climb", "spr_NSMBU_mario_fire_climb_pole", "spr_NSMBU_mario_fire_climb_start",
		"spr_NSMBU_mario_fire_crouch", "spr_NSMBU_mario_fire_crouch_fall", "spr_NSMBU_mario_fire_crouch_idle",
		"spr_NSMBU_mario_fire_crouch_jump", "spr_NSMBU_mario_fire_dead1", "spr_NSMBU_mario_fire_dead2",
		"spr_NSMBU_mario_fire_drybones", "spr_NSMBU_mario_fire_flip", "spr_NSMBU_mario_fire_flip_start",
		"spr_NSMBU_mario_fire_goalpole", "spr_NSMBU_mario_fire_ground_idle", "spr_NSMBU_mario_fire_groundpound",
		"spr_NSMBU_mario_fire_groundpound_canceled", "spr_NSMBU_mario_fire_hold", "spr_NSMBU_mario_fire_hold_airspin",
		"spr_NSMBU_mario_fire_hold_ground", "spr_NSMBU_mario_fire_hold_jump", "spr_NSMBU_mario_fire_hold_spinjump",
		"spr_NSMBU_mario_fire_idle", "spr_NSMBU_mario_fire_jump1", "spr_NSMBU_mario_fire_jump2",
		"spr_NSMBU_mario_fire_jump3", "spr_NSMBU_mario_fire_jump_star", "spr_NSMBU_mario_fire_kick",
		"spr_NSMBU_mario_fire_run", "spr_NSMBU_mario_fire_runmax", "spr_NSMBU_mario_fire_shoot",
		"spr_NSMBU_mario_fire_skid", "spr_NSMBU_mario_fire_skid_left", "spr_NSMBU_mario_fire_skid_right",
		"spr_NSMBU_mario_fire_spincrouch", "spr_NSMBU_mario_fire_spinjump", "spr_NSMBU_mario_fire_standup",
		"spr_NSMBU_mario_fire_standup_pole", "spr_NSMBU_mario_fire_stun", "spr_NSMBU_mario_fire_swim",
		"spr_NSMBU_mario_fire_swim_fall", "spr_NSMBU_mario_fire_swim_float", "spr_NSMBU_mario_fire_swim_ground",
		"spr_NSMBU_mario_fire_swim_hold", "spr_NSMBU_mario_fire_swim_idle", "spr_NSMBU_mario_fire_swim_kick",
		"spr_NSMBU_mario_fire_swim_shoot", "spr_NSMBU_mario_fire_swim_walk", "spr_NSMBU_mario_fire_triple_jump0",
		"spr_NSMBU_mario_fire_triple_jump1", "spr_NSMBU_mario_fire_triple_jump2", "spr_NSMBU_mario_fire_triple_jump3",
		"spr_NSMBU_mario_fire_walk", "spr_NSMBU_mario_fire_walkhold", "spr_NSMBU_mario_fire_walkhome",
		"spr_NSMBU_mario_fire_walkpipes", "spr_NSMBU_mario_fire_wall_slide", "spr_NSMBU_mario_helice_acrouch",
		"spr_NSMBU_mario_helice_airspin1", "spr_NSMBU_mario_helice_climb", "spr_NSMBU_mario_helice_climb_idle",
		"spr_NSMBU_mario_helice_climb_pole", "spr_NSMBU_mario_helice_climb_start", "spr_NSMBU_mario_helice_crouch",
		"spr_NSMBU_mario_helice_crouch_fall", "spr_NSMBU_mario_helice_crouch_idle", "spr_NSMBU_mario_helice_crouch_jump",
		"spr_NSMBU_mario_helice_dead1", "spr_NSMBU_mario_helice_dead2", "spr_NSMBU_mario_helice_down_spin",
		"spr_NSMBU_mario_helice_down_spin_hold", "spr_NSMBU_mario_helice_drill_spin", "spr_NSMBU_mario_helice_drill_spin_end",
		"spr_NSMBU_mario_helice_drybones", "spr_NSMBU_mario_helice_fall", "spr_NSMBU_mario_helice_fall_hold",
		"spr_NSMBU_mario_helice_flip", "spr_NSMBU_mario_helice_flip_start", "spr_NSMBU_mario_helice_fly",
		"spr_NSMBU_mario_helice_goalpole", "spr_NSMBU_mario_helice_ground_idle", "spr_NSMBU_mario_helice_groundpound",
		"spr_NSMBU_mario_helice_groundpound_canceled", "spr_NSMBU_mario_helice_hold", "spr_NSMBU_mario_helice_hold_airspin",
		"spr_NSMBU_mario_helice_hold_fly", "spr_NSMBU_mario_helice_hold_ground", "spr_NSMBU_mario_helice_hold_jump",
		"spr_NSMBU_mario_helice_hold_spinjump", "spr_NSMBU_mario_helice_idle", "spr_NSMBU_mario_helice_jump1",
		"spr_NSMBU_mario_helice_jump2", "spr_NSMBU_mario_helice_jump3", "spr_NSMBU_mario_helice_jump_star",
		"spr_NSMBU_mario_helice_kick", "spr_NSMBU_mario_helice_remolino", "spr_NSMBU_mario_helice_run",
		"spr_NSMBU_mario_helice_runmax", "spr_NSMBU_mario_helice_skid", "spr_NSMBU_mario_helice_skid_left",
		"spr_NSMBU_mario_helice_skid_right", "spr_NSMBU_mario_helice_spinjump", "spr_NSMBU_mario_helice_standup",
		"spr_NSMBU_mario_helice_standup_pole", "spr_NSMBU_mario_helice_stun", "spr_NSMBU_mario_helice_swim",
		"spr_NSMBU_mario_helice_swim_fall", "spr_NSMBU_mario_helice_swim_float", "spr_NSMBU_mario_helice_swim_ground",
		"spr_NSMBU_mario_helice_swim_hold", "spr_NSMBU_mario_helice_swim_idle", "spr_NSMBU_mario_helice_swim_kick",
		"spr_NSMBU_mario_helice_swim_walk", "spr_NSMBU_mario_helice_transform", "spr_NSMBU_mario_helice_triple_jump0",
		"spr_NSMBU_mario_helice_triple_jump1", "spr_NSMBU_mario_helice_triple_jump2", "spr_NSMBU_mario_helice_triple_jump3",
		"spr_NSMBU_mario_helice_walk", "spr_NSMBU_mario_helice_walkhold", "spr_NSMBU_mario_helice_walkhome",
		"spr_NSMBU_mario_helice_walkpipes", "spr_NSMBU_mario_helice_wall_slide", "spr_NSMBU_mario_small_acrouch",
		"spr_NSMBU_mario_small_airspin1", "spr_NSMBU_mario_small_caught", "spr_NSMBU_mario_small_climb",
		"spr_NSMBU_mario_small_climb_pole", "spr_NSMBU_mario_small_climb_start", "spr_NSMBU_mario_small_crouch",
		"spr_NSMBU_mario_small_crouch_fall", "spr_NSMBU_mario_small_crouch_idle", "spr_NSMBU_mario_small_crouch_jump",
		"spr_NSMBU_mario_small_dead1", "spr_NSMBU_mario_small_dead2", "spr_NSMBU_mario_small_drybones",
		"spr_NSMBU_mario_small_flip", "spr_NSMBU_mario_small_flip_start", "spr_NSMBU_mario_small_goalpole",
		"spr_NSMBU_mario_small_ground_idle", "spr_NSMBU_mario_small_groundpound", "spr_NSMBU_mario_small_groundpound_canceled",
		"spr_NSMBU_mario_small_groundpound_stop", "spr_NSMBU_mario_small_hold", "spr_NSMBU_mario_small_hold_airspin",
		"spr_NSMBU_mario_small_hold_ground", "spr_NSMBU_mario_small_hold_jump_right", "spr_NSMBU_mario_small_hold_spinjump",
		"spr_NSMBU_mario_small_idle", "spr_NSMBU_mario_small_jump1", "spr_NSMBU_mario_small_jump2",
		"spr_NSMBU_mario_small_jump3", "spr_NSMBU_mario_small_jump_star", "spr_NSMBU_mario_small_kick",
		"spr_NSMBU_mario_small_ride", "spr_NSMBU_mario_small_ride_run", "spr_NSMBU_mario_small_run",
		"spr_NSMBU_mario_small_runmax", "spr_NSMBU_mario_small_skid", "spr_NSMBU_mario_small_skid_left",
		"spr_NSMBU_mario_small_skid_right", "spr_NSMBU_mario_small_slide", "spr_NSMBU_mario_small_spincrouch",
		"spr_NSMBU_mario_small_spinjump", "spr_NSMBU_mario_small_standup", "spr_NSMBU_mario_small_standup_pole",
		"spr_NSMBU_mario_small_stun", "spr_NSMBU_mario_small_swim", "spr_NSMBU_mario_small_swim_fall",
		"spr_NSMBU_mario_small_swim_float", "spr_NSMBU_mario_small_swim_ground", "spr_NSMBU_mario_small_swim_hold",
		"spr_NSMBU_mario_small_swim_idle", "spr_NSMBU_mario_small_swim_kick", "spr_NSMBU_mario_small_swim_walk",
		"spr_NSMBU_mario_small_triple_jump0", "spr_NSMBU_mario_small_triple_jump1", "spr_NSMBU_mario_small_triple_jump2",
		"spr_NSMBU_mario_small_triple_jump3", "spr_NSMBU_mario_small_walk", "spr_NSMBU_mario_small_walkhold",
		"spr_NSMBU_mario_small_walkhome", "spr_NSMBU_mario_small_walkpipes", "spr_NSMBU_mario_small_wall_slide",
		"spr_NSMBU_mario_turn",
		// Mario obrero (Súper Martillo, en el hueco del pingüino: tools/crear_martillo.py)
		"spr_NSMBU_mario_penguin_acrouch", "spr_NSMBU_mario_penguin_airspin", "spr_NSMBU_mario_penguin_climb",
		"spr_NSMBU_mario_penguin_climb_pole", "spr_NSMBU_mario_penguin_climb_start",
		"spr_NSMBU_mario_penguin_crouch", "spr_NSMBU_mario_penguin_crouch_fall",
		"spr_NSMBU_mario_penguin_crouch_idle", "spr_NSMBU_mario_penguin_crouch_jump",
		"spr_NSMBU_mario_penguin_dead1", "spr_NSMBU_mario_penguin_dead2", "spr_NSMBU_mario_penguin_drybones",
		"spr_NSMBU_mario_penguin_goalpole", "spr_NSMBU_mario_penguin_ground_idle",
		"spr_NSMBU_mario_penguin_groundpound_canceled", "spr_NSMBU_mario_penguin_groundpount",
		"spr_NSMBU_mario_penguin_hold", "spr_NSMBU_mario_penguin_hold_airspin",
		"spr_NSMBU_mario_penguin_hold_ground", "spr_NSMBU_mario_penguin_hold_jump",
		"spr_NSMBU_mario_penguin_hold_spinjump", "spr_NSMBU_mario_penguin_hurt", "spr_NSMBU_mario_penguin_idle",
		"spr_NSMBU_mario_penguin_jump1", "spr_NSMBU_mario_penguin_jump2", "spr_NSMBU_mario_penguin_jump3",
		"spr_NSMBU_mario_penguin_jump_star", "spr_NSMBU_mario_penguin_kick", "spr_NSMBU_mario_penguin_run",
		"spr_NSMBU_mario_penguin_runmax", "spr_NSMBU_mario_penguin_shoot", "spr_NSMBU_mario_penguin_skid",
		"spr_NSMBU_mario_penguin_skid_left", "spr_NSMBU_mario_penguin_skid_right", "spr_NSMBU_mario_penguin_slide",
		"spr_NSMBU_mario_penguin_slide_airspin", "spr_NSMBU_mario_penguin_slide_jump",
		"spr_NSMBU_mario_penguin_slide_start", "spr_NSMBU_mario_penguin_spincrouch",
		"spr_NSMBU_mario_penguin_spinjump", "spr_NSMBU_mario_penguin_standup",
		"spr_NSMBU_mario_penguin_standup_pole", "spr_NSMBU_mario_penguin_stun", "spr_NSMBU_mario_penguin_swim",
		"spr_NSMBU_mario_penguin_swim_hold", "spr_NSMBU_mario_penguin_swim_idle",
		"spr_NSMBU_mario_penguin_swim_kick", "spr_NSMBU_mario_penguin_swim_shoot",
		"spr_NSMBU_mario_penguin_triple_jump0", "spr_NSMBU_mario_penguin_triple_jump1",
		"spr_NSMBU_mario_penguin_triple_jump2", "spr_NSMBU_mario_penguin_triple_jump3",
		"spr_NSMBU_mario_penguin_walk", "spr_NSMBU_mario_penguin_walkhold", "spr_NSMBU_mario_penguin_walkhome",
		"spr_NSMBU_mario_penguin_walkpipes", "spr_NSMBU_mario_penguin_wall_slide"
	]
}

// ── Mario gato (3D World) ───────────────────────────────────────────────────────────────────────
// La Súper Campana ocupa el hueco del traje de arcón (global.powerup == -43). Tiempos, velocidades, cajas de golpe y
// sonidos sacados del código y los datos de Super Mario Maker 2 (gam/datos.md):
//   gato_modo: 1 arañazo en el suelo · 8 el mismo, si se acaba el suelo · 2 arañazo saltando · 3 y al caer · 4 deslizante
//              (agachado) · 5 picado · 6 caída del picado · 7 arañazo en el agua
//   gato_pared: 1 trepa o está quieto · 2 empieza a resbalar · 3 cae
function gato_3dw() {
	return global.powerup == -43 && variable_global_exists("e3dw_activo") && global.e3dw_activo
}
function gato_ini() {
	if (!variable_instance_exists(id, "gato_modo"))
	{
		gato_modo = 0; gato_t = 0; gato_cd = 0; gato_v = 0; gato_dir = 1; gato_dados = []; gato_bloque = false
		gato_pared = 0; gato_veces = 0; gato_rec = 0; gato_quieto = 0; gato_suelta = 0; gato_arana = 0; gato_picado = 0
		a3_orden = ""; a3_fijo = -1
	}
}
function gato_muro(_d) {
	if (_d > 0)
		return collision_line(bbox_right, bbox_top + 4, bbox_right + 2, bbox_bottom - 4, obj_solid, false, true)
	return collision_line(bbox_left - 2, bbox_top + 4, bbox_left, bbox_bottom - 4, obj_solid, false, true)
}
function gato_ocupado() {
	return variable_instance_exists(id, "gato_pared") && (gato_pared > 0)
}
function gato_voz(_n, _k) {
	var _s = asset_get_index("snd_g3v_" + _n + string(1 + irandom(_k - 1)))
	if (_s != -1) snd3dw_play(_s, 0, false)
}
function gato_empieza(_modo) {
	gato_modo = _modo; gato_t = 0; gato_dados = []; gato_bloque = false; gato_dir = direct
}
function gato_acaba(_cd) {
	gato_modo = 0; gato_cd = _cd
}
// (al empezar el Step de obj_marioU) true = está en una pared y el resto del Step no toca
function gato_paso() {
	gato_ini()
	if (!martillo_3dw()) { a3_orden = ""; a3_fijo = -1 }
	if (!gato_3dw() || global.yoshi != 0 || inclown != 0 || disablecontrols != 0 || state >= 3)
	{
		if (gato_pared > 0) snd3dw_stop(snd_g3_cae)
		gato_modo = 0; gato_pared = 0
		return false
	}
	var _suelo = (state < 2), _agua = (isswim == 1), _pie = bbox_bottom + 1
	if (gato_cd > 0) gato_cd--
	if (gato_suelta > 0) gato_suelta--
	if (_suelo) { gato_veces = 0; gato_rec = 0 }
	// Empezar un ataque
	if (gato_modo == 0 && gato_pared == 0 && gato_cd == 0 && holding == 0 && groundpount == 0 && walljump == 0 && mj_kp(global.lanzar_agarrar))
	{
		if (_agua) { gato_empieza(7); snd3dw_play(snd_g3_agua, 0, false, 1, 0, 0.95); gato_voz("arana", 5) }
		else if (_suelo && isduck == 1) { gato_empieza(4); gato_v = 2.5 * direct; snd3dw_play(snd_g3_desliza, 0, false); gato_voz("desli", 3) }
		else if (_suelo) { gato_empieza(1); snd3dw_play(snd_g3_arana, 0, false); gato_voz("arana", 5) }
		else { gato_empieza(2); snd3dw_play(snd_g3_arana, 0, false); gato_voz("aire", 5) }
	}
	// Picado: abajo en el aire
	if ((gato_modo == 0 || gato_modo == 2) && !_agua && !_suelo && gato_pared == 0 && mj_kp(global.abajo) && holding == 0 && groundpount == 0 && walljump == 0)
	{
		gato_empieza(5)
		snd3dw_play(snd_g3_picado, 0, false)
		gato_voz("pica", 3)
	}
	if (gato_modo > 0)
	{
		gato_t++
		switch (gato_modo)
		{
			case 1: case 8:
				if (gato_modo == 1 && !_suelo) gato_modo = 8
				a3_orden = (gato_modo == 1) ? "g_arana" : "g_aire"
				if (gato_t < 11) gato_golpe(10, 16, 12, 16)
				if (gato_t >= 17) gato_acaba(5)
				break
			case 2: case 3:
				if (gato_modo == 2 && _suelo) gato_modo = 3
				a3_orden = (gato_modo == 2) ? "g_salto" : "g_salto2"
				if (gato_t < 11) gato_golpe(10, 16, 12, 16)
				if (gato_t >= ((gato_modo == 2) ? 14 : 17)) gato_acaba(20)
				break
			case 4:
				a3_orden = "g_desliza"
				if (gato_t > 12) gato_v = sign(gato_v) * max(0, abs(gato_v) - ((snow == 1) ? 0.0375 : 0.075))
				gato_golpe(10, 8, 12, 8)
				if (gato_muro(gato_dir)) { hspeed = gato_v * 0.5; gato_acaba(10) }
				else if (gato_t >= 44 || !_suelo)
				{
					if (_suelo && !mj_k(global.izquierda) && !mj_k(global.derecha)) hspeed = 0
					gato_acaba(10)
				}
				break
			case 5:
				a3_orden = "cat_picado"
				gato_golpe(0, 14, 9, 15)
				if (_suelo)
				{
					// Lo que tenga debajo
					gato_bloque = false
					golpe_bloque_3dw(x, _pie + 4, false)
					gato_empieza(6)
				}
				else if (_agua) gato_acaba(0)
				else if (gato_muro(gato_dir))
				{
					var _o = golpe_bloque_3dw((gato_dir > 0) ? bbox_right + 3 : bbox_left - 3, _pie - 12, false)
					gato_acaba(0)
					if (!_o) gato_agarra()
				}
				break
			case 6:
				a3_orden = "cat_tumbado"
				if (gato_t >= 16 || !_suelo) gato_acaba(0)
				break
			case 7:
				a3_orden = "g_agua"
				if (gato_t < 11) gato_golpe(10, 16, 12, 16)
				if (gato_t >= 17 || !_agua) gato_acaba(5)
		}
		if (gato_modo == 5) a3_fijo = -1
		else a3_fijo = gato_t
		if (gato_modo == 0) { a3_orden = ""; a3_fijo = -1 }
	}
	// Agarrarse a una pared: en el aire, cayendo y empujando hacia ella
	if (gato_pared == 0 && gato_modo == 0 && state == 2 && !_agua && vspeed > 0 && gato_suelta == 0 && holding == 0 && groundpount == 0
		&& ((direct == 1 && mj_k(global.derecha)) || (direct == -1 && mj_k(global.izquierda))) && gato_muro(direct))
		gato_agarra()
	if (gato_pared > 0) return gato_trepa()
	return false
}
function gato_agarra() {
	gato_veces++
	gato_pared = (gato_veces >= 3) ? 3 : 1   // a la tercera ya no se sujeta
	gato_rec = 0; gato_quieto = 0; gato_t = 0; gato_v = 0; walljump = 0
	snd3dw_stop(snd_NSMBU_desllizarse_walljump)
	snd3dw_play((gato_pared == 3) ? snd_g3_cae : snd_g3_pared, 0, gato_pared == 3)
}
function gato_trepa() {
	var _hacia = (direct == 1) ? mj_k(global.derecha) : mj_k(global.izquierda)
	var _fuera = (direct == 1) ? mj_k(global.izquierda) : mj_k(global.derecha)
	if (mj_kp(global.saltar))
	{
		// salta hacia el otro lado
		gato_deja()
		direct = -direct; hspeed = 2.4 * direct; vspeed = -4.3; jumpnow = 1
		snd3dw_play(scr_jump(), 0, false)
		return false
	}
	if (_fuera) { gato_deja(); return false }
	if (!gato_muro(direct))
	{
		// Arriba del todo: un salto normal hacia la pared
		var _sube = (gato_v < 0)
		gato_deja()
		if (_sube)
		{
			vspeed = -3.95; hspeed = 1.2 * direct; jumpnow = 1
			snd3dw_play(scr_jump(), 0, false)
		}
		return false
	}
	gravity = 0; hspeed = 0; vspeed = 0; state = 2; walljump = 0
	a3_fijo = -1
	if (gato_pared == 1)
	{
		var _vel = mj_k(global.lanzar_agarrar) ? 1.5 : 1, _v = 0
		if (_hacia || mj_k(global.arriba)) _v = -_vel
		if (mj_k(global.abajo)) _v = _vel
		if (_v < 0 && collision_line(bbox_left + 1, bbox_top - 2, bbox_right - 1, bbox_top - 2, obj_solid, false, true)) _v = 0
		gato_v = _v
		if (_v == 0)
		{
			gato_quieto++
			a3_orden = "g_quieto"
			if (gato_quieto > 119) { gato_pared = 2; gato_t = 0 }
		}
		else
		{
			gato_quieto = 0
			gato_t++
			a3_orden = "cat_pared"
			if ((gato_t mod 8) == 1) snd3dw_play(((gato_t div 8) mod 2) ? snd_g3_paso2 : snd_g3_paso1, 0, false)
			gato_rec += abs(_v)
			if (gato_rec > ((gato_veces == 1) ? 120 : 60)) { gato_pared = 2; gato_t = 0 }
		}
		if (gato_pared == 2) snd3dw_play(snd_g3_cae0, 0, false)
	}
	else if (gato_pared == 2)
	{
		gato_v = 0
		gato_t++
		a3_orden = "g_cae0"
		if (gato_t >= 58) { gato_pared = 3; snd3dw_play(snd_g3_cae, 0, true) }
	}
	else
	{
		gato_v = min(2, gato_v + 0.085)
		a3_orden = "g_cae"
	}
	if (gato_v > 0 && collision_line(bbox_left + 1, bbox_bottom + 1, bbox_right - 1, bbox_bottom + 1 + ceil(gato_v), obj_solid, false, true))
	{
		gato_deja()
		return false
	}
	y += gato_v   // (Mario se mueve con su propio código en el Fin de paso, que aquí no se hace)
	return true
}
// (trepando por un árbol) velocidades de SMM2: el gato sube a 1,875 y baja a 2,4375; los demás a 1 y 1,5 (corriendo, 1,25 y 1,875)
function trepa_3dw() {
	if (!arbol_3dw() || vspeed == 0) exit
	var _r = mj_k(global.lanzar_agarrar), _v
	if (gato_3dw()) _v = (vspeed < 0) ? -1.875 : 2.4375
	else _v = (vspeed < 0) ? (_r ? -1.25 : -1) : (_r ? 1.875 : 1.5)
	if (isswim == 1) _v *= 0.5
	vspeed = _v
}
function gato_deja() {
	snd3dw_stop(snd_g3_cae)
	gato_pared = 0; gato_suelta = 16; state = 2; a3_orden = ""
}
// (al empezar el Fin de paso) la velocidad que manda cada ataque
function gato_fin() {
	if (!variable_instance_exists(id, "gato_modo")) exit
	if (gato_modo == 4) { hspeed = gato_muro(gato_dir) ? 0 : gato_v; direct = gato_dir }
	else if (gato_modo == 5)
	{
		direct = gato_dir
		hspeed = gato_muro(gato_dir) ? 0 : 4 * gato_dir
		if (state == 2) { vspeed = 3; gravity = 0 }
	}
	else if (gato_modo == 6) { hspeed = 0; direct = gato_dir }
	else if (gato_modo == 7) { vspeed = min(vspeed, 1.5); hspeed = clamp(hspeed, -1.125, 1.125) }
	else if (gato_modo > 0) direct = gato_dir
	martillo_fin()
}
// Caja del golpe: centro _cx por delante y _cy por encima de los pies, y sus dos mitades
function gato_golpe(_cx, _cy, _mx, _my) {
	var _c = x + _cx * gato_dir, _h = bbox_bottom + 1 - _cy
	golpe_enemigos_3dw(_c - _mx, _h - _my, _c + _mx, _h + _my - 1, 98, gato_dados)
	if (gato_modo == 5 || gato_bloque) exit
	var _bx = x + 16 * gato_dir, _pie = bbox_bottom + 1
	if (golpe_bloque_3dw(_bx, _pie - 8, false) || (gato_modo != 4 && golpe_bloque_3dw(_bx, _pie - 24, false))) gato_bloque = true
}
// Golpea el bloque que haya en ese punto. _duros: también rompe los bloques duros. true = había uno
function golpe_bloque_3dw(_x, _y, _duros) {
	if (caja_3dw_zona(_x, _y, _x, _y) > 0) return true
	var _o = noone
	if (_duros)
	{
		_o = collision_point(_x, _y, obj_block_rock, false, true)
		if (_o != noone)
		{
			with (_o) if (alarm[0] < 0) alarm[0] = 1
			return true
		}
	}
	_o = collision_point(_x, _y, obj_blockparent, false, true)
	if (_o == noone) return false
	with (_o)
	{
		if (ready == 0)
		{
			snd3dw_play(snd_bump, 0, false)
			if (object_index == obj_flipblock && global.apariencia != 2) alarm[2] = 1
			else if (object_index == obj_noteblock) { ready = 1; vspeed = -1.5; event_user(0) }
			else { ready = 1; vspeed = -2; alarm[0] = 4; event_user(0) }
		}
	}
	return true
}
// Enemigos del rectángulo, cada uno una vez por golpe (_dados los recuerda)
function golpe_enemigos_3dw(_x1, _y1, _x2, _y2, _dureza, _dados) {
	var _l = ds_list_create()
	for (var _t = 0; _t < 2; _t++)
	{
		ds_list_clear(_l)
		var _n = collision_rectangle_list(_x1, _y1, _x2, _y2, _t ? obj_enemyparent_held : obj_enemyparent, false, true, _l, false)
		for (var i = 0; i < _n; i++)
		{
			var _o = ds_list_find_value(_l, i), _ya = false
			if (!instance_exists(_o)) continue
			for (var k = 0; k < array_length(_dados); k++) if (_dados[k] == _o) _ya = true
			if (_ya) continue
			if (_t == 0 && (_o.hardness > _dureza || _o.stomp == 1)) continue
			if (_t == 1 && _o.held != 0) continue
			array_push(_dados, _o)
			martillo_derrota(_o)
		}
	}
	ds_list_destroy(_l)
}
// Sprite del gato encima del normal (ver mario_spr): solo se ve con ropa propia o en el tema glitch; si no, manda a3_orden
function gato_spr() {
	if (!variable_instance_exists(id, "gato_modo") || !gato_3dw()) return -1
	if (gato_pared > 0) return spr_NSMBU_mario_cat_pared
	if (gato_modo == 5) return spr_NSMBU_mario_cat_picado
	if (gato_modo == 4 || gato_modo == 6) return spr_NSMBU_mario_cat_tumbado
	if (gato_modo > 0) return spr_NSMBU_mario_cat_arana
	return -1
}
function gato_img() {
	if (gato_pared > 0) return (gato_pared == 1 && gato_v == 0) ? 0 : (gato_t div 6) mod 4
	if (gato_modo == 5) return (gato_t div 5) mod 4
	if (gato_modo == 4 || gato_modo == 6) return (gato_t div 8) mod 2
	if (gato_modo > 0) return min(3, gato_t div 4)
	return 0
}

// ── Mario obrero (3D World) ─────────────────────────────────────────────────────────────────────
// El traje de pingüino es el Súper Martillo (global.powerup == -38), con los tiempos y golpes de Super Mario Maker 2:
// el martillazo dura 35 pasos en el suelo (frena) y 25 en el aire; con arriba, sin izquierda ni derecha, pone una caja.
//   martillo_modo: 1 suelo · 2 aire · 3 rebota contra una pared · 4 prepara la caja · 5 la pone
function martillo_3dw() {
	return global.powerup == -38 && variable_global_exists("e3dw_activo") && global.e3dw_activo
}
function martillo_ini() {
	gato_ini()
	if (!variable_instance_exists(id, "martillo_modo"))
	{
		martillo_modo = 0; martillo_t = 0; martillo_golpe = false; martillo_dir = 1; martillo_v = 0; martillo_dados = []; caja_tope = 0; martillo_cajas = []
	}
}
// ¿Está clavado en el martillazo (todavía no puede saltar)?
function martillo_quieto() {
	if (variable_instance_exists(id, "gato_modo") && gato_modo == 6) return true   // (el gato, recién caído del picado)
	return variable_instance_exists(id, "martillo_modo") && ((martillo_modo == 1 && martillo_t < 25) || martillo_modo >= 3)
}
// (al empezar el Step de obj_marioU)
function martillo_paso() {
	martillo_ini()
	caja_culazo()   // cajas de madera
	if (!martillo_3dw() || global.yoshi != 0 || inclown != 0 || disablecontrols != 0 || isswim == 1 || state >= 3)
	{
		martillo_modo = 0; martillo_t = 0
		if (martillo_3dw()) { a3_orden = ""; a3_fijo = -1 }
		exit
	}
	a3_orden = ""; a3_fijo = -1
	var _suelo = (state < 2), _lados = mj_k(global.izquierda) || mj_k(global.derecha)
	if (martillo_modo == 0 && mj_kp(global.lanzar_agarrar) && holding == 0 && isduck == 0 && walljump == 0 && groundpount == 0)
	{
		martillo_t = 0; martillo_golpe = false; martillo_dados = []; martillo_dir = direct; martillo_v = hspeed
		if (_suelo && mj_k(global.arriba) && !_lados)
		{
			martillo_modo = 4
			martillo_v = 0
			snd3dw_play(snd_g3_caja0, 0, false)
		}
		else
		{
			martillo_modo = _suelo ? 1 : 2
			snd3dw_play(snd_g3_pre, 0, false, 1, 0, 1 + random(0.2))
		}
	}
	if (martillo_modo == 0) exit
	martillo_t++
	switch (martillo_modo)
	{
		case 1: case 2:
			if (martillo_modo == 2 && _suelo && martillo_t <= 11) { martillo_modo = 1; martillo_v = hspeed }
			else if (martillo_modo == 1 && !_suelo) martillo_modo = 2
			if (_suelo) martillo_v = sign(martillo_v) * max(0, abs(martillo_v) - ((snow == 1) ? 0.05 : 0.15))
			if (martillo_t == ((martillo_modo == 1) ? 13 : 11)) snd3dw_play(snd_g3_golpe, 0, false)
			martillo_golpear()
			if (martillo_modo == 3) break
			a3_orden = (martillo_modo == 1) ? "o_suelo" : "o_aire"
			a3_fijo = martillo_t
			if (martillo_t >= ((martillo_modo == 1) ? 35 : 25) || (martillo_t >= 25 && (_lados || mj_kp(global.saltar) || mj_kp(global.lanzar_agarrar)))) martillo_modo = 0
			break
		case 3:
			martillo_v = sign(martillo_v) * max(0, abs(martillo_v) - 0.05)
			if (martillo_t >= 22) martillo_modo = 0
			break
		case 4:
			if (martillo_t >= 10) { martillo_modo = 5; martillo_t = 0 }
			break
		case 5:
			if (martillo_t == 3) martillo_caja()
			if (martillo_t >= 10) martillo_modo = 0
	}
	if (martillo_modo >= 3)
	{
		a3_orden = (martillo_modo == 3) ? "o_rebota" : ((martillo_modo == 4) ? "o_caja0" : "o_caja")
		a3_fijo = martillo_t
	}
	if (martillo_modo == 0) { a3_orden = ""; a3_fijo = -1 }
}
// (al empezar el Fin de paso, desde gato_fin)
function martillo_fin() {
	if (!variable_instance_exists(id, "martillo_modo") || martillo_modo == 0) exit
	direct = martillo_dir
	if (martillo_modo != 2) hspeed = gato_muro(sign(martillo_v)) ? 0 : martillo_v
}
function martillo_golpear() {
	var _pie = bbox_bottom + 1, _t = martillo_t
	if (_t > 10 && _t < 18)
	{
		var _c = x + (20 + min(2 * (_t - 10) - 8, 0)) * martillo_dir
		golpe_enemigos_3dw(_c - 10, _pie - 28, _c + 10, _pie - 1, 99, martillo_dados)
	}
	if (_t < 11 || _t > 17 || martillo_golpe) exit
	var _bx = x + 22 * martillo_dir
	if (golpe_bloque_3dw(_bx, _pie - 24, true) || golpe_bloque_3dw(_bx, _pie - 8, true))
	{
		martillo_golpe = true
		snd3dw_play(snd_g3_da, 0, false)
	}
	else if (_t >= ((martillo_modo == 1) ? 12 : 11) && _t <= 14 && collision_point(x + 21 * martillo_dir, _pie - 13, obj_solid, true, true) != noone)
	{
		// La cabeza da en una pared: rebota y lo echa atrás
		martillo_modo = 3; martillo_t = 0; martillo_v = -martillo_dir
		snd3dw_play(snd_g3_rebote, 0, false)
		if (global.jugador == 0 || global.jugador == 3) gato_voz("reb", 3)
	}
}
// Pone una caja delante (como mucho 5: la más vieja desaparece)
function martillo_caja() {
	var _cx = round(x + 16 * martillo_dir) - 8, _cy = round(bbox_bottom + 1) - 16
	if (martillo_dir > 0) _cx = max(_cx, ceil(bbox_right) + 1)
	else _cx = min(_cx, floor(bbox_left) - 16)
	if (collision_rectangle(_cx + 1, _cy + 1, _cx + 14, _cy + 14, obj_solid, true, true) != noone) exit
	snd3dw_play(snd_g3_caja, 0, false)
	var _o = instance_create(_cx, _cy, obj_caja_obra)
	_o.image_index = 1 + clamp(global.jugador, 0, 3)
	var _l = []
	for (var i = 0; i < array_length(martillo_cajas); i++) if (instance_exists(martillo_cajas[i])) array_push(_l, martillo_cajas[i])
	array_push(_l, _o)
	if (array_length(_l) > 5)
	{
		with (_l[0]) caja_3dw_romper()
		array_delete(_l, 0, 1)
	}
	martillo_cajas = _l
}
function martillo_derrota(_o) {
	snd3dw_stop(scr_snd_kick())
	snd3dw_play(scr_snd_kick(), 0, false)
	with (_o)
	{
		with (instance_create(round((bbox_left + bbox_right) / 2), round((bbox_top + bbox_bottom) / 2) - 8, obj_smoke))
		{
			sprite_index = spr_NSMBU_spinthump
			depth = -9
		}
		with (instance_create(x, y, obj_score)) event_user(0)
		event_user(0)
	}
}
// Sprite del martillazo encima del normal (ver mario_spr): la patada de Mario/Luigi obrero
function martillo_spr() {
	if (!variable_instance_exists(id, "martillo_modo") || martillo_modo == 0 || !martillo_3dw()) return -1
	return spr_NSMBU_mario_penguin_shoot
}
function martillo_fot() {
	// levanta el martillo (1-2), lo baja de golpe (3-4) y vuelve poco a poco a estar de pie (5-12)
	if (martillo_modo >= 3) return 12
	var t = martillo_t * 44 / 35
	if (t <= 4) return 1
	if (t <= 10) return 2
	if (t <= 13) return 3
	if (t <= 20) return 4
	return min(12, 5 + (t - 21) div 3)
}
function martillo_img() {
	return martillo_fot()
}
// El martillo en la mano (en el Draw de Mario, después de dibujarlo)
function martillo_dibujar() {
	if (martillo_spr() < 0 || martillo_modo >= 3 || (variable_instance_exists(id, "a3_ok") && a3_ok)) return   // (en la animación oficial ya va puesto)
	// mano (desde el origen de Mario mirando a la derecha) y giro del martillo (0 = cabeza arriba)
	var _f = martillo_fot(), _hx, _hy, _a
	switch (_f)
	{
		case 1: _hx = -6; _hy = 10; _a = 40; break
		case 2: _hx = -2; _hy = 7; _a = 70; break
		case 3: _hx = 7; _hy = 20; _a = -40; break
		case 4: case 5: case 6: _hx = 7; _hy = 24; _a = -100; break
		case 7: _hx = 5; _hy = 24; _a = -80; break
		case 8: _hx = 4; _hy = 23; _a = -60; break
		case 9: _hx = 3; _hy = 22; _a = -45; break
		case 10: _hx = 3; _hy = 22; _a = -30; break
		case 11: _hx = 2; _hy = 21; _a = -20; break
		default: _hx = 2; _hy = 21; _a = -10
	}
	draw_sprite_ext(spr_NSMBU_martillo_mano, 0, round(x) + _hx * direct, round(y) + 1 + _hy, direct, 1, _a * direct, c_white, image_alpha)
}

// ── Cajas de madera (3D World) ──────────────────────────────────────────────────────────────────
// La base vacía (obj_pipebase, u obj_base sin monedas ni llaves) es en 3D World una caja de madera
// que se rompe: con el martillo (martillo_golpear), el gato, el culazo siendo grande
// (caja_culazo), un caparazón, una bola de pinchos grande o una explosión
function caja_3dw_es() {
	if (!variable_global_exists("e3dw_activo") || !global.e3dw_activo) return false
	return object_index == obj_caja_obra || object_index == obj_pipebase || (object_index == obj_base && tipo < 0)
}
// (en la caja) se rompe en trozos
function caja_3dw_romper() {
	if (!caja_3dw_es()) exit
	snd3dw_stop(scr_snd_break())
	snd3dw_play(scr_snd_break(), 0, false)
	var _chica = (object_index == obj_caja_obra)
	for (var i = 0; i < (_chica ? 4 : 8); i++)
	{
		var _der = i mod 2
		with (instance_create(x + (_chica ? (_der ? 12 : 4) : (_der ? 24 : 8)), y + 4 + (i div 2) * 8, obj_shard))
		{
			sprite_index = spr_3dw_caja_trozo
			image_index = i mod 4
			motion_set(_der ? (45 + (i div 2) * 10) : (135 - (i div 2) * 10), 5)
			dir = _der ? 0 : 1
		}
	}
	instance_destroy()
}
// Rompe todas las cajas del rectángulo; devuelve cuántas
function caja_3dw_zona(_x1, _y1, _x2, _y2) {
	var _l = ds_list_create(), _r = 0
	var _n = collision_rectangle_list(_x1, _y1, _x2, _y2, obj_solid, false, true, _l, false)
	for (var i = 0; i < _n; i++)
	{
		var _o = ds_list_find_value(_l, i)
		with (_o) if (caja_3dw_es()) { _r++; caja_3dw_romper() }
	}
	ds_list_destroy(_l)
	return _r
}
// (en Mario) Culazo siendo grande, justo antes de tocar la caja. Si se mantiene abajo sigue y rompe
// también las de debajo; si no, solo la primera
function caja_culazo() {
	if (groundpount != 2) { caja_tope = 0; exit }
	if (caja_tope == 1 || global.powerup == 0 || vspeed <= 0) exit
	if (!variable_global_exists("e3dw_activo") || !global.e3dw_activo) exit
	if (caja_3dw_zona(bbox_left + 1, bbox_bottom, bbox_right - 1, bbox_bottom + vspeed + 3) > 0 && !mj_k(global.abajo))
		caja_tope = 1
}
// (en la caja, cada paso)
function caja_3dw_paso() {
	if (!caja_3dw_es()) exit
	var _w = (object_index == obj_caja_obra) ? 16 : 32
	// El gato (arañazo o en picado) y las explosiones
	var _romper = place_meeting(x, y, obj_penguin_attack) || place_meeting(x, y, obj_explosion) || place_meeting(x, y, obj_clown_explotion) || place_meeting(x, y, obj_gold_explosion)
	// Un caparazón que acaba de rebotar contra ella (al rebotar deja un obj_blockbumper)
	if (!_romper && collision_rectangle(x - 2, y + 4, x + _w + 1, y + _w - 5, obj_blockbumper, false, true)) _romper = true
	// Un caparazón lanzado hacia arriba
	if (!_romper)
	{
		var _s = collision_rectangle(x + 2, y + _w - 1, x + _w - 3, y + _w + 4, obj_shell_held, false, true)
		if (_s != noone && _s.vspeed < -1) _romper = true
	}
	// Una bola de pinchos grande rodando
	if (!_romper)
	{
		var _b = collision_rectangle(x - 9, y + 2, x, y + _w - 3, obj_spike_ball_b, false, true)
		if (_b != noone && _b.hspeed > 0) _romper = true
		_b = collision_rectangle(x + _w - 1, y + 2, x + _w + 8, y + _w - 3, obj_spike_ball_b, false, true)
		if (_b != noone && _b.hspeed < 0) _romper = true
	}
	if (_romper) caja_3dw_romper()
}

// ¿La meta es la del castillo (hacha y puente)? En 3D World, como en SMM2, siempre es el mástil
function meta_castillo() {
	return global.bg_level == "castle" && !(global.apariencia == 3 && global.estilo_3dw == 1)
}

// Meta y bandera de mitad de 3D World (modelos de SMM2). El tono es el de la luz de cada entorno en SMM2.
// spr_3dw_meta: 0 asta con su base, 1 condición sin cumplir, 2 lo mismo en el castillo
// spr_3dw_banderas: 80 dibujos de cada una: Bowser, la del castillo, Mario, Luigi, Toad y Toadette
// spr_3dw_checkpoint: 38 de cada una (Bowser y los cuatro) y 40 de cada personaje al tocarla
function meta_3dw() { return global.apariencia == 3 && global.estilo_3dw == 1 }
function meta_3dw_tono() {
	if (es_glitch()) return c_white
	if (global.modo_noche == 1) return make_colour_rgb(185, 205, 240)
	switch (global.bg_level)
	{
		case "underground": return make_colour_rgb(195, 224, 228)
		case "airship": return make_colour_rgb(229, 243, 255)
		case "ghost": return make_colour_rgb(148, 213, 188)
		case "castle": return make_colour_rgb(195, 193, 167)
		case "snow": return make_colour_rgb(193, 223, 247)
		case "sky": return make_colour_rgb(223, 225, 223)
		case "forest": return make_colour_rgb(213, 255, 201)
		case "underwater": return make_colour_rgb(155, 201, 255)
	}
	return c_white
}
function meta_3dw_pinta(_s, _i, _x, _y, _som) {
	if (_som) draw_sprite_ext(_s, _i, _x + 3, _y + 3, 1, 1, 0, c_black, 0.4)
	else draw_sprite_ext(_s, _i, _x, _y, 1, 1, 0, meta_3dw_tono(), 1)
}
// (_x, _y) = la esquina del suelo de meta. _estado: 0 abierta, 1 condición sin cumplir
function meta_3dw_asta(_x, _y, _estado, _som = false) {
	var _i = 0
	if (_estado == 1) _i = (global.bg_level == "castle") ? 2 : 1
	meta_3dw_pinta(spr_3dw_meta, _i, _x + 12, _y - 8, _som)
}
// _baja: lo que ha bajado desde arriba
function meta_3dw_bandera(_x, _y, _cual, _baja, _som = false) {
	meta_3dw_pinta(spr_3dw_banderas, _cual * 80 + floor(current_time * 0.06) mod 80, _x + 12, _y - 145 + clamp(_baja, 0, 114), _som)
}
// (self = la bandera de la meta) la dibuja; _cual = -1: la del jugador
function meta_3dw_ondea(_cual, _som = false) {
	if (!instance_exists(obj_flagpole) || !instance_exists(obj_ground3)) exit
	if (_cual < 0) _cual = 2 + bandera_pj()
	meta_3dw_bandera(obj_ground3.x, obj_ground3.y, _cual, y - (obj_flagpole.y + 9), _som)
}
// (self = lo que hace sombra) true si la ha dibujado
function meta_3dw_sombra() {
	var _o = object_index
	if (_o != obj_flagpole && _o != obj_SMB_flag && _o != obj_NSMBU_flag_mario && _o != obj_checkpoint && _o != obj_checkpoint_res) return false
	if (!meta_3dw()) return false
	if (_o == obj_flagpole)
	{
		if (instance_exists(obj_ground3)) meta_3dw_asta(obj_ground3.x, obj_ground3.y, (sprite_index == spr_NSMBU_flagpole_disabled) ? 1 : 0, true)
	}
	else if (_o == obj_SMB_flag) meta_3dw_ondea((global.bg_level == "castle") ? 1 : 0, true)
	else if (_o == obj_NSMBU_flag_mario) meta_3dw_ondea(-1, true)
	else if (_o == obj_checkpoint) checkpoint_3dw(true)
	else draw_sprite_ext(spr_3dw_checkpoint, floor(current_time * 0.06) mod 38, x_draw + 3, y_draw + 17, s_scalex, s_scaley, rotacion, c_black, 0.4)
	return true
}
// De qué personaje es la bandera (0 Mario, 1 Luigi, 2 Toad, 3 Toadette)
function bandera_pj() {
	var _p = pj_principal()
	if (global.mj_activo)
	{
		var _j = jug_num()
		if (_j >= 0 && _j < array_length(global.mj_jug)) _p = global.mj_jug[_j].pj
	}
	return (_p >= 0 && _p <= 3) ? _p : 0
}
function checkpoint_3dw(_som = false) {
	var _f = floor(current_time * 0.06) mod 38
	if (sprite_index == spr_NSMBU_checkpoint_mario) _f += 38 * (1 + bandera_pj())
	else if (sprite_index == spr_NSMBU_checkpoint_move) _f = 190 + 40 * bandera_pj() + min(39, floor(image_index / image_number * 40))
	if (_som) draw_sprite_ext(spr_3dw_checkpoint, _f, suave(x) + 3, y + 17, 1, 1, rotacion, c_black, 0.4)
	else draw_sprite_ext(spr_3dw_checkpoint, _f, suave(x), y + 14, 1, 1, rotacion, meta_3dw_tono(), 1)
}

// Al abrir el panel de Apariencia: va subiendo aparte los dibujos de los demás estilos (tools/fix_calienta.py), para
// que al elegir uno el juego (y el sonido) no se pare. Solo en la web; en los móviles justos de memoria, no.
function apariencia_calienta() {
	if (!IS_WEB || global.ligero > 0) exit
	var _e = ["spr_SMB_", "spr_SMB3_", "spr_", "spr_NSMBU_", "s3dw_spr_NSMBU_", "snw_spr_NSMBU_"]
	var _q = ["mario_editor", "ground", "block", "qblock", "coin", "mario_big_idle"]
	for (var i = 0; i < 6; i++)
	{
		for (var j = 0; j < 6; j++)
		{
			var _s = asset_get_index(_e[i] + _q[j])
			if (_s >= 0 && sprite_exists(_s)) sprite_prefetch(_s)
		}
	}
	var _c = ["spr_cards_SMB", "spr_cards_SMB3", "spr_cards_SMW", "spr_cards_NSMBU", "s3dw_spr_cards_NSMBU", "snw_spr_cards_NSMBU"]
	for (var k = 0; k < 6; k++)
	{
		var _t = asset_get_index(_c[k])
		if (_t >= 0) sprite_prefetch(_t)
	}
}

// ---------- Salir de 3D World ----------
// Lo que solo existe en 3D World (los demás estilos no tienen dibujos para ello)
function estilo_3dw_solo() { return ["obj_tubot_res", "obj_warpbox_res", "obj_pyonchu_res"]; }
function estilo_3dw_avisa(_carta) {
	snd3dw_play(snd_abrir_menu, 0, false)
	var _v = instance_create_depth(0, 0, -1000, obj_ventana_verificar)
	_v.texto = tr("Al cambiar a esta apariencia podrían desaparecer\nalgunos elementos que solo existen en\nSuper Mario 3D World. ¿Quieres continuar?",
		"Changing to this Game Style may erase\nsome parts that only exist in\nSuper Mario 3D World. Is that OK?",
		"Ao mudar para esta aparência, podem desaparecer\nalguns elementos que só existem em\nSuper Mario 3D World. Quer continuar?",
		"Cambiando stile potrebbero sparire\nalcuni elementi che esistono solo in\nSuper Mario 3D World. Vuoi continuare?",
		"切换到此游戏风格后，\n只存在于超级马力欧3D世界的\n部分零件可能会消失。确定吗？")
	_v.accion = method({ c: _carta }, function() { with (c) estilo_ok = 1 })
}
function estilo_3dw_limpia() {
	var _l = estilo_3dw_solo(), _n = array_length(_l), i, j
	for (i = 0; i < _n; i++)
	{
		var _o = asset_get_index(_l[i])
		instance_activate_object(_o)
		with (_o) { borra_anima(); instance_destroy() }
		// Las cartas de la barra de arriba pasan a ser el bloque de pinchos, que está en su misma rueda
		with (obj_card_item)
		{
			if (obj == _o)
			{
			if (global.select_resource == _o) global.select_resource = obj_spikeblock_res
			obj = obj_spikeblock_res
			obj_draw = 251 + (variable_global_exists("pincho_color") ? global.pincho_color : 0)
			}
		}
	}
	// Los que llevan dentro las tuberías
	instance_activate_object(obj_tuberia_res)
	with (obj_tuberia_res) for (i = 0; i < _n; i++) if (enemigo == _l[i]) enemigo = ""
	// Y la otra zona del nivel, que va guardada en texto
	if (!variable_global_exists("zona_otra") || global.zona_otra == "") exit
	var _m = json_decode(global.zona_otra)
	if (!zona_es_area(_m)) exit
	var _obj = ds_map_find_value(_m, "NIVEL"), _tub = ds_map_find_value(_m, "TUBERIAS")
	for (j = ds_list_size(_obj) - 1; j >= 0; j--)
	{
		var _nom = ds_map_find_value(ds_list_find_value(_obj, j), "object")
		for (i = 0; i < _n; i++) if (_nom == _l[i]) { ds_list_delete(_obj, j); break }
	}
	for (j = 0; j < ds_list_size(_tub); j++)
	{
		var _t = ds_list_find_value(_tub, j)
		for (i = 0; i < _n; i++) if (ds_map_find_value(_t, "enemigo") == _l[i]) ds_map_replace(_t, "enemigo", "")
	}
	global.zona_otra = json_encode(_m)
	ds_map_destroy(_m)
}
