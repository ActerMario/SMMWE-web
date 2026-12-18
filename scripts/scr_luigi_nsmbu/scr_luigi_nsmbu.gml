// Luigi en NSMBU y 3D World (en 3.5.1 solo está Mario en NSMBU). Mismo método que el estilo 3D World
// (scr_estilo_3dw): cada spr_NSMBU_mario_* toma el dibujo de su slui_<nombre> (pack "Luigi in
// NSMBU", tools/importar_luigi.py) cuando el personaje elegido es Luigi, y recupera una copia del
// original al volver a Mario. En el multijugador va el personaje del jugador 1 (todos los Marios
// NSMBU comparten los sprites).

function luigi_nsmbu_sync() {
	if (!variable_global_exists("lui_activo"))
	{
		global.lui_activo = false
		global.lui_copias = []
	}
	var _pj = global.jugador
	if (variable_global_exists("mj_activo") && global.mj_activo) _pj = global.mj_jugador_orig
	var _quiero = (_pj == 1 && global.apariencia == 3)
	if (_quiero == global.lui_activo) exit
	luigi_gato_sync(true)   // (primero se quita el gato de Luigi, para que se recupere lo de antes)
	var _l = luigi_nsmbu_lista()
	var _n = array_length(_l)
	if (array_length(global.lui_copias) == 0)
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
			global.lui_copias[i] = _c
		}
	}
	for (var i = 0; i < _n; i++)
	{
		var _s = asset_get_index(_l[i])
		if (_s < 0) continue
		if (_quiero)
		{
			var _p = asset_get_index("slui_" + _l[i])
			if (_p >= 0) sprite_assign(_s, _p)
		}
		else if (global.lui_copias[i] >= 0)
			sprite_assign(_s, global.lui_copias[i])
	}
	global.lui_activo = _quiero
	// Al quitar a Luigi vuelven los originales: si toca, que se vuelva a poner el Mario de 3D World
	if (!_quiero && variable_global_exists("e3dw_mario")) global.e3dw_mario = false
}

