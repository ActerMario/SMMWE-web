// Yoshi en NSMBU, 3D World y Newer (en 3.5.1 solo está en SMW). Todo lo que hace es lo de SMW: aquí solo se cambia cómo
// se dibuja, con el Yoshi de SMM2 (tools: modelos oficiales, animaciones YB_* y las del jinete a la vez).
// Fotogramas de spr_NSMBU_yoshi(_red/_blue): 0-7 quieto, 8-17 andando, 18-20 saltando, 21 cayendo, 22-27 aleteando,
// 28-31 abriendo la boca, 32-35 soltando, 36 agachado, 37-42 nadando ; +43 con la boca llena.
// Quieto y andando tienen además su animación completa: 100-169 quieto (30 por segundo) y 170-199 andando. En el archivo van
// 200-229 es andando con la boca a medias y 230-259 con la boca abierta (la lengua fuera). Van
// detrás de los otros (yo_fy y yo_fj dicen cuál toca).
// Los del jinete (spr_NSMBU_yj_<personaje>_<traje>) van con los mismos números. El origen son los pies.

function yo_spr(_color)
{
	switch (_color)
	{
		case 1: return spr_NSMBU_yoshi_red
		case 2: return spr_NSMBU_yoshi_blue
	}
	return spr_NSMBU_yoshi
}
function yo_jinete()
{
	var _p = "mario", _f = "big"
	switch (global.jugador)
	{
		case 1: _p = "luigi"; break
		case 2: _p = "toad"; break
		case 3: _p = "toadette"; break
	}
	switch (global.powerup)
	{
		case 0: _f = "small"; break
		case 2: _f = "fire"; break
		case -30: _f = "helice"; break
		case -43: _f = "arcon"; break
		case -38: _f = "penguin"; break
	}
	var _s = -1, _n = "spr_NSMBU_yj_" + _p + "_"
	if (global.estilo_3dw == 1) _s = asset_get_index("s3dw_" + _n + _f)
	if (_s < 0) _s = asset_get_index(_n + _f)
	if (_s < 0) _s = asset_get_index(_n + "big")
	return _s
}
// Dibuja a Yoshi (y a quien lo monta) con los pies en (_x, _y)
function yo_dibujar(_color, _llena, _f, _x, _y, _dir, _a, _jin)
{
	var _bien = ya_mueve(_color, _f)
	yo_ult = [_color, _llena, _f, _x - x, _y - y, _dir, _jin, _bien]   // (para la sombra)
	if (_bien)
	{
		ya_dib(ya_pag(_color), ya_clave(_llena), ya_t, _x, _y, _dir, c_white, _a)
		if (_jin) ya_dib(ya_pag_j(), ya_k, ya_t, _x, _y, _dir, c_white, _a)
	}
	else
	{
		draw_sprite_ext(yo_spr(_color), yo_fy(_f, _llena), _x, _y, _dir, 1, 0, c_white, _a)
		if (_jin) draw_sprite_ext(yo_jinete(), yo_fj(_f), _x, _y, _dir, 1, 0, c_white, _a)
	}
	if (_color == 2 && !(_bien && (ya_k == "Set" || ya_k == "SetWait")))
	{
		var _g = (_f >= 22 && _f <= 27) ? (current_time div 30) : (current_time div 90)
		draw_sprite_ext(spr_NSMBU_wings, _g mod sprite_get_number(spr_NSMBU_wings), _x - 8 * _dir, _y - 40, _dir, 1, 0, c_white, _a)
	}
}
function yo_quieto() { return 100 + (current_time * 3 div 100) mod 70 }
function yo_anda(_v)
{
	global.ya_vel = 100 / _v
	return 170 + (current_time * 3 div _v) mod 30
}
// Fotograma del dibujo de Yoshi y del de su jinete
function yo_fy(_f, _llena)
{
	if (_f >= 200) return _llena ? 256 + (_f - 200) mod 30 : _f + 86
	if (_f >= 100) return _f - 14 + (_llena ? 100 : 0)
	return _f + (_llena ? 43 : 0)
}
function yo_fj(_f) { if (_f >= 200) return 113 + (_f - 200) mod 30; return (_f >= 100) ? _f - 57 : _f }
// ¿De qué color es el Yoshi que se lleva? (tuberías, puertas y meta)
function yo_color_de()
{
	if (instance_exists(obj_yoshi_red)) return 1
	if (instance_exists(obj_yoshi_blue)) return 2
	return 0
}
function yo_llena_de()
{
	if (!instance_exists(obj_yoshi2)) return false
	return obj_yoshi2.mouthholder != noone
}
// (Draw de obj_yoshi2) Yoshi con el personaje encima
function yo_montado()
{
	var _m = obj_mario.id, _f = 0
	if (licking)
	{
		if (instance_exists(obj_tongue)) _f = 31
		else if (alarm[0] > 0) _f = 28 + clamp(5 - alarm[0], 0, 3)
		else _f = 33
		// Si va andando, las patas siguen andando
		if (_m.state == 1) _f = ((_f == 30 || _f == 31) ? 230 : 200) + floor(yo_paso * 3) mod 30
	}
	else if (_m.isduck == 1) _f = 36
	else if (_m.state == 0) _f = yo_quieto()
	else if (_m.state == 1) _f = 170 + floor(yo_paso * 3) mod 30
	else if (_m.isswim == 1) _f = 37 + (current_time div 90) mod 6
	else if (flutter == 1) _f = 22 + (current_time div 40) mod 6
	else if (_m.vspeed < 0) _f = (_m.vspeed < -2.5) ? 18 : ((_m.vspeed < -1.2) ? 19 : 20)
	else _f = 21
	var _x = suave(x) + _m.shake, _y = suave_y(y) + 16
	ya_paso = yo_paso
	ya_aire = (_m.state == 2)
	// Otra brazada: la animación de nadar vuelve a empezar
	if (_m.vspeed < ya_vs - 0.4 && _m.isswim == 1) ya_mv = "brazada"
	ya_vs = _m.vspeed
	yo_dibujar(color, mouthholder != noone, _f, _x, _y, direct, _m.image_alpha, true)
	// (para la estela y la estrella)
	sprite_mario = yo_jinete()
	index_mario = yo_fj(_f)
	x_mario = x + _m.shake
	y_mario = y + 16
	yo_f = _f
	if (instance_exists(obj_invincibility) && global.effect_star == 1)
	{
		shader_set(sha_blendreplace)
		if (yo_ult[7]) ya_dib(ya_pag_j(), ya_k, ya_t, _x, _y, direct, _m.blend_star, obj_invincibility.flashAlpha)
		else draw_sprite_ext(sprite_mario, index_mario, _x, _y, direct, 1, 0, _m.blend_star, obj_invincibility.flashAlpha)
		shader_reset()
	}
}
// Lo que Yoshi lleva en la boca, con el dibujo de este estilo
function yo_boca(_spr)
{
	if (global.apariencia != 3) return _spr
	switch (_spr)
	{
		case spr_shell: return spr_NSMBU_shell
		case spr_shell_red: return spr_NSMBU_shell_red
		case spr_spiny_dead: return spr_NSMBU_spiny_dead
		case spr_shell_buzzy: return spr_NSMBU_shell_buzzy
		case spr_podoboo: return spr_NSMBU_podoboo
	}
	return _spr
}

