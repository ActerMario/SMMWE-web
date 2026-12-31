// Ideas de CapitainTOD para 3D World, con los modelos y sonidos de SMM2: salto largo, Goombas que
// persiguen, Skipsqueak y Warp Box. Las animaciones y lo que duran son las de SMM2; las distancias y
// las velocidades, a ojo.

// ---------- Salto largo ----------

// (en obj_marioU, justo al saltar) corriendo y agachado: salto bajo y muy largo
#macro LARGO_MIN 1.6
function salto_largo() {
	if (!a3_estilo() || isduck != 1 || abs(hspeed) < LARGO_MIN || holding != 0 || global.yoshi != 0 || isswim != 0 || inclown != 0) exit
	if (variable_instance_exists(id, "gato_modo") && (gato_modo != 0 || gato_pared != 0)) exit
	// Agachado en un hueco bajo no hay sitio para ponerse de pie
	if (collision_rectangle(bbox_left, bbox_top - 6, bbox_right, bbox_top, obj_solid, true, false)) exit
	largo = 1
	largo_dir = sign(hspeed)
	direct = largo_dir
	isduck = 0
	triple_jump = 0
	vspeed = (e2_lento()) ? -2.6 : -3.4
	largo_v = vspeed
	hspeed = 3.6 * largo_dir
	disablecontrols = 3
	snd3dw_stop(scr_jump())
	snd3dw_play(snd_g3_largo, 0, false)
	snd3dw_play(choose(snd_g3v_largo1, snd_g3v_largo2, snd_g3v_largo3), 0, false)
}
function salto_largo_fin() {
	largo = 0
	if (disablecontrols == 3) disablecontrols = 0
}
// (en el Step de obj_marioU, después de moverse) no se puede dar la vuelta, solo alargarlo o frenarlo un poco
function salto_largo_paso() {
	if (largo == 0) exit
	largo++
	if (state != 2 || isswim != 0 || global.yoshi != 0 || inclown != 0 || holding != 0 || stuntime > 0 || groundpount != 0 || largo > 400) { salto_largo_fin(); exit }
	// Ha pisado a un enemigo o lo ha lanzado un trampolín: sigue como un salto normal
	if (vspeed < largo_v - 0.4) { salto_largo_fin(); exit }
	largo_v = vspeed
	disablecontrols = 3
	// Contra una pared: rebota un poco y cae
	var _px = (largo_dir > 0) ? bbox_right + 2 : bbox_left - 2
	if (collision_line(_px, bbox_top + 5, _px, bbox_bottom - 5, obj_solid, true, false) || collision_line(_px, bbox_top + 5, _px, bbox_bottom - 5, obj_physicssolid, true, false))
	{
		salto_largo_fin()
		hspeed = -1.2 * largo_dir
		exit
	}
	var _v = 3.3
	if (mj_k((largo_dir > 0) ? global.derecha : global.izquierda)) _v = 3.9
	else if (mj_k((largo_dir > 0) ? global.izquierda : global.derecha)) _v = 2.4
	hspeed = e2_acerca(abs(hspeed), _v, 0.1) * largo_dir
	direct = largo_dir
}

// ---------- Goombas que persiguen ----------