// Sprites de Mario NSMBU que cambian con Luigi
function luigi_nsmbu_lista() {
	return [
		"spr_NSMBU_mario_arcon_acrouch", "spr_NSMBU_mario_arcon_airspin", "spr_NSMBU_mario_arcon_climb_pole",
		"spr_NSMBU_mario_arcon_climb", "spr_NSMBU_mario_arcon_crouch_fall", "spr_NSMBU_mario_arcon_crouch_idle",
		"spr_NSMBU_mario_arcon_crouch_jump", "spr_NSMBU_mario_arcon_crouch", "spr_NSMBU_mario_arcon_dead1",
		"spr_NSMBU_mario_arcon_dead2", "spr_NSMBU_mario_arcon_doblejump", "spr_NSMBU_mario_arcon_drybones",
		"spr_NSMBU_mario_arcon_flip_start", "spr_NSMBU_mario_arcon_flip", "spr_NSMBU_mario_arcon_fly_d",
		"spr_NSMBU_mario_arcon_fly_fall", "spr_NSMBU_mario_arcon_fly_start", "spr_NSMBU_mario_arcon_fly",
		"spr_NSMBU_mario_arcon_fly_turn", "spr_NSMBU_mario_arcon_flyhold_start", "spr_NSMBU_mario_arcon_flyhold",
		"spr_NSMBU_mario_arcon_goalpole", "spr_NSMBU_mario_arcon_ground_idle", "spr_NSMBU_mario_arcon_groundpound_canceled",
		"spr_NSMBU_mario_arcon_groundpount", "spr_NSMBU_mario_arcon_hold_airspin", "spr_NSMBU_mario_arcon_hold_ground",
		"spr_NSMBU_mario_arcon_hold_jump", "spr_NSMBU_mario_arcon_hold_spinjump", "spr_NSMBU_mario_arcon_hold",
		"spr_NSMBU_mario_arcon_idle", "spr_NSMBU_mario_arcon_jump_star", "spr_NSMBU_mario_arcon_jump1",
		"spr_NSMBU_mario_arcon_jump2", "spr_NSMBU_mario_arcon_jump3", "spr_NSMBU_mario_arcon_kick",
		"spr_NSMBU_mario_arcon_run", "spr_NSMBU_mario_arcon_runmax", "spr_NSMBU_mario_arcon_skid_left",
		"spr_NSMBU_mario_arcon_skid_right", "spr_NSMBU_mario_arcon_skid", "spr_NSMBU_mario_arcon_spinjump",
		"spr_NSMBU_mario_arcon_standup_pole", "spr_NSMBU_mario_arcon_standup", "spr_NSMBU_mario_arcon_stun",
		"spr_NSMBU_mario_arcon_swim_fall", "spr_NSMBU_mario_arcon_swim_float", "spr_NSMBU_mario_arcon_swim_ground",
		"spr_NSMBU_mario_arcon_swim_hold", "spr_NSMBU_mario_arcon_swim_idle", "spr_NSMBU_mario_arcon_swim",
		"spr_NSMBU_mario_arcon_swim_walk", "spr_NSMBU_mario_arcon_triple_jump0", "spr_NSMBU_mario_arcon_triple_jump1",
		"spr_NSMBU_mario_arcon_triple_jump2", "spr_NSMBU_mario_arcon_triple_jump3", "spr_NSMBU_mario_arcon_walk",
		"spr_NSMBU_mario_arcon_walkhold", "spr_NSMBU_mario_arcon_walkhome", "spr_NSMBU_mario_arcon_walkpipes",
		"spr_NSMBU_mario_arcon_wallslide_l", "spr_NSMBU_mario_arcon_wallslide_r", "spr_NSMBU_mario_big_acrouch",
		"spr_NSMBU_mario_big_airspin1", "spr_NSMBU_mario_big_climb_pole", "spr_NSMBU_mario_big_climb_start",
		"spr_NSMBU_mario_big_climb", "spr_NSMBU_mario_big_crouch_fall", "spr_NSMBU_mario_big_crouch_idle",
		"spr_NSMBU_mario_big_crouch_jump", "spr_NSMBU_mario_big_crouch", "spr_NSMBU_mario_big_dead1",
		"spr_NSMBU_mario_big_dead2", "spr_NSMBU_mario_big_drybones", "spr_NSMBU_mario_big_flip_start",
		"spr_NSMBU_mario_big_flip", "spr_NSMBU_mario_big_goalpole", "spr_NSMBU_mario_big_ground_idle",
		"spr_NSMBU_mario_big_groundpound_canceled", "spr_NSMBU_mario_big_groundpound", "spr_NSMBU_mario_big_hold_airspin",
		"spr_NSMBU_mario_big_hold_ground", "spr_NSMBU_mario_big_hold_jump", "spr_NSMBU_mario_big_hold_spinjump",
		"spr_NSMBU_mario_big_hold", "spr_NSMBU_mario_big_idle", "spr_NSMBU_mario_big_jump_star",
		"spr_NSMBU_mario_big_jump1", "spr_NSMBU_mario_big_jump2", "spr_NSMBU_mario_big_jump3",
		"spr_NSMBU_mario_big_run", "spr_NSMBU_mario_big_runmax", "spr_NSMBU_mario_big_skid_left",
		"spr_NSMBU_mario_big_skid_right", "spr_NSMBU_mario_big_skid", "spr_NSMBU_mario_big_spincrouch",
		"spr_NSMBU_mario_big_spinjump", "spr_NSMBU_mario_big_standup", "spr_NSMBU_mario_big_walk",
		"spr_NSMBU_mario_big_walkhold", "spr_NSMBU_mario_big_walkhome", "spr_NSMBU_mario_editor",
		"spr_NSMBU_mario_editor_water", "spr_NSMBU_mario_fire_drybones", "spr_NSMBU_mario_fire_ground_idle",
		"spr_NSMBU_mario_fire_idle", "spr_NSMBU_mario_fire_shoot", "spr_NSMBU_mario_helice_acrouch",
		"spr_NSMBU_mario_helice_climb_idle", "spr_NSMBU_mario_helice_climb_pole", "spr_NSMBU_mario_helice_climb_start",
		"spr_NSMBU_mario_helice_climb", "spr_NSMBU_mario_helice_crouch_fall", "spr_NSMBU_mario_helice_crouch_idle",
		"spr_NSMBU_mario_helice_crouch_jump", "spr_NSMBU_mario_helice_crouch", "spr_NSMBU_mario_helice_dead1",
		"spr_NSMBU_mario_helice_dead2", "spr_NSMBU_mario_helice_down_spin_hold", "spr_NSMBU_mario_helice_down_spin",
		"spr_NSMBU_mario_helice_drill_spin_end", "spr_NSMBU_mario_helice_drill_spin", "spr_NSMBU_mario_helice_drybones",
		"spr_NSMBU_mario_helice_fall_hold", "spr_NSMBU_mario_helice_fall", "spr_NSMBU_mario_helice_fly",
		"spr_NSMBU_mario_helice_goalpole", "spr_NSMBU_mario_helice_ground_idle", "spr_NSMBU_mario_helice_groundpound_canceled",
		"spr_NSMBU_mario_helice_groundpound", "spr_NSMBU_mario_helice_hold_fly", "spr_NSMBU_mario_helice_hold_ground",
		"spr_NSMBU_mario_helice_hold_jump", "spr_NSMBU_mario_helice_hold_spinjump", "spr_NSMBU_mario_helice_hold",
		"spr_NSMBU_mario_helice_idle", "spr_NSMBU_mario_helice_jump_star", "spr_NSMBU_mario_helice_jump1",
		"spr_NSMBU_mario_helice_jump2", "spr_NSMBU_mario_helice_jump3", "spr_NSMBU_mario_helice_kick",
		"spr_NSMBU_mario_helice_run", "spr_NSMBU_mario_helice_runmax", "spr_NSMBU_mario_helice_skid_left",
		"spr_NSMBU_mario_helice_skid_right", "spr_NSMBU_mario_helice_skid", "spr_NSMBU_mario_helice_spinjump",
		"spr_NSMBU_mario_helice_standup_pole", "spr_NSMBU_mario_helice_standup", "spr_NSMBU_mario_helice_stun",
		"spr_NSMBU_mario_helice_swim_fall", "spr_NSMBU_mario_helice_swim_float", "spr_NSMBU_mario_helice_swim_ground",
		"spr_NSMBU_mario_helice_swim_hold", "spr_NSMBU_mario_helice_swim_idle", "spr_NSMBU_mario_helice_swim_kick",
		"spr_NSMBU_mario_helice_swim", "spr_NSMBU_mario_helice_swim_walk", "spr_NSMBU_mario_helice_triple_jump0",
		"spr_NSMBU_mario_helice_triple_jump1", "spr_NSMBU_mario_helice_triple_jump2", "spr_NSMBU_mario_helice_triple_jump3",
		"spr_NSMBU_mario_helice_walk", "spr_NSMBU_mario_helice_walkhold", "spr_NSMBU_mario_helice_walkhome",
		"spr_NSMBU_mario_helice_walkpipes", "spr_NSMBU_mario_helice_wall_slide", "spr_NSMBU_mario_penguin_acrouch",
		"spr_NSMBU_mario_penguin_airspin", "spr_NSMBU_mario_penguin_climb_pole", "spr_NSMBU_mario_penguin_climb_start",
		"spr_NSMBU_mario_penguin_climb", "spr_NSMBU_mario_penguin_crouch_fall", "spr_NSMBU_mario_penguin_crouch_idle",
		"spr_NSMBU_mario_penguin_crouch_jump", "spr_NSMBU_mario_penguin_crouch", "spr_NSMBU_mario_penguin_dead1",
		"spr_NSMBU_mario_penguin_dead2", "spr_NSMBU_mario_penguin_drybones", "spr_NSMBU_mario_penguin_goalpole",
		"spr_NSMBU_mario_penguin_ground_idle", "spr_NSMBU_mario_penguin_groundpound_canceled", "spr_NSMBU_mario_penguin_groundpount",
		"spr_NSMBU_mario_penguin_hold_airspin", "spr_NSMBU_mario_penguin_hold_ground", "spr_NSMBU_mario_penguin_hold_jump",
		"spr_NSMBU_mario_penguin_hold_spinjump", "spr_NSMBU_mario_penguin_hold", "spr_NSMBU_mario_penguin_idle",
		"spr_NSMBU_mario_penguin_jump_star", "spr_NSMBU_mario_penguin_jump1", "spr_NSMBU_mario_penguin_jump2",
		"spr_NSMBU_mario_penguin_jump3", "spr_NSMBU_mario_penguin_kick", "spr_NSMBU_mario_penguin_run",
		"spr_NSMBU_mario_penguin_runmax", "spr_NSMBU_mario_penguin_shoot", "spr_NSMBU_mario_penguin_skid_left",
		"spr_NSMBU_mario_penguin_skid_right", "spr_NSMBU_mario_penguin_skid", "spr_NSMBU_mario_penguin_slide_airspin",
		"spr_NSMBU_mario_penguin_slide_jump", "spr_NSMBU_mario_penguin_slide_start", "spr_NSMBU_mario_penguin_slide",
		"spr_NSMBU_mario_penguin_spincrouch", "spr_NSMBU_mario_penguin_spinjump", "spr_NSMBU_mario_penguin_standup_pole",
		"spr_NSMBU_mario_penguin_standup", "spr_NSMBU_mario_penguin_stun", "spr_NSMBU_mario_penguin_swim_hold",
		"spr_NSMBU_mario_penguin_swim_idle", "spr_NSMBU_mario_penguin_swim_kick", "spr_NSMBU_mario_penguin_swim_shoot",
		"spr_NSMBU_mario_penguin_swim", "spr_NSMBU_mario_penguin_triple_jump0", "spr_NSMBU_mario_penguin_triple_jump1",
		"spr_NSMBU_mario_penguin_triple_jump2", "spr_NSMBU_mario_penguin_triple_jump3", "spr_NSMBU_mario_penguin_walk",
		"spr_NSMBU_mario_penguin_walkhold", "spr_NSMBU_mario_penguin_walkhome", "spr_NSMBU_mario_penguin_walkpipes",
		"spr_NSMBU_mario_penguin_wall_slide", "spr_NSMBU_mario_small_acrouch", "spr_NSMBU_mario_small_airspin1",
		"spr_NSMBU_mario_small_climb_pole", "spr_NSMBU_mario_small_climb_start", "spr_NSMBU_mario_small_climb",
		"spr_NSMBU_mario_small_crouch_fall", "spr_NSMBU_mario_small_crouch_idle", "spr_NSMBU_mario_small_crouch_jump",
		"spr_NSMBU_mario_small_crouch", "spr_NSMBU_mario_small_dead1", "spr_NSMBU_mario_small_dead2",
		"spr_NSMBU_mario_small_drybones", "spr_NSMBU_mario_small_flip_start", "spr_NSMBU_mario_small_flip",
		"spr_NSMBU_mario_small_goalpole", "spr_NSMBU_mario_small_ground_idle", "spr_NSMBU_mario_small_groundpound_canceled",
		"spr_NSMBU_mario_small_groundpound_stop", "spr_NSMBU_mario_small_groundpound", "spr_NSMBU_mario_small_hold_airspin",
		"spr_NSMBU_mario_small_hold_ground", "spr_NSMBU_mario_small_hold_jump_right", "spr_NSMBU_mario_small_hold_spinjump",
		"spr_NSMBU_mario_small_hold", "spr_NSMBU_mario_small_idle", "spr_NSMBU_mario_small_jump_star",
		"spr_NSMBU_mario_small_jump1", "spr_NSMBU_mario_small_jump2", "spr_NSMBU_mario_small_jump3",
		"spr_NSMBU_mario_small_kick", "spr_NSMBU_mario_small_run", "spr_NSMBU_mario_small_runmax",
		"spr_NSMBU_mario_small_skid_left", "spr_NSMBU_mario_small_skid_right", "spr_NSMBU_mario_small_skid",
		"spr_NSMBU_mario_small_spincrouch", "spr_NSMBU_mario_small_spinjump", "spr_NSMBU_mario_small_standup_pole",
		"spr_NSMBU_mario_small_standup", "spr_NSMBU_mario_small_stun", "spr_NSMBU_mario_small_swim_fall",
		"spr_NSMBU_mario_small_swim_float", "spr_NSMBU_mario_small_swim_ground", "spr_NSMBU_mario_small_swim_hold",
		"spr_NSMBU_mario_small_swim_idle", "spr_NSMBU_mario_small_swim_kick", "spr_NSMBU_mario_small_swim",
		"spr_NSMBU_mario_small_swim_walk", "spr_NSMBU_mario_small_triple_jump0", "spr_NSMBU_mario_small_triple_jump1",
		"spr_NSMBU_mario_small_triple_jump2", "spr_NSMBU_mario_small_triple_jump3", "spr_NSMBU_mario_small_walk",
		"spr_NSMBU_mario_small_walkhold", "spr_NSMBU_mario_small_walkhome", "spr_NSMBU_mario_small_walkpipes",
		"spr_NSMBU_mario_small_wall_slide", "spr_NSMBU_mario_turn", "spr_NSMBU_mariojump_start",
		"spr_DSM_NSMBU_lives", "spr_mario_intro2", "spr_NSMBU_checkpoint_mario",
		"spr_NSMBU_checkpoint_move", "spr_NSMBU_checkpoint", "spr_NSMBU_mario_big_drill_spin",
		"spr_NSMBU_mario_big_kick", "spr_NSMBU_mario_big_standup_pole", "spr_NSMBU_mario_big_stun",
		"spr_NSMBU_mario_big_swim", "spr_NSMBU_mario_big_swim_fall", "spr_NSMBU_mario_big_swim_float",
		"spr_NSMBU_mario_big_swim_ground", "spr_NSMBU_mario_big_swim_hold", "spr_NSMBU_mario_big_swim_idle",
		"spr_NSMBU_mario_big_swim_kick", "spr_NSMBU_mario_big_swim_walk", "spr_NSMBU_mario_big_triple_jump0",
		"spr_NSMBU_mario_big_triple_jump1", "spr_NSMBU_mario_big_triple_jump2", "spr_NSMBU_mario_big_triple_jump3",
		"spr_NSMBU_mario_big_walkpipes", "spr_NSMBU_mario_big_wall_slide", "spr_NSMBU_mario_fire_acrouch",
		"spr_NSMBU_mario_fire_airspin1", "spr_NSMBU_mario_fire_climb", "spr_NSMBU_mario_fire_climb_pole",
		"spr_NSMBU_mario_fire_climb_start", "spr_NSMBU_mario_fire_crouch", "spr_NSMBU_mario_fire_crouch_fall",
		"spr_NSMBU_mario_fire_crouch_idle", "spr_NSMBU_mario_fire_crouch_jump", "spr_NSMBU_mario_fire_dead1",
		"spr_NSMBU_mario_fire_dead2", "spr_NSMBU_mario_fire_flip", "spr_NSMBU_mario_fire_flip_start",
		"spr_NSMBU_mario_fire_goalpole", "spr_NSMBU_mario_fire_groundpound", "spr_NSMBU_mario_fire_groundpound_canceled",
		"spr_NSMBU_mario_fire_hold", "spr_NSMBU_mario_fire_hold_airspin", "spr_NSMBU_mario_fire_hold_ground",
		"spr_NSMBU_mario_fire_hold_jump", "spr_NSMBU_mario_fire_hold_spinjump", "spr_NSMBU_mario_fire_jump1",
		"spr_NSMBU_mario_fire_jump2", "spr_NSMBU_mario_fire_jump3", "spr_NSMBU_mario_fire_jump_star",
		"spr_NSMBU_mario_fire_kick", "spr_NSMBU_mario_fire_run", "spr_NSMBU_mario_fire_runmax",
		"spr_NSMBU_mario_fire_skid", "spr_NSMBU_mario_fire_skid_left", "spr_NSMBU_mario_fire_skid_right",
		"spr_NSMBU_mario_fire_spincrouch", "spr_NSMBU_mario_fire_spinjump", "spr_NSMBU_mario_fire_standup",
		"spr_NSMBU_mario_fire_standup_pole", "spr_NSMBU_mario_fire_stun", "spr_NSMBU_mario_fire_swim",
		"spr_NSMBU_mario_fire_swim_fall", "spr_NSMBU_mario_fire_swim_float", "spr_NSMBU_mario_fire_swim_ground",
		"spr_NSMBU_mario_fire_swim_hold", "spr_NSMBU_mario_fire_swim_idle", "spr_NSMBU_mario_fire_swim_kick",
		"spr_NSMBU_mario_fire_swim_shoot", "spr_NSMBU_mario_fire_swim_walk", "spr_NSMBU_mario_fire_triple_jump0",
		"spr_NSMBU_mario_fire_triple_jump1", "spr_NSMBU_mario_fire_triple_jump2", "spr_NSMBU_mario_fire_triple_jump3",
		"spr_NSMBU_mario_fire_walk", "spr_NSMBU_mario_fire_walkhold", "spr_NSMBU_mario_fire_walkhome",
		"spr_NSMBU_mario_fire_walkpipes", "spr_NSMBU_mario_fire_wall_slide", "spr_NSMBU_mario_helice_airspin1",
		"spr_NSMBU_mario_helice_flip", "spr_NSMBU_mario_helice_flip_start", "spr_NSMBU_mario_helice_hold_airspin",
		"spr_NSMBU_mario_helice_remolino", "spr_NSMBU_mario_helice_transform", "spr_NSMBU_mario_penguin_hurt",
		"spr_NSMBU_mario_small_caught", "spr_NSMBU_mario_small_ride", "spr_NSMBU_mario_small_ride_run",
		"spr_NSMBU_mario_small_slide"
	]
}

