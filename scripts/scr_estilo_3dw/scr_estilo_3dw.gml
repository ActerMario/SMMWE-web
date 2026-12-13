// Estilo Super Mario 3D World (no existe en 3.5.1). Por dentro es NSMBU (global.apariencia = 3)
// con global.estilo_3dw = 1: cada sprite NSMBU de la lista toma el dibujo de su s3dw_<nombre>
// (importados del pack con tools/importar_3dw.py) y al volver a NSMBU recupera una copia del
// original. Así el resto del juego no cambia: las comprobaciones de "apariencia == 3" siguen igual.
// El nivel lo guarda en la clave "estilo_3dw" (los que no la tienen son NSMBU).

// Pone o quita los sprites de 3D World según el estilo actual (se llama cada paso desde
// obj_persistent y al elegir estilo en el editor)
function estilo_3dw_sync() {
	if (!variable_global_exists("estilo_3dw")) global.estilo_3dw = 0
	if (!variable_global_exists("e3dw_activo"))
	{
		global.e3dw_activo = false
		global.e3dw_copias = []
	}
	var _quiero = (global.estilo_3dw == 1 && global.apariencia == 3)
	if (_quiero == global.e3dw_activo) exit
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

// Estilo 3D World guardado en un nivel (0 si no lo tiene)
function estilo_3dw_de(_map) {
	var _v = ds_map_find_value(_map, "estilo_3dw")
	if (is_undefined(_v)) return 0
	return (real(_v) == 1) ? 1 : 0
}

// Fotograma del logo del estilo actual en spr_carteles (5 = 3D World)
function estilo_logo() {
	if (global.apariencia == 3 && variable_global_exists("estilo_3dw") && global.estilo_3dw == 1) return 5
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
		"spr_NSMBU_chain_b", "spr_NSMBU_chain", "spr_NSMBU_champicoptero_res", "spr_NSMBU_champicoptero",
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
		"spr_NSMBU_ice_coin", "spr_NSMBU_key_deads", "spr_NSMBU_key", "spr_NSMBU_koopa_red",
		"spr_NSMBU_koopa_red_wakeup", "spr_NSMBU_koopa", "spr_NSMBU_koopa_wakeup", "spr_NSMBU_mp1_overworld",
		"spr_NSMBU_mp2_overworld", "spr_NSMBU_mp3_overworld", "spr_NSMBU_mushroom", "spr_NSMBU_musicblock",
		"spr_NSMBU_noteblock", "spr_NSMBU_nube", "spr_NSMBU_oneway", "spr_NSMBU_onoffblock_off",
		"spr_NSMBU_onoffblock_on", "spr_NSMBU_onoffplatform_blue", "spr_NSMBU_onoffplatform", "spr_NSMBU_pblock",
		"spr_NSMBU_pinchos_night", "spr_NSMBU_pinchos", "spr_NSMBU_pink_coin", "spr_NSMBU_pipes_part",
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
		"spr_NSMBU_thwomp", "spr_NSMBU_torbellino", "spr_NSMBU_water", "spr_oneway_res",
		"spr_pipebase", "spr_podoboo_res", "spr_pplant_res", "spr_skewer_base",
		"spr_skewer_res", "spr_SMW_thwomp_res", "spr_spike_ball_b_res", "spr_spike_ball_night_res",
		"spr_spike_ball_res", "spr_spike_deads", "spr_spike_res", "spr_spiny_res",
		"spr_spring_land_res", "spr_tile_grid", "spr_water_beach_down", "spr_water_down"
	]
}

// Relieve del suelo en 3D World (ver obj_relieve_3dw). Como si la cámara estuviera un poco por
// arriba: el fondo de cada bloque se va hacia un punto de fuga en el centro, cerca de lo alto de
// la pantalla. Lo de abajo enseña más la cara de arriba y lo de arriba se ve casi plano; lo de los
// lados enseña un poco el lateral que mira al centro
#macro RELIEVE_FY 0.05      // cuánto se ve la cara de arriba por cada píxel por debajo del horizonte
#macro RELIEVE_FX 0.03      // y el lateral por cada píxel de separación del centro
#macro RELIEVE_HORIZONTE 40 // píxeles desde lo alto de la pantalla
function relieve_3dw_pieza(_x1, _y1, _x2, _y2, _vx, _vy, _a) {
	if (x < _x1 || x > _x2 || y < _y1 || y > _y2 || !visible || sprite_index < 0) exit
	var _w = sprite_get_width(sprite_index), _h = sprite_get_height(sprite_index)
	var _xo = x - sprite_get_xoffset(sprite_index), _yo = y - sprite_get_yoffset(sprite_index)
	// ¿Tiene algún hueco arriba o a los lados? (se mira una vez; las de dentro las tapan sus vecinas)
	// (las del editor se pueden mover, así que esas no se apuntan)
	if (object_index == obj_ground || !variable_instance_exists(id, "rel_borde"))
	{
		var _o1 = object_index
		rel_borde = false
		var _px = [_xo + _w / 2, _xo + _w + 2, _xo - 2, _xo + _w + 2, _xo - 2], _py = [_yo - 2, _yo + _h / 2, _yo + _h / 2, _yo - 2, _yo - 2]
		for (var i = 0; i < 5; i++)
			if (!position_meeting(_px[i], _py[i], _o1) && !position_meeting(_px[i], _py[i], obj_modelsolid) && !position_meeting(_px[i], _py[i], obj_modelbgo) && !position_meeting(_px[i], _py[i], obj_ground))
				rel_borde = true
	}
	if (!rel_borde) exit
	// Desplazamiento del fondo del bloque hacia el punto de fuga
	var _cx = _xo + _w / 2, _cy = _yo + _h / 2
	var _dx = (_vx - _cx) * RELIEVE_FX * _a
	var _dy = min(0, (_vy - _cy) * RELIEVE_FY) * _a
	var _n = min(10, ceil(max(abs(_dx), abs(_dy))))
	if (_n < 1) exit
	for (var k = _n; k >= 1; k--)
	{
		var _t = k / _n
		var _v = round(215 - _t * 70)
		draw_sprite_ext(sprite_index, image_index, round(x + _dx * _t), round(y + _dy * _t), image_xscale, image_yscale, 0, make_color_rgb(_v, _v, _v), image_alpha)
	}
}
