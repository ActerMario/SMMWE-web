// Estilo Super Mario 3D World (no existe en 3.5.1). Por dentro es NSMBU (global.apariencia = 3)
// con global.estilo_3dw = 1: cada sprite NSMBU de la lista toma el dibujo de su s3dw_<nombre>
// (importados del pack con tools/importar_3dw.py) y al volver a NSMBU recupera una copia del
// original. Así el resto del juego no cambia: las comprobaciones de "apariencia == 3" siguen igual.
// El nivel lo guarda en la clave "estilo_3dw" (los que no la tienen son NSMBU).

// Pone o quita los sprites de 3D World y de Newer según el estilo actual (se llama cada paso desde
// obj_persistent y al elegir estilo en el editor). Newer (scr_newer) se quita antes y se pone después,
// para que las copias de los originales sean siempre las de NSMBU
function estilo_3dw_sync() {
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
				_c = sprite_duplicate(spr_firemaker)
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

// Mario de 3D World (aparte: si juegas con Luigi, Luigi manda; ver luigi_nsmbu_sync, que al
// quitarse pone global.e3dw_mario = false para que aquí se vuelva a poner)
function estilo_3dw_mario_sync(_estilo) {
	if (!variable_global_exists("e3dw_mario")) { global.e3dw_mario = false; global.e3dw_mcopias = [] }
	var _pj = global.jugador
	if (variable_global_exists("mj_activo") && global.mj_activo) _pj = global.mj_jugador_orig
	var _quiero = _estilo && !(_pj == 1 && global.apariencia == 3)
	var _l = estilo_3dw_mario_lista()
	var _n = array_length(_l)
	// Los originales se guardan la primera vez (al arrancar, antes de que Luigi cambie nada)
	if (array_length(global.e3dw_mcopias) == 0)
		for (var i = 0; i < _n; i++)
		{
			var _s0 = asset_get_index(_l[i])
			var _c = -1
			if (_s0 >= 0) { _c = sprite_duplicate(spr_firemaker); sprite_assign(_c, _s0) }
			global.e3dw_mcopias[i] = _c
		}
	if (_quiero == global.e3dw_mario) exit
	// Con Luigi aún puesto se espera a que lo quite (si no, se mezclarían)
	if (_quiero && variable_global_exists("lui_activo") && global.lui_activo) exit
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
		"spr_NSMBU_pinchos_night", "spr_NSMBU_pinchos", "spr_NSMBU_spikeblock", "spr_NSMBU_nswitch", "spr_NSMBU_pink_coin", "spr_NSMBU_pipes_part",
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

// Dibuja una pieza de suelo con su relieve detrás. _t0 = dónde va el frente (en fracciones del
// relieve: -0.5 jugando, 0 en el editor) ; _frente = dibujar también el frente
function relieve_3dw_dibujar(_spr, _img, _x, _y, _xs, _ys, _alpha, _t0, _frente) {
	var _w = sprite_get_width(_spr), _h = sprite_get_height(_spr)
	var _cx = _x - sprite_get_xoffset(_spr) + _w / 2, _cy = _y - sprite_get_yoffset(_spr) + _h / 2
	// Una capa cada 2 píxeles (como mucho 5): se ve igual y se dibuja la mitad
	var _n = min(5, ceil(max(abs(relieve_3dw_dx(_cx)), abs(relieve_3dw_dy(_cy))) / 2))
	for (var k = _n; k >= 1; k--)
	{
		// El suelo se dibuja capa a capa, de la del fondo a la de delante (rel_capa, 5 a 1): pieza a pieza, el lateral
		// oscuro de una quedaba encima de la de al lado y salían rayitas verticales en las uniones de las rampas
		if (global.rel_capa > 0 && ceil(k / _n * 5) != global.rel_capa) continue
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
		var _p = ds_priority_delete_max(_pq)
		_l[_n] = _p
		_n++
	}
	ds_priority_destroy(_pq)
	for (var c = 5; c >= 1; c--)
	{
		global.rel_capa = c
		for (var i = 0; i < _n; i++)
		{
			var _q = _l[i]
			with (_q)
			{
				// (en la primera capa se quitan las que no tienen borde: casi todas son de dentro del suelo)
				relieve_3dw_pieza(_x1, _y1, _x2, _y2, -0.5)
				if (c == 5 && variable_instance_exists(id, "rel_borde") && !rel_borde) _l[i] = noone
			}
		}
		with (obj_ground2) relieve_3dw_suelo2(_x1, _x2, -0.5)
		with (obj_ground3) relieve_3dw_suelo2(_x1, _x2, -0.5)
	}
	global.rel_capa = 0
}

// Relieve de una pieza (lo dibuja obj_relieve_3dw por detrás de todo el suelo)
function relieve_3dw_pieza(_x1, _y1, _x2, _y2, _t0) {
	if (!relieve_3dw_es_suelo() && object_index != obj_ground) exit   // las decoraciones no tienen relieve
	if (x < _x1 || x > _x2 || y < _y1 || y > _y2 || !visible || sprite_index < 0) exit
	var _w = sprite_get_width(sprite_index), _h = sprite_get_height(sprite_index)
	var _xo = x - sprite_get_xoffset(sprite_index), _yo = y - sprite_get_yoffset(sprite_index)
	// ¿Tiene algún hueco arriba o a los lados? (se mira una vez; las de dentro las tapan sus vecinas)
	// (las del editor se pueden mover, así que esas no se apuntan)
	if (object_index == obj_ground || !variable_instance_exists(id, "rel_borde"))
		relieve_3dw_borde(_xo, _yo, _w, _h)
	if (!rel_borde) exit
	relieve_3dw_dibujar(sprite_index, image_index, x, y, image_xscale, image_yscale, image_alpha, _t0, false)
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
	var _pz = suelo_piezas()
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
// que se trepa como la enredadera y copa de campana a rayas arriba. Dentro de la copa Mario queda
// detrás y se ve gris con puntitos; al llegar arriba del todo se queda encima, se gira con los
// lados y al saltar sale disparado dando vueltas hacia donde mira
#macro ARBOL_COPA_H 44
function arbol_3dw() {
	return global.apariencia == 3 && variable_global_exists("estilo_3dw") && global.estilo_3dw == 1
}
// Tronco (el último trozo con la base) y, si _copa, la copa encima
function arbol_dibujar(_x, _y, _n, _copa) {
	for (var v = 0; v < _n; v++)
		draw_sprite(spr_3dw_arbol_tronco, (v == _n - 1) ? 1 : 0, _x, _y + v * 16)
	if (_copa) draw_sprite(spr_3dw_arbol_copa, 0, _x + 8, _y)
}
// (en un obj_vine_green, en Fin de dibujo) la copa por delante de Mario y los que están dentro de
// ella, en gris con puntitos
function arbol_copa_dibujar() {
	var _cx = x + 8
	draw_sprite(spr_3dw_arbol_copa, 0, _cx, y)
	var _x1 = _cx - 24, _y1 = y, _x2 = _cx + 24, _y2 = y + ARBOL_COPA_H
	with (obj_marioU)
		if (visible && arbol_suelto() && arbol_toca(_x1, _y1 + 2, _x2, _y2)) arbol_silueta(_cx, other.y)
	with (obj_mario)
		if (visible && arbol_suelto() && arbol_toca(_x1, _y1 + 2, _x2, _y2)) arbol_silueta(_cx, other.y)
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
	draw_sprite(spr_3dw_arbol_copa, 0, _copa_x - round(x) + 48, _copa_y - round(y) - 1 + 64)
	// y lo que queda fuera de la caja de la copa se borra (multiplicar por transparencia 0)
	var _l = _copa_x - 24 - round(x) + 48, _t = _copa_y - round(y) - 1 + 64
	draw_set_alpha(0)
	draw_rectangle(-1, -1, 97, _t - 1, false)
	draw_rectangle(-1, _t + ARBOL_COPA_H, 97, 97, false)
	draw_rectangle(-1, -1, _l - 1, 97, false)
	draw_rectangle(_l + 48, -1, 97, 97, false)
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
		arbol = noone; arbol_ang = 0; arbol_giro = 0; arbol_vuelta = 0; arbol_dir = 1
	}
}
function arbol_subir(_a) {
	arbol_ini()
	arbol = _a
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
		if ((arbol_giro > 6 && (state < 2 || _suelo)) || state == 3 || arbol_giro > 300) arbol_giro = 0
	}
	if (arbol == noone) return false
	if (!instance_exists(arbol)) { arbol = noone; return false }
	hspeed = 0; vspeed = 0; gravity = 0; state = 0
	// Arriba del todo, agachado encima (como en 3D World)
	sprite_index = scr_NSMBU_crouch_idle()
	image_speed = 0
	image_index = 0
	x = arbol.x + 8
	y += (arbol.y + 1) - bbox_bottom
	// A los lados: solo mira hacia ese lado
	if (mj_kp(global.izquierda)) direct = -1
	else if (mj_kp(global.derecha)) direct = 1
	// Saltar: sale disparado girando hacia donde mira
	if (mj_kp(global.saltar) || mj_kp(global.saltar_spin))
	{
		arbol = noone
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
// En 3D World la Súper Campana ocupa el hueco del champiñón hélice (como en Mario Maker 2): es el
// mismo poder (global.powerup == -30) y sus sprites (s3dw_spr_NSMBU_mario_helice_*) son los del gato,
// pero en vez de volar con la hélice: con correr araña (rompe bloques y daña enemigos, con
// obj_penguin_attack), saltando contra una pared trepa por ella un rato y abajo en el aire se tira
// en picado (y al caer sigue deslizándose)
function gato_3dw() {
	return global.powerup == -43 && variable_global_exists("e3dw_activo") && global.e3dw_activo
}
function gato_ini() {
	if (!variable_instance_exists(id, "gato_arana"))
	{
		gato_arana = 0; gato_pared = 0; gato_picado = 0; gato_t = 0; gato_cd = 0; gato_pared_usada = false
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
// (al empezar el Step de obj_marioU) true = está trepando por una pared y el resto del Step no toca
function gato_paso() {
	gato_ini()
	if (!gato_3dw() || global.yoshi != 0 || inclown != 0 || disablecontrols != 0)
	{
		gato_arana = 0; gato_pared = 0; gato_picado = 0
		return false
	}
	if (gato_cd > 0) gato_cd--
	if (state < 2) gato_pared_usada = false
	var _ataque = false
	// Arañazo
	if (gato_arana > 0)
	{
		gato_arana++
		if (gato_arana > 16) gato_arana = 0
		else _ataque = true
	}
	else if (mj_kp(global.lanzar_agarrar) && holding == 0 && gato_pared == 0 && gato_picado == 0 && gato_cd == 0 && isduck == 0)
	{
		gato_arana = 1; gato_cd = 22; _ataque = true
		snd3dw_play(snd_NSMBU_airspin, 0, false)
	}
	// En picado: en el aire va hacia abajo y adelante; al tocar el suelo sigue deslizándose
	if (gato_picado == 0 && mj_kp(global.abajo) && state == 2 && gato_pared == 0 && holding == 0 && groundpount == 0 && walljump == 0)
	{
		gato_picado = 1; gato_arana = 0
		snd3dw_play(snd_NSMBU_spinjump, 0, false)
	}
	if (gato_picado == 1)
	{
		hspeed = 3.2 * direct
		if (vspeed < 3.4) vspeed = 3.4
		if (state < 2) { gato_picado = 2; gato_t = 0; snd3dw_play(snd_NSMBU_penguin_slide, 0, false) }
		_ataque = true
	}
	else if (gato_picado == 2)
	{
		gato_t++
		hspeed *= 0.965
		_ataque = true
		if (abs(hspeed) < 0.4 || gato_t > 45 || state == 2 || mj_kp(global.saltar)) { gato_picado = 0; if (abs(hspeed) < 0.4) hspeed = 0 }
	}
	if (_ataque && !instance_exists(obj_penguin_attack))
		instance_create(x + 5, y + 12, obj_penguin_attack)
	// Trepar por la pared: saltando contra ella (una vez por salto)
	if (gato_pared == 0 && state == 2 && !gato_pared_usada && gato_picado == 0 && holding == 0 && groundpount == 0
		&& ((direct == 1 && mj_k(global.derecha)) || (direct == -1 && mj_k(global.izquierda))) && gato_muro(direct))
	{
		gato_pared = 1; gato_pared_usada = true; gato_arana = 0; walljump = 0
		snd3dw_stop(snd_NSMBU_desllizarse_walljump)
	}
	if (gato_pared > 0)
	{
		gato_pared++
		var _hacia = (direct == 1) ? mj_k(global.derecha) : mj_k(global.izquierda)
		if (mj_kp(global.saltar))
		{
			// salta hacia el otro lado
			gato_pared = 0; direct = -direct; hspeed = 2.4 * direct; vspeed = -4.3; state = 2; jumpnow = 1
			snd3dw_play(scr_jump(), 0, false)
			return false
		}
		if (!_hacia) { gato_pared = 0; return false }
		if (!gato_muro(direct))
		{
			// arriba del todo: se sube al borde
			gato_pared = 0; vspeed = -3.2; hspeed = 1.2 * direct; state = 2
			return false
		}
		gravity = 0; hspeed = 0; vspeed = 0; state = 2; walljump = 0
		// (Mario se mueve con su propio código en el Fin de paso, que aquí no se hace: se mueve a mano)
		var _v = (gato_pared < 80) ? -1.3 : 0.7
		if (_v < 0 && collision_line(bbox_left + 1, bbox_top - 2, bbox_right - 1, bbox_top - 2, obj_solid, false, true)) _v = 0
		if (_v > 0 && collision_line(bbox_left + 1, bbox_bottom + 1, bbox_right - 1, bbox_bottom + 2, obj_solid, false, true)) { gato_pared = 0; state = 0; return false }
		y += _v
		return true
	}
	return false
}
// Sprite del gato encima del normal (ver mario_spr)
function gato_spr() {
	if (!variable_instance_exists(id, "gato_arana") || !gato_3dw()) return -1
	if (gato_pared > 0) return spr_NSMBU_mario_cat_pared
	if (gato_picado == 1) return spr_NSMBU_mario_cat_picado
	if (gato_picado == 2) return spr_NSMBU_mario_cat_tumbado
	if (gato_arana > 0) return spr_NSMBU_mario_cat_arana
	return -1
}
function gato_img() {
	if (gato_pared > 0) return (gato_pared div 6) mod 4
	if (gato_picado == 1) return (current_time div 80) mod 4
	if (gato_picado == 2) return (gato_t div 8) mod 2
	if (gato_arana > 0) return min(3, gato_arana div 4)
	return 0
}

// ── Mario obrero (3D World) ─────────────────────────────────────────────────────────────────────
// En 3D World el traje de pingüino es el Súper Martillo (como en Mario Maker 2): mismo poder
// (global.powerup == -38) con los sprites de Mario/Luigi obrero (s3dw_/s3dl_spr_NSMBU_mario_penguin_*,
// tools/crear_martillo.py). En vez de bolas de nieve y deslizarse, con el botón de lanzar da un
// martillazo delante: rompe los bloques duros, golpea los demás bloques y derrota enemigos (también
// a los Thwomps)
#macro MARTILLO_DURA 44
function martillo_3dw() {
	return global.powerup == -38 && variable_global_exists("e3dw_activo") && global.e3dw_activo
}
// (al empezar el Step de obj_marioU)
function martillo_paso() {
	if (!variable_instance_exists(id, "martillo_t")) { martillo_t = 0; martillo_golpe = false; caja_tope = 0 }
	caja_culazo()   // cajas de madera
	if (!martillo_3dw() || global.yoshi != 0 || inclown != 0 || disablecontrols != 0 || isswim == 1)
	{
		martillo_t = 0
		return
	}
	if (martillo_t > 0)
	{
		martillo_t++
		if (martillo_t >= 14 && !martillo_golpe) martillo_golpear()
		if (martillo_t > MARTILLO_DURA) martillo_t = 0
	}
	else if (mj_kp(global.lanzar_agarrar) && holding == 0 && isduck == 0 && walljump == 0 && groundpount == 0)
	{
		martillo_t = 1; martillo_golpe = false
		snd3dw_play(snd_NSMBU_hammer_throw, 0, false)
	}
}
function martillo_golpear() {
	martillo_golpe = true
	var _x1, _x2
	if (direct == 1) { _x1 = bbox_right - 2; _x2 = bbox_right + 22 }
	else { _x1 = bbox_left - 22; _x2 = bbox_left + 2 }
	var _y1 = bbox_top - 6, _y2 = bbox_bottom - 1
	caja_3dw_zona(_x1, _y1, _x2, _y2)   // cajas de madera
	var _l = ds_list_create(), _n, i, _o
	// bloques duros: se rompen
	_n = collision_rectangle_list(_x1, _y1, _x2, _y2, obj_block_rock, false, true, _l, false)
	for (i = 0; i < _n; i++)
	{
		_o = ds_list_find_value(_l, i)
		with (_o) if (alarm[0] < 0) alarm[0] = 1
	}
	ds_list_clear(_l)
	// los demás bloques: como si los golpeara desde abajo (como el ataque del pingüino)
	_n = collision_rectangle_list(_x1, _y1, _x2, _y2, obj_blockparent, false, true, _l, false)
	for (i = 0; i < _n; i++)
	{
		_o = ds_list_find_value(_l, i)
		with (_o)
		{
			if (ready == 0)
			{
				snd3dw_play(snd_bump, 0, false)
				if (object_index == obj_flipblock && global.apariencia != 2)
					alarm[2] = 1
				else if (object_index == obj_noteblock)
				{
					ready = 1; vspeed = -1.5
					event_user(0)
				}
				else
				{
					ready = 1; vspeed = -2; alarm[0] = 4
					event_user(0)
				}
			}
		}
	}
	ds_list_clear(_l)
	// enemigos (los Thwomps también: tienen dureza 99)
	_n = collision_rectangle_list(_x1, _y1, _x2, _y2, obj_enemyparent, false, true, _l, false)
	for (i = 0; i < _n; i++)
	{
		_o = ds_list_find_value(_l, i)
		if (instance_exists(_o) && _o.hardness <= 99 && _o.stomp != 1) martillo_derrota(_o)
	}
	ds_list_clear(_l)
	_n = collision_rectangle_list(_x1, _y1, _x2, _y2, obj_enemyparent_held, false, true, _l, false)
	for (i = 0; i < _n; i++)
	{
		_o = ds_list_find_value(_l, i)
		if (instance_exists(_o) && _o.held == 0) martillo_derrota(_o)
	}
	ds_list_destroy(_l)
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
	if (!variable_instance_exists(id, "martillo_t") || martillo_t <= 0 || !martillo_3dw()) return -1
	return spr_NSMBU_mario_penguin_shoot
}
function martillo_fot() {
	// levanta el martillo (1-2), lo baja de golpe (3-4) y vuelve poco a poco a estar de pie (5-12)
	var t = martillo_t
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
	if (martillo_spr() < 0) return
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
	return object_index == obj_pipebase || (object_index == obj_base && tipo < 0)
}
// (en la caja) se rompe en trozos
function caja_3dw_romper() {
	if (!caja_3dw_es()) exit
	snd3dw_stop(scr_snd_break())
	snd3dw_play(scr_snd_break(), 0, false)
	for (var i = 0; i < 8; i++)
	{
		var _der = i mod 2
		with (instance_create(x + (_der ? 24 : 8), y + 4 + (i div 2) * 8, obj_shard))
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
	// El gato (arañazo o en picado) y las explosiones
	var _romper = place_meeting(x, y, obj_penguin_attack) || place_meeting(x, y, obj_explosion) || place_meeting(x, y, obj_clown_explotion) || place_meeting(x, y, obj_gold_explosion)
	// Un caparazón que acaba de rebotar contra ella (al rebotar deja un obj_blockbumper)
	if (!_romper && collision_rectangle(x - 2, y + 4, x + 33, y + 27, obj_blockbumper, false, true)) _romper = true
	// Un caparazón lanzado hacia arriba
	if (!_romper)
	{
		var _s = collision_rectangle(x + 2, y + 31, x + 29, y + 36, obj_shell_held, false, true)
		if (_s != noone && _s.vspeed < -1) _romper = true
	}
	// Una bola de pinchos grande rodando
	if (!_romper)
	{
		var _b = collision_rectangle(x - 9, y + 2, x, y + 29, obj_spike_ball_b, false, true)
		if (_b != noone && _b.hspeed > 0) _romper = true
		_b = collision_rectangle(x + 31, y + 2, x + 40, y + 29, obj_spike_ball_b, false, true)
		if (_b != noone && _b.hspeed < 0) _romper = true
	}
	if (_romper) caja_3dw_romper()
}