// (al final del Step de los Goombas) si te ven cerca dan un brinco y corren detrás de ti
function goomba_caza() {
	if (!arbol_3dw()) exit
	if (object_index != obj_galoomba && object_index != obj_galoomba_b) exit
	if (!variable_instance_exists(id, "caza")) { caza = 0; caza_t = 0; caza_esp = 0 }
	if (wings != 0 || paracaidas != 0 || swimming != 0 || apilar != 0) { caza = 0; exit }
	var _m = instance_nearest(x, y, obj_mario), _dx = 9999, _dy = 9999, _g = (object_index == obj_galoomba_b) ? 2 : 1
	if (_m != noone && _m.visible)
	{
		_dx = _m.x - x
		_dy = abs((_m.bbox_top + _m.bbox_bottom) / 2 - (bbox_top + bbox_bottom) / 2)
	}
	if (caza_esp > 0) caza_esp--
	caza_t++
	switch (caza)
	{
		case 0:
			// A cuatro bloques y mirando hacia ti
			if (caza_esp == 0 && gravity == 0 && abs(_dx) < 64 + 8 * _g && _dy < 32 * _g && (_dx * direct > 0))
			{
				caza = 1
				caza_t = 0
				snd3dw_play(snd_g3_goomba_ve, 0, false)
			}
			break
		case 1:
			hspeed = 0
			if (abs(_dx) > 2 && abs(_dx) < 999) direct = sign(_dx)
			if (caza_t >= 44) { caza = 2; caza_t = 0; hspeed = 0.6 * direct }
			break
		case 2:
			// Corre; al pasarte de largo tarda en dar la vuelta
			var _d = direct
			if (abs(_dx) < 999 && abs(_dx) > 12) _d = sign(_dx)
			if (hspeed == 0) hspeed = 0.1 * direct
			hspeed = clamp(hspeed + 0.04 * _d, -1.1, 1.1)
			if (caza_t mod 10 == 0 && gravity == 0 && x > vista_x() - 16 && x < vista_der() + 16) snd3dw_play(snd_g3_goomba_pie, 0, false)
			if (caza_t > 60 && (abs(_dx) > 144 || _dy > 80)) { caza = 3; caza_t = 0 }
			break
		case 3:
			hspeed = 0
			if (caza_t >= 24) { caza = 0; caza_t = 0; caza_esp = 40; hspeed = 0.5 * direct }
			break
	}
}
// Dibujo del Goomba (en su Draw): el de siempre, o el de SMM2 al verte, corriendo y al cansarse
function goomba_dibujar() {
	if (arbol_3dw() && variable_instance_exists(id, "caza") && caza > 0)
	{
		var _i = 0
		if (caza == 1) _i = min(21, caza_t div 2)
		else if (caza == 2) _i = 22 + ((caza_t div 2) mod 10)
		else _i = 32 + min(11, caza_t div 2)
		var _g = (object_index == obj_galoomba_b)
		draw_sprite_ext(_g ? spr_3dw_goomba_corre_b : spr_3dw_goomba_corre, _i, suave(x), bbox_bottom + 1, direct, 1, image_angle, c_white, 1)
	}
	else draw_sprite_ext(sprite_index, image_index, suave(x), y, direct, image_yscale, image_angle, c_white, 1)
}

// ---------- Skipsqueak ----------
//   elem del recurso: +1 con pinchos, +10 grande
//   Espera en su sitio mirándote; cuando saltas cerca, salta él también. Si lo empujan, vuelve corriendo
#macro SK_QUIETO 0
#macro SK_AVISA 1
#macro SK_SALTA 2
#macro SK_CAE 3
#macro SK_VUELVE 4
#macro SK_CANSADO 5
// spr_pyonchu: 0 quieto (44), 44 corre (54), 98 avisa (6), 104 salta (7), 111 cae (5), 116 cansado (23), 139 aplastado