// Luigi gato y obrero en 3D World: con Luigi puesto, los sprites de la campana (spr_NSMBU_mario_arcon_* y
// spr_NSMBU_mario_cat_*) y del martillo (spr_NSMBU_mario_penguin_*) toman su s3dl_<nombre>; al quitar el estilo o a Luigi vuelven los de antes
function luigi_gato_sync(_quitar = false) {
	if (!variable_global_exists("lui_gato")) { global.lui_gato = false; global.lui_gcopias = [] }
	var _quiero = !_quitar && variable_global_exists("lui_activo") && global.lui_activo && variable_global_exists("e3dw_activo") && global.e3dw_activo
	if (_quiero == global.lui_gato) exit
	var _l = luigi_gato_lista(), _n = array_length(_l)
	for (var i = 0; i < _n; i++)
	{
		var _s = asset_get_index(_l[i])
		if (_s < 0) continue
		if (_quiero)
		{
			// (copia de lo que había: el propulsor de Luigi o el gato de Mario)
			if (array_length(global.lui_gcopias) <= i || global.lui_gcopias[i] < 0) global.lui_gcopias[i] = sprite_duplicate(spr_firemaker)
			sprite_assign(global.lui_gcopias[i], _s)
			var _p = asset_get_index("s3dl_" + _l[i])
			if (_p >= 0) sprite_assign(_s, _p)
		}
		else if (array_length(global.lui_gcopias) > i && global.lui_gcopias[i] >= 0)
			sprite_assign(_s, global.lui_gcopias[i])
	}
	global.lui_gato = _quiero
}
function luigi_gato_lista() {
	return [
		"spr_NSMBU_mario_cat_arana", "spr_NSMBU_mario_cat_pared", "spr_NSMBU_mario_cat_picado",
		"spr_NSMBU_mario_cat_tumbado", "spr_NSMBU_mario_arcon_acrouch", "spr_NSMBU_mario_arcon_airspin",
		"spr_NSMBU_mario_arcon_climb", "spr_NSMBU_mario_arcon_climb_pole", "spr_NSMBU_mario_arcon_crouch",
		"spr_NSMBU_mario_arcon_crouch_fall", "spr_NSMBU_mario_arcon_crouch_idle", "spr_NSMBU_mario_arcon_crouch_jump",
		"spr_NSMBU_mario_arcon_dead1", "spr_NSMBU_mario_arcon_dead2", "spr_NSMBU_mario_arcon_doblejump",
		"spr_NSMBU_mario_arcon_drybones", "spr_NSMBU_mario_arcon_flip", "spr_NSMBU_mario_arcon_flip_start",
		"spr_NSMBU_mario_arcon_fly", "spr_NSMBU_mario_arcon_fly_d", "spr_NSMBU_mario_arcon_fly_fall",
		"spr_NSMBU_mario_arcon_fly_start", "spr_NSMBU_mario_arcon_fly_turn", "spr_NSMBU_mario_arcon_flyhold",
		"spr_NSMBU_mario_arcon_flyhold_start", "spr_NSMBU_mario_arcon_goalpole", "spr_NSMBU_mario_arcon_ground_idle",
		"spr_NSMBU_mario_arcon_groundpound_canceled", "spr_NSMBU_mario_arcon_groundpount", "spr_NSMBU_mario_arcon_hold",
		"spr_NSMBU_mario_arcon_hold_airspin", "spr_NSMBU_mario_arcon_hold_ground", "spr_NSMBU_mario_arcon_hold_jump",
		"spr_NSMBU_mario_arcon_hold_spinjump", "spr_NSMBU_mario_arcon_idle", "spr_NSMBU_mario_arcon_jump1",
		"spr_NSMBU_mario_arcon_jump2", "spr_NSMBU_mario_arcon_jump3", "spr_NSMBU_mario_arcon_jump_star",
		"spr_NSMBU_mario_arcon_kick", "spr_NSMBU_mario_arcon_run", "spr_NSMBU_mario_arcon_runmax",
		"spr_NSMBU_mario_arcon_skid", "spr_NSMBU_mario_arcon_skid_left", "spr_NSMBU_mario_arcon_skid_right",
		"spr_NSMBU_mario_arcon_spinjump", "spr_NSMBU_mario_arcon_standup", "spr_NSMBU_mario_arcon_standup_pole",
		"spr_NSMBU_mario_arcon_stun", "spr_NSMBU_mario_arcon_swim", "spr_NSMBU_mario_arcon_swim_fall",
		"spr_NSMBU_mario_arcon_swim_float", "spr_NSMBU_mario_arcon_swim_ground", "spr_NSMBU_mario_arcon_swim_hold",
		"spr_NSMBU_mario_arcon_swim_idle", "spr_NSMBU_mario_arcon_swim_walk", "spr_NSMBU_mario_arcon_triple_jump0",
		"spr_NSMBU_mario_arcon_triple_jump1", "spr_NSMBU_mario_arcon_triple_jump2", "spr_NSMBU_mario_arcon_triple_jump3",
		"spr_NSMBU_mario_arcon_walk", "spr_NSMBU_mario_arcon_walkhold", "spr_NSMBU_mario_arcon_walkhome",
		"spr_NSMBU_mario_arcon_walkpipes", "spr_NSMBU_mario_arcon_wallslide_l", "spr_NSMBU_mario_arcon_wallslide_r",
		// Luigi obrero (Súper Martillo)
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
		"spr_NSMBU_mario_penguin_walkpipes", "spr_NSMBU_mario_penguin_wall_slide"]
}
