// Tuberías con enemigos dentro (como en SMM2): en el editor se arrastra un enemigo (o un objeto)
// encima de una tubería y, al soltarlo, se mete dentro. Al jugar, la tubería lo va soltando cada
// cierto tiempo (como mucho 3 a la vez) mientras su salida no esté tapada.

#macro TUB_CADA 150      // pasos entre uno y otro
#macro TUB_PRIMERO 60    // pasos hasta el primero
#macro TUB_MAX 3         // cuántos puede haber fuera a la vez
#macro TUB_SALIR 24      // pasos que tarda en salir

// Qué objeto del juego sale de cada uno del editor, y su desplazamiento (como en scr_edit_to_play)
function tuberia_juego(_res) {
	switch (_res)
	{
		case "obj_goomba_res": return [obj_galoomba, 8, 0]
		case "obj_goomba_b_res": return [obj_galoomba_b, 8, 0]
		case "obj_goombrat_res": return [obj_galoomba2, 8, 0]
		case "obj_goombrat_b_res": return [obj_galoomba2_b, 8, 0]
		case "obj_waddlewing_res": return [obj_waddlewing, 8, 0]
		case "obj_koopa_res": return [obj_koopa, 8, 0]
		case "obj_koopa_b_res": return [obj_koopa_b, 16, 16]
		case "obj_koopa_red_res": return [obj_koopa_red, 8, 0]
		case "obj_koopa_red_b_res": return [obj_koopa_red_b, 16, 16]
		case "obj_buzzybeetle_res": return [obj_buzzybeetle, 8, 0]
		case "obj_buzzybeetle_b_res": return [obj_buzzybeetle_b, 16, 16]
		case "obj_spiny_res": return [obj_spiny, 8, 0]
		case "obj_bobomb_res": return [obj_bobomb, 8, 0]
		case "obj_bobomb_ready_res": return [obj_bobomb_ready, 8, 0]
		case "obj_bonybeetle_res": return [obj_bonybeetle, 8, 0]
		case "obj_bonybeetle_b_res": return [obj_bonybeetle_b, 16, 16]
		case "obj_drybones_res": return [obj_drybones, 8, 0]
		case "obj_monty_res": return [obj_monty_chase, 8, 0]
		case "obj_cheepcheep_res": return [obj_cheepcheep, 8, 0]
		case "obj_cheepcheep2_res": return [obj_cheepcheep2, 8, 0]
		case "obj_hammerbro_res": return [obj_hammerbro, 8, 0]
		case "obj_boomerangbro_res": return [obj_boomerangbro, 8, 0]
		case "obj_firebro_res": return [obj_firebro, 8, 0]
		case "obj_icebro_res": return [obj_icebro, 8, 0]
		case "obj_sledgebro_res": return [obj_sledgebro, 8, 0]
		case "obj_blooper_res": return [obj_blooper, 8, 0]
		case "obj_rocangrejo_res": return [obj_rocangrejo, 8, 0]
		case "obj_floruga_res": return [obj_floruga, 8, 0]
		case "obj_mechakoopa_res": return [obj_mechakoopa, 8, 0]
		case "obj_spike_res": return [obj_spike, 8, 0]
		case "obj_shell_drybones_res": return [obj_shell_drybones, 8, 0]
		case "obj_buzzy_shell_res": return [obj_shell_empty, 8, 0]
		case "obj_spiny_shell_res": return [obj_spiny_empty, 8, 0]
		case "obj_mushroom_res": return [obj_mushroom, 0, 0]
		case "obj_SMB2_mushroom_res": return [obj_SMB2_mushroom, 0, 0]
		case "obj_1up_res": return [obj_1up, 0, 0]
		case "obj_star_res": return [obj_star, 0, 0]
		case "obj_coin_res": return [obj_coin, 0, 0]
		case "obj_key_res": return [obj_key, 0, 0]
		case "obj_spring_res": return [obj_spring, 0, 0]
		case "obj_pswitch_res": return [obj_pswitch, 0, 0]
	}
	return undefined
}

// Casilla (16x16) por la que sale y hacia dónde: [x, y, dx, dy] (en el contexto de la tubería; vale
// para la del editor y la del juego)
function tuberia_salida() {
	switch (direct_t)
	{
		case 1: return [x + 32 + size * 16, y + 16, 1, 0]
		case 2: return [x + 8, y + 32 + size * 16, 0, 1]
		case 3: return [x - 16, y + 16, -1, 0]
	}
	return [x + 8, y - 16, 0, -1]
}