function sk_sprite(_p) { return _p ? spr_pyonchu_hari : spr_pyonchu }
function sk_crear() {
	wings = 0
	paracaidas = 0
	e2_base(0)
	hardness = 0
	stomp = 0
	direct = -1
	pinchos = 0
	vs = 0
	hs = 0
	antes = 1
	veces = 0
	hori = 0
}
function sk_estado(_e) { est = _e; te = 0 }
function sk_suelo(_y) {
	// (las plataformas que se atraviesan, solo si se llega desde arriba)
	var _w = 5 * esc
	for (var _i = -1; _i <= 1; _i++)
	{
		var _px = x + _i * _w
		if (e2_solido(_px, _y)) return true
		if (collision_point(floor(_px), floor(_y), obj_solidtop, true, true) != noone && collision_point(floor(_px), floor(_y) - 1, obj_solidtop, true, true) == noone) return true
	}
	return false
}
function sk_paso() {
	if (est == -1)
	{
		x0 = x
		stomp = pinchos
		if (pinchos) hardness = 0
		sk_estado(SK_CAE)
	}
	if (y > room_height + 32) { instance_destroy(); exit }
	if (e2_lava(sk_sprite(pinchos), 104)) exit
	var _h = 16 * esc, _k = e2_lento() ? 0.5 : 1, _m = instance_nearest(x, y, obj_mario), _salta = false
	te++
	if (_m != noone)
	{
		// ¿Acaba de saltar? (cerca: hasta siete bloques)
		var _aire = (_m.state == 2 && _m.vspeed < -1)
		_salta = (_aire && antes == 0 && abs(_m.x - x) < 112 && abs(_m.y + 24 - y - _h / 2) < 96)
		antes = _aire ? 1 : 0
		if (est == SK_QUIETO && abs(_m.x - x) > 4) direct = sign(_m.x - x)
	}
	// Un trampolín o un golpe
	if (vspeed != 0) { vs = vspeed; vspeed = 0; if (vs < 0) sk_estado(SK_SALTA) }
	if (hspeed != 0) { hs = hspeed; hspeed = 0 }
	var _en = (vs >= 0 && sk_suelo(floor(y + _h)))
	switch (est)
	{
		case SK_QUIETO:
			hs = 0
			if (_salta && _en) { sk_estado(SK_AVISA); break }
			if (!_en) { sk_estado(SK_CAE); break }
			if (abs(x - x0) > 6 && te > 30) { sk_estado(SK_VUELVE); veces = 0 }
			break
		case SK_AVISA:
			hs = 0
			if (te >= 10)
			{
				sk_estado(SK_SALTA)
				vs = ((wings == 1) ? -5.2 : -4.4) * ((_k < 1) ? 0.6 : 1)
				snd3dw_play(snd_g3_sk_salta, 0, false)
				_en = false
			}
			break
		case SK_SALTA:
			if (vs >= 0) sk_estado(SK_CAE)
			break
		case SK_CAE:
			if (_en)
			{
				if (te > 4) snd3dw_play(snd_g3_sk_suelo, 0, false)
				sk_estado((abs(x - x0) > 6) ? SK_VUELVE : SK_QUIETO)
			}
			break
		case SK_VUELVE:
			direct = (x0 > x) ? 1 : -1
			hs = 1.1 * _k * direct
			if (!_en) break
			if (te mod 12 == 1) snd3dw_play(snd_g3_sk_pie, 0, false)
			if (abs(x - x0) <= 2) { x = x0; hs = 0; sk_estado(SK_QUIETO); break }
			if (sk_pared(direct))
			{
				// Hasta tres saltos para pasar; si no puede, se rinde y se queda ahí
				if (veces >= 3) { sk_estado(SK_CANSADO); hs = 0 }
				else { veces++; vs = -4.4 * ((_k < 1) ? 0.6 : 1); hori = 1; _en = false; snd3dw_play(snd_g3_sk_salta, 0, false) }
			}
			break
		case SK_CANSADO:
			hs = 0
			if (te >= 69) { x0 = x; sk_estado(SK_QUIETO) }
			break
	}
	// Moverse
	if (hs != 0)
	{
		if (sk_pared(sign(hs))) { if (est != SK_VUELVE) hs = 0 }
		else x += hs
	}
	if (_en) { if (vs > 0) vs = 0 }
	else
	{
		vs = min(vs + 0.2 * _k * _k, (paracaidas == 1) ? 0.6 : 4 * _k)
		if (vs < 0)
		{
			if (e2_solido(x, y + vs - 1)) vs = 0
			else y += vs
		}
		else
		{
			var _p = floor(y + _h), _n = ceil(vs) + 1, _ok = false
			for (var _i = 0; _i <= _n; _i++)
				if (sk_suelo(_p + _i)) { y = _p + _i - _h; vs = 0; _ok = true; paracaidas = 0; break }
			if (!_ok) y += vs
		}
	}
	if (wings == 1) wings_anim += 0.5
}
function sk_pared(_d) {
	var _px = x + _d * (7 * esc + 1)
	return e2_solido(_px, y + 4 * esc) || e2_solido(_px, y + 13 * esc)
}
function sk_img() {
	switch (est)
	{
		case SK_AVISA: return 98 + min(5, te div 2)
		case SK_SALTA: return 104 + ((te div 3) mod 7)
		case SK_CAE: return (te < 4) ? 104 : 111 + min(4, te div 5)
		case SK_VUELVE: return 44 + ((te div 2) mod 54)
		case SK_CANSADO: return 116 + min(22, te div 3)
	}
	return (te div 3) mod 44
}
// Lo pisan (sin pinchos)
function sk_pisado() {
	if (wings == 1) { wings = 0; with (instance_create(x + 9 * direct, y + 8, obj_wings_dead)) direct = other.direct; exit }
	snd3dw_play(snd_g3_sk_pisa, 0, false)
	with (instance_create(x, y + 16 * esc, obj_stomped))
	{
		sprite_index = spr_pyonchu_pisado
		direct = other.direct * other.esc
		direct2 = other.esc
	}
	instance_destroy()
}
function sk_dibujar() {
	draw_sprite_ext(sk_sprite(pinchos), sk_img(), suave(x), y + 16 * esc, direct * esc, esc, 0, c_white, 1)
	if (wings == 1) draw_sprite_ext(sprite_wings, wings_anim, x - 9 * direct * esc, y - 18 * esc, direct * esc, esc, 0, c_white, 1)
	if (paracaidas == 1) draw_sprite_ext(spr_paracaidas, global.apariencia, x, y, esc, esc, 0, c_white, 1)
}