// ---------- Multijugador: cada Yoshi con su jinete ----------
// (en un Mario) el Yoshi que lleva; sin multijugador, el que haya
function yo_mio() {
	if (!global.mj_activo) return obj_yoshi2
	var _yo = id, _r = noone
	with (obj_yoshi2) if (mj_fijo == _yo) _r = id
	return _r
}
// (en obj_yoshi2) ¿Le falta su jinete? Si ha cambiado de objeto (tubería, nivel) se busca; si ha muerto, Yoshi desaparece
function yo_sin_jinete(_quitar = true) {
	if (!global.mj_activo || mj_fijo == noone || !instance_exists(obj_mario)) return false
	if (instance_exists(mj_fijo))
	{
		if (variable_instance_exists(mj_fijo, "mj_j")) mj_n = mj_fijo.mj_j
		return false
	}
	if (!variable_instance_exists(id, "mj_n")) return false
	var _m = noone, _n = mj_n
	with (obj_mario) if (variable_instance_exists(id, "mj_j") && mj_j == _n) _m = id
	var _ll = 0
	if (_m != noone) _ll = (global.mj_dueno == _m) ? global.yoshi : _m.mj_yoshi
	if (_ll > 0)
	{
		mj_fijo = _m
		return false
	}
	if (_quitar && !instance_exists(obj_mario_transform2) && instance_exists(obj_mj_control) && (_m != noone || obj_mj_control.resp_t[_n] > 0)) instance_destroy()
	return true
}