// Editor, al soltar un objeto (obj_parent_resource Alarm 0): si está encima de una tubería normal y
// puede ir dentro, se mete. Devuelve true si se ha metido (y ya no existe)
function tuberia_meter() {
	if (object_index == obj_tuberia_res || is_undefined(tuberia_juego(object_get_name(object_index)))) return false
	var _t = collision_rectangle(x + 4, y + 4, x + 11, y + 11, obj_tuberia_res, false, true)
	if (_t == noone || _t.warp != 0 || _t.plant != 0) return false
	_t.enemigo = object_get_name(object_index)
	audio_stop_sound(scr_snd_pipes()); audio_play_sound(scr_snd_pipes(), 0, false)
	with (instance_create(_t.x - 8, _t.y - 8, obj_smoke))
	{
		sprite_index = spr_effect_transform
		image_speed = 0.3
	}
	instance_destroy()
	return true
}

// Editor (obj_tuberia_res Draw): lo que lleva dentro, asomando por la salida
function tuberia_dibujar_editor() {
	if (enemigo == "") exit
	var _o = asset_get_index(enemigo)
	if (_o < 0) exit
	var _s = object_get_sprite(_o)
	if (_s < 0) exit
	var _p = tuberia_salida()
	var _dx = x_draw - x, _dy = y_draw - y
	var _cx = _p[0] + 8 + _dx, _cy = _p[1] + 8 + _dy
	// Los objetos del editor tienen un fotograma por estilo (SMB, SMB3, SMW, NSMBU)
	var _f = (sprite_get_number(_s) > global.apariencia) ? global.apariencia : 0
	draw_sprite_ext(_s, _f, _cx - sprite_get_width(_s) / 2 + sprite_get_xoffset(_s), _cy - sprite_get_height(_s) / 2 + sprite_get_yoffset(_s), 1, 1, 0, c_white, 0.75 * m_alpha)
}

// Juego (obj_tuberia Step): va soltando lo que lleva dentro
function tuberia_paso() {
	if (enemigo == "") exit
	var _j = tuberia_juego(enemigo)
	if (is_undefined(_j)) exit
	// Saliendo
	if (sale >= 0)
	{
		sale++
		if (sale >= TUB_SALIR)
		{
			sale = -1
			var _p = tuberia_salida()
			var _i = instance_create(_p[0] + _j[1], _p[1] + _j[2], _j[0])
			// Sale mirando hacia el jugador (por una tubería de lado, hacia fuera)
			if (variable_instance_exists(_i, "direct")) _i.direct = tub_dir
			array_push(fuera, _i)
		}
		exit
	}
	// Solo cuando hay un jugador cerca (en red cuenta cualquiera: así va igual en todos)
	var _cerca = false, _tx = x
	with (obj_mario) if (abs(x - _tx) < 320) { _cerca = true; break }
	if (!_cerca) exit
	tub_t++
	if (tub_t < ((tub_primero) ? TUB_PRIMERO : TUB_CADA)) exit
	// Cuántos de los suyos siguen por ahí
	for (var i = array_length(fuera) - 1; i >= 0; i--) if (!instance_exists(fuera[i])) array_delete(fuera, i, 1)
	if (array_length(fuera) >= TUB_MAX) exit
	// Salida tapada (un bloque, o algo parado delante): espera
	var _p = tuberia_salida()
	var _x1 = _p[0] + 1, _y1 = _p[1] + 1, _x2 = _p[0] + 14, _y2 = _p[1] + 14
	if (collision_rectangle(_x1, _y1, _x2, _y2, obj_solid, false, true) || collision_rectangle(_x1, _y1, _x2, _y2, obj_physicssolid, false, true)
		|| collision_rectangle(_x1, _y1, _x2, _y2, obj_enemyparent, false, true)) exit
	tub_t = 0
	tub_primero = false
	sale = 0
	// El sprite del que sale es el que elige el propio enemigo según el estilo: se crea uno un
	// momento para verlo y se quita sin su evento de destrucción
	if (tub_spr < 0)
	{
		var _tmp = instance_create(-1000, -1000, _j[0])
		tub_spr = _tmp.sprite_index
		instance_destroy(_tmp, false)
	}
	// Hacia dónde mirará: el jugador más cercano (igual en todos los navegadores en red)
	if (_p[2] != 0) tub_dir = _p[2]
	else
	{
		var _sx = _p[0] + 8, _mejor = 100000
		tub_dir = -1
		with (obj_mario) if (abs(x - _sx) < _mejor) { _mejor = abs(x - _sx); other.tub_dir = (x > _sx) ? 1 : -1 }
	}
}

// Juego (obj_tuberia Draw, antes de la tubería, para que esta lo tape): el que está saliendo
function tuberia_dibujar_juego() {
	if (enemigo == "" || sale < 0) exit
	var _j = tuberia_juego(enemigo)
	if (is_undefined(_j)) exit
	var _s = tub_spr
	if (_s < 0) exit
	var _p = tuberia_salida()
	var _f = 16 * (1 - sale / TUB_SALIR)
	var _esc = tub_dir
	draw_sprite_ext(_s, 0, _p[0] + _j[1] - _p[2] * _f, _p[1] + _j[2] - _p[3] * _f, _esc, 1, 0, c_white, 1)
}