// ---------- Warp Box ----------
//   elem del recurso: la pareja (0 a 3), +10 si necesita llave
//   Como una puerta, pero se entra con solo tocarla

// ¿Cuál es la pareja de esta caja? (en el editor y jugando)
function wb_pareja() {
	var _e = elem, _r = noone, _yo = id
	with (object_index)
		if (id != _yo && elem mod 10 == _e mod 10) _r = id
	return _r
}
function wb_libre() {
	var _u = [0, 0, 0, 0]
	with (obj_warpbox_res) if (elem >= 0 && variable_instance_exists(id, "wb_lista")) _u[(elem mod 10) mod 4]++
	for (var _i = 0; _i < 4; _i++) if (_u[_i] == 0) return _i
	return 0
}
function wb_res_crear() {
	elem = wb_libre()
	wb_lista = true
	exception = 1
	image_speed = 0
	grid_selected = spr_grid_selected_16x16
	alarm[1] = 2
}
// Recién puesta: aparece su pareja al lado. (Al cargar un nivel, o al llegar por la red, ya vienen las dos)
function wb_res_empareja() {
	if (wb_pareja() != noone) exit
	if (drag == 1) { alarm[1] = 2; exit }
	var _x = x + 32
	if (_x > room_width - 16) _x = x - 32
	global.selected_card = -1   // que no la coja también el ratón (obj_parent_resource Create)
	with (instance_create(_x, y, obj_warpbox_res)) elem = other.elem
}
function wb_res_dibujar() {
	bal_ini()
	if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0) || outside_view()) { bal_fin(); exit }
	if (drag == 1) rejilla_pinta(grid_selected, drop_lock, x, y, 1, 1, 0, c_white, 1)
	else if (mouse_up == 1) rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	draw_sprite_ext(spr_warpbox, (elem >= 10) ? 24 : 0, x_draw, y_draw, s_scalex, s_scaley, rotacion, c_white, m_alpha)
	draw_sprite(spr_door_symbols, (elem mod 10) mod 4, x_draw, y_draw - 8)
	bal_fin()
}
// Mantener pulsado o clic derecho: con llave o sin llave (las dos a la vez)
function wb_res_llave() {
	var _e = elem, _n = (elem >= 10) ? elem - 10 : elem + 10
	snd3dw_play(snd_cambio_objecto, 0, false)
	with (obj_warpbox_res) if (elem mod 10 == _e mod 10) { elem = _n; art_humo(0) }
}