// ---------- Sombra (obj_sombras) ----------
// Yoshi tiene el origen descentrado y se voltea con direct; el personaje de encima también hace sombra
function yo_sombra() {
	var _o = object_index
	if (_o == obj_tongue)
	{
		yo_lengua(3, 3, c_black, 0.4 * image_alpha, true)
		if (hunger) draw_sprite_ext(foodsprite, foodindex, x + 6 + 3 * yo.direct - foodoffset, yo_lengua_y() - 1, direct_sprite, 1, 0, c_black, 0.4)
		return true
	}
	var _mon = (_o == obj_yoshi2 || object_is_ancestor(_o, obj_yoshi2))
	if (!_mon && _o != obj_yoshi_abandon && _o != obj_yoshi_runaway && !object_is_ancestor(_o, obj_yoshi_runaway)) return false
	if (_mon && global.mj_activo && mj_fijo != noone) mj_cual()   // (personaje y power-up de su jugador)
	var _x = suave(x) + 3, _y = suave_y(y) + 3, _a = 0.4 * image_alpha
	if (global.apariencia == 3)
	{
		if (!variable_instance_exists(id, "yo_ult") || !is_array(yo_ult)) return true
		var _u = yo_ult
		if (_u[7])
		{
			ya_dib(ya_pag(_u[0]), ya_clave(_u[1]), ya_t, _x + round(_u[3]), _y + 16, _u[5], c_black, _a)
			if (_u[6]) ya_dib(ya_pag_j(), ya_k, ya_t, _x + round(_u[3]), _y + 16, _u[5], c_black, _a)
			return true
		}
		draw_sprite_ext(yo_spr(_u[0]), yo_fy(_u[2], _u[1]), _x + round(_u[3]), _y + 16, _u[5], 1, 0, c_black, _a)
		if (_u[6]) draw_sprite_ext(yo_jinete(), yo_fj(_u[2]), _x + round(_u[3]), _y + 16, _u[5], 1, 0, c_black, _a)
		return true
	}
	draw_sprite_ext(sprite_index, image_index, _x, _y, direct, 1, 0, c_black, _a)
	if (_mon && sprite_exists(sprite_mario)) draw_sprite_ext(sprite_mario, index_mario, _x, _y - f, direct, 1, 0, c_black, _a)
	return true
}