function wb_crear() {
	image_speed = 0
	mask_index = spr_square
	elem = 0
	usa = 0          // 1 está entrando alguien, 2 está saliendo
	usa_t = 0
	espera = 0       // recién usada: hasta que no se aparte Mario no vuelve a funcionar
	anim = irandom(23)
	time_blow = 0
	otra = noone
	tiembla = 0
	depth = 5
}
function wb_paso() {
	anim += 0.25
	if (usa > 0)
	{
		usa_t++
		if (usa == 2 && usa_t >= 32) usa = 0
		// (la salida, en la alarma 0: la cortinilla duerme todo el nivel y no puede ser a mitad del Step)
		exit
	}
	if (tiembla > 0) tiembla--
	if (instance_exists(obj_doormario) || instance_exists(obj_doormario_exit) || !instance_exists(obj_mario)) exit
	var _toca = place_meeting(x, y, obj_mario)
	if (espera > 0)
	{
		if (_toca) espera = 8
		else espera--
		exit
	}
	if (!_toca || !visible || obj_mario.state > 3 || obj_mario.inclown != 0 || !obj_mario.visible) exit
	otra = wb_pareja()
	if (otra == noone) exit
	if (elem >= 10)
	{
		if (global.keys <= 0)
		{
			if (tiembla == 0) { tiembla = 20; snd3dw_play(snd_NSMBU_doorlock, 0, false) }
			else tiembla = max(tiembla, 2)
			exit
		}
		// Se abre con una llave, y se quedan abiertas las dos
		if (global.keys == 1)
		{
			global.keys = 0
			with (obj_key_fallow) instance_destroy()
		}
		else
		{
			global.keys--
			with (obj_key_fallow) followers--
		}
		snd3dw_play(snd_NSMBU_doorlock_open, 0, false)
		with (instance_create(x, y - 16, obj_smoke)) { sprite_index = spr_SMB3_sparkles_door; image_speed = 0.3; depth = other.depth - 1 }
		elem -= 10
		otra.elem = elem
	}
	if (instance_exists(obj_levelmanager))
	{
		time_blow = obj_levelmanager.alarm[2]
		obj_levelmanager.alarm[2] = 0
	}
	snd3dw_play(snd_g3_warp_entra, 0, false)
	usa = 1
	usa_t = 0
	alarm[0] = 40
	with (instance_create(obj_mario.x, y - 16, obj_doormario))
	{
		visible = false
		direct = obj_mario.direct
		snow = obj_mario.snow
		helmet = obj_mario.helmet
		holding = obj_mario.holding
	}
	obj_mario.visible = false
	with (mj_cual(true)) repeat (mj_cargar())
		instance_destroy()
	with (obj_autoscroll) hspeed = 0
}
// Mario ya ha entrado: cortinilla y aparece en la otra (como en las puertas)
function wb_sale() {
	usa = 0
	espera = 8
	if (!instance_exists(obj_doormario) || !instance_exists(otra)) exit
	if (instance_exists(obj_levelmanager)) obj_levelmanager.alarm[2] = time_blow
	with (instance_create(otra.x + 8, otra.y, obj_curtainin)) fallow = 1
	with (obj_autoscroll)
	{
		x = (other.otra.x < 192) ? 192 : other.otra.x
		hspeed = velocidad
	}
	with (instance_create(otra.x + 8, otra.y - 16, obj_doormario_exit))
	{
		visible = false
		direct = 1
		helmet = obj_doormario.helmet
		holding = obj_doormario.holding
		myitem = obj_doormario.myitem
	}
	with (obj_levelmanager)
	{
		barrier = 1
		alarm[6] = 2
	}
	with (obj_doormario) instance_destroy()
	with (otra) { usa = 2; usa_t = 0; espera = 8 }
	with (obj_persistent) event_user(0)   // duerme todo: lo último
	snd3dw_play(snd_g3_warp_sale, 0, false)
}
function wb_dibujar() {
	if (usa == 1 && usa_t < 28) draw_sprite(spr_warpbox_usa, usa_t div 2, x, y)
	else if (usa == 2 && usa_t < 28) draw_sprite(spr_warpbox_usa, 14 + usa_t div 2, x, y)
	else draw_sprite(spr_warpbox, ((elem >= 10) ? 24 : 0) + (floor(anim) mod 24), x + ((tiembla > 4) ? (tiembla mod 4) div 2 : 0), y)
}

// ---------- Al jugar y al volver ----------

function ideas_jugar() {
	with (obj_pyonchu_res)
	{
		visible = false
		var _n = instance_create(x + ((elem >= 10) ? 16 : 8), y, obj_pyonchu)
		with (_n) e2_base(other.elem)
		_n.pinchos = elem mod 10
		_n.wings = wings
		_n.paracaidas = paracaidas
	}
	with (obj_warpbox_res)
	{
		visible = false
		var _w = instance_create(x, y, obj_warpbox)
		_w.elem = elem
	}
}
function ideas_borrar() {
	with (obj_pyonchu) instance_destroy()
	with (obj_warpbox) instance_destroy()
}

// Ventanita del Skipsqueak: con pinchos o sin ellos (la de Spike Top, con su tarjeta)
function sk_res_pinta(_x, _y, _c, _a) {
	var _e = (elem >= 10) ? 2 : 1
	draw_sprite_ext(sk_sprite(elem mod 10), 0, _x + 8 * _e, _y + 16 * _e, -_e * s_scalex, _e * s_scaley, rotacion, _c, _a)
}
function ideas_sombra() {
	var _o = object_index
	if (_o == obj_pyonchu) draw_sprite_ext(sk_sprite(pinchos), sk_img(), suave(x) + 3, y + 16 * esc + 3, direct * esc, esc, 0, c_black, 0.4 * image_alpha)
	else if (_o == obj_pyonchu_res) sk_res_pinta(x_draw + 3, y_draw + 3, c_black, 0.4 * image_alpha)
	else if (_o == obj_warpbox) { if (usa == 0) draw_sprite_ext(spr_warpbox, 0, x + 3, y + 3, 1, 1, 0, c_black, 0.4 * image_alpha) }
	else if (_o == obj_warpbox_res) draw_sprite_ext(spr_warpbox, 0, x_draw + 3, y_draw + 3, s_scalex, s_scaley, rotacion, c_black, 0.4 * image_alpha)
	else return false
	return true
}