// ---------- Las animaciones oficiales enteras, a 60 (como en scr_anim3d) ----------
// Páginas aparte (datafiles/a3_y<color>, a3_j<personaje>_<traje> y a3_k… en 3D World, hechas con ya3.py). Mientras llegan
// se ven los sprites. Yoshi y su jinete comparten animación y fotograma: ya_k, ya_t.
// Cada estilo tiene su Yoshi: NSMBU el de SMM2 (y…), NSMBW el de Wii (wy…, con sus jinetes w…) y 3D World el de
// Super Mario Galaxy 2 (gy…, con sus jinetes k…). Los hace ya4.py
function ya_pag(_color) {
	var _n = "ygreen"
	if (_color == 1) _n = "yred"
	else if (_color == 2) _n = "yblue"
	if (global.estilo_3dw == 1) _n = "g" + _n
	else if (global.estilo_3dw == 2) _n = "w" + _n
	return a3_pagina(_n)
}
function ya_pag_j() {
	if (global.estilo_3dw == 2 && global.jugador != 3 && global.powerup != -43)
	{
		var _p = "wmario_", _f = "big"
		if (global.jugador == 1) _p = "wluigi_"
		else if (global.jugador == 2) _p = "wtoad_"
		switch (global.powerup)
		{
			case 0: _f = "small"; break
			case 2: _f = "fire"; break
			case -30: _f = "helice"; break
			case -38: _f = "penguin"; break
		}
		return a3_pagina(_p + _f)
	}
	var _n = sprite_get_name(yo_jinete()), _i = string_pos("spr_NSMBU_yj_", _n)
	return a3_pagina(((_i > 1) ? "k" : "j") + string_delete(_n, 1, _i + 12))
}
function ya_clave(_llena) {
	if (_llena && string_copy(ya_k, 1, 3) != "Eat" && ya_k != "RunOpen" && ya_k != "Set" && ya_k != "SetWait") return ya_k + "_l"
	return ya_k
}
function ya_ini() {
	if (variable_instance_exists(id, "ya_k")) exit
	ya_k = "Wait"; ya_sig = "Wait"; ya_t = 0; ya_mv = ""; ya_u = global.a3_reloj;
	if (!variable_instance_exists(id, "ya_paso")) ya_paso = -1
	if (!variable_instance_exists(id, "ya_aire")) ya_aire = false
	if (!variable_instance_exists(id, "ya_nace")) ya_nace = 0
}
// La que sigue a cada una cuando acaba ("" = se queda en el último fotograma)
function ya_tras(_k) {
	switch (_k)
	{
		case "Jump": case "JumpFall": case "FlutFall": case "SFall": case "Eat": case "Swim": return ""
		case "SJump": return "SFall"
		case "StoopIn": case "SLand": return "Stoop"
		case "Set": return "SetWait"
		case "Run": case "RunOpen": case "Flut": case "Stoop": return _k
	}
	return "Wait"
}
function ya_pon(_k, _t) {
	ya_k = _k
	ya_t = _t
	ya_sig = ya_tras(_k)
}
// Qué hace, según el número de dibujo de los sprites
function ya_mov(_f) {
	if (ya_nace == 1) return "Nace"
	if (_f >= 230) return "RunOpen"
	if (_f >= 170) return "Run"
	if (_f >= 100 || _f < 8) return "Wait"
	if (_f < 18) return "Run"
	if (_f < 21) return "Jump"
	if (_f == 21) return "Fall"
	if (_f < 28) return "Flut"
	if (_f < 32) return "Eat"
	if (_f < 36) return "EatOut"
	if (_f == 36) return ya_aire ? "SJump" : "Stoop"
	return "Swim"
}
// (una vez por paso) false = aún no han llegado los dibujos
function ya_mueve(_color, _f) {
	a3_ini()
	ya_ini()
	var _p = ya_pag(_color), _j = ya_pag_j(), _d = global.a3_reloj
	if (_p.mal || _j.mal || !a3_lista(_p) || !a3_lista(_j))
	{
		if (ya_nace == 1 && _d - ya_u > 20) ya_nace = 0
		return false
	}
	var _mv = ya_mov(_f)
	if (ya_u == _d && ya_mv == _mv) return true
	var _dt = min(4, _d - ya_u), _an = ya_mv
	ya_u = _d
	if (_mv != _an)
	{
		ya_mv = _mv
		switch (_mv)
		{
			case "Nace": ya_pon("Set", 0); break
			case "Wait":
				if (_an == "Stoop") ya_pon("StoopOut", 0)
				else if (_an == "Jump" || _an == "Fall" || _an == "Flut" || _an == "SJump") ya_pon("Land", 0)
				else if (_an == "Run") ya_pon("RunStop", 0)
				else if (_an == "" && ya_paso >= 0) ya_pon("RideOn", 0)
				else if (_an == "EatOut" || _an == "Nace") ya_mv = _mv   // acaba la que está haciendo
				else ya_pon("Wait", 0)
				break
			case "Fall":
				if (_an == "Jump" && ya_k == "Jump") ya_sig = "JumpFall"
				else if (_an == "Flut") ya_pon("FlutFall", 0)
				else ya_pon("JumpFall", 0)
				break
			case "EatOut":
				if (_an == "Eat" || _an == "RunOpen") ya_pon("EatOk", 6)
				else ya_pon("EatOut", 6)
				break
			case "Stoop": ya_pon((_an == "SJump") ? "SLand" : "StoopIn", 0); break
			default: ya_pon(_mv, 0)
		}
	}
	else
	{
		var _v = 1
		if (ya_k == "Eat") _v = 2.2
		else if (ya_k == "Run" && ya_paso < 0) _v = global.ya_vel
		ya_t += _dt * _v
	}
	if ((ya_k == "Run" || ya_k == "RunOpen") && ya_paso >= 0) ya_t = (ya_paso * 6) mod 60
	repeat (3)
	{
		if (!ds_map_exists(_p.an, ya_k)) ya_pon("Wait", 0)
		var _q = ds_map_find_value(_p.an, ya_k), _n = _q[1]
		if (ya_t < _n) break
		if (ya_sig == "") ya_t = _n - 0.01
		else ya_pon(ya_sig, ya_t - _n)
	}
	if (ya_nace == 1 && ya_k == "Wait") ya_nace = 0
	return true
}
function ya_dib(_p, _k, _t, _x, _y, _xs, _col, _a) {
	// (el jinete no tiene "andar con la boca abierta": va como andando)
	if (!_p.mal && _k == "RunOpen" && !ds_map_exists(_p.an, _k)) _k = "Run"
	if (_p.mal || !ds_map_exists(_p.an, _k)) exit
	var _an = ds_map_find_value(_p.an, _k)
	var _o = _p.base + (_an[0] + clamp(floor(_t), 0, _an[1] - 1)) * 14, _b = _p.dat
	var _pg = buffer_peek(_b, _o, buffer_u16), _sx = buffer_peek(_b, _o + 2, buffer_u16), _sy = buffer_peek(_b, _o + 4, buffer_u16)
	var _w = buffer_peek(_b, _o + 6, buffer_u16), _h = buffer_peek(_b, _o + 8, buffer_u16)
	var _dx = buffer_peek(_b, _o + 10, buffer_s16) * 0.5 * _xs, _dy = buffer_peek(_b, _o + 12, buffer_s16) * 0.5
	if (global.hd) draw_sprite_general(_p.hd[_pg], 0, _sx, _sy, _w, _h, _x + _dx, _y + _dy, _xs * 0.5, 0.5, 0, _col, _col, _col, _col, _a)
	else draw_sprite_general(_p.sd[_pg], 0, _sx div 2, _sy div 2, _w div 2, _h div 2, _x + _dx, _y + _dy, _xs, 1, 0, _col, _col, _col, _col, _a)
}
// Sale del huevo: Yoshi ya es el de siempre (se cae, se puede montar), con la animación oficial de nacer
function yo_nace(_color) {
	with (instance_create(x - 1, y + 16, obj_yoshi_abandon))
	{
		color = _color
		if (_color == 1) sprite_index = spr_yoshi_wait_red
		else if (_color == 2) sprite_index = spr_yoshi_wait_blue
		ya_nace = 1
	}
}
// ¿Está en el aire del salto con el que sale del huevo? (aún no se puede montar)
function yo_naciendo() {
	if (!variable_instance_exists(id, "ya_k")) return false
	return ya_nace == 1 && ya_k == "Set" && ya_t < 34
}

// ---------- La lengua (obj_tongue) ----------
// Dónde nace: el centro de la boca, medido en los dibujos de Yoshi (distancia al centro y altura desde los pies). El primer
// punto es parado o en el aire; los otros 20, andando con la boca abierta (uno cada 3 fotogramas). El segundo es el de 3D World
global.yo_bocas = [[8.5,-18.5,8,-22.5,7.5,-22,7,-21.5,6.5,-21.5,6.5,-21.5,6,-22,6,-22.5,6,-22.5,6,-23,6,-22.5,6.5,-22.5,6,-22,6.5,-22,6.5,-21.5,6.5,-21.5,7,-22,7,-22,7.5,-22.5,7.5,-22.5,8,-22.5],
	[6,-17.5,6,-20.5,5.5,-20,5,-20,4.5,-19.5,4,-20,4,-20,4,-20.5,4,-21,4,-21,4,-21,4,-21,4,-20.5,4,-20,4,-19.5,4.5,-19.5,5,-20,5,-20,5.5,-20.5,5.5,-20.5,6,-20.5]]
function yo_boca_xy() {
	var _g = (global.estilo_3dw == 1) ? 1 : 0, _i = 0
	if (instance_exists(obj_mario) && obj_mario.isduck == 1) return [_g ? 10 : 12, _g ? -12 : -11]
	if (variable_instance_exists(id, "ya_k") && ya_k == "RunOpen") _i = 1 + (floor(ya_t / 3) mod 20)
	else if (yo_f >= 200) _i = 1 + ((yo_f - 200) mod 30) * 2 div 3
	var _l = global.yo_bocas[_g]
	return [_l[_i * 2], _l[_i * 2 + 1]]
}
// (en obj_tongue) La lengua entera; también la usa su sombra
function yo_lengua(_mx, _my, _col, _a, _som) {
	if (!instance_exists(yo)) exit
	var _d = yo.direct
	if (global.apariencia != 3)
	{
		var _p = x + 3 - 3 * _d + _mx, _b0 = tongue1x + 3 - 3 * _d + _mx, _l = abs(_p - _b0)
		if (_l > 0) draw_sprite_ext(spr_tongue, 1, _b0, y + _my, _d * _l / 8, 1, 0, _col, _a)
		draw_sprite_ext(spr_tongue, 0, _p, y + _my, _d, 1, 0, _col, _a)
		exit
	}
	var _b, _ox = 0, _oy = 0, _h = 0
	with (yo)
	{
		_b = yo_boca_xy()
		if (variable_instance_exists(id, "yo_ult") && is_array(yo_ult)) { _ox = yo_ult[3]; _oy = yo_ult[4] - 16 }
	}
	// Nace dentro de la boca (abierta) y se ve por encima de Yoshi; agachado la tiene cerrada: sale por debajo del morro
	var _ag = (instance_exists(obj_mario) && obj_mario.isduck == 1)
	if (!_som) depth = yo.depth + (_ag ? 1 : -1)
	if (_som) _h = 5   // la sombra empieza fuera de la cabeza, que ya hace la suya
	var _yl = yo.y + 16 + _oy + _b[1] - 4 + _my, _xa = yo.x + _ox + (_b[0] + _h) * _d + _mx
	var _xb = x + _ox + 3 - 3 * _d + _mx, _la = (_xb - _xa) * _d
	if (_la > 0) draw_sprite_ext(spr_NSMBU_yoshi_tongue, 1, _xa, _yl, _d * _la / 8, 1, 0, _col, _a)
	if (_la > -6) draw_sprite_ext(spr_NSMBU_yoshi_tongue, 0, _xb, _yl, _d, 1, 0, _col, _a)
}
// (en obj_tongue) Altura a la que va lo que trae pegado en la punta
function yo_lengua_y() {
	if (global.apariencia != 3 || !instance_exists(yo)) return y
	var _b
	with (yo) _b = yo_boca_xy()
	return yo.y + 16 + _b[1] - 4
}
