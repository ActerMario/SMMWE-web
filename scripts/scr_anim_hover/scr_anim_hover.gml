function scr_anim_hover(argument0, argument1, argument2, argument3) {
	    if (carro_sin_esquinas()) exit   // (scr_carrito)
	    var xx = argument0
	    var yy = argument1
	    var anim = argument2
	    var pos = argument3
	    esquina_hover(spr_nm_buttons_hover, anim, xx, yy, 1, 1, 0, c_white, 1)
	    esquina_hover(spr_nm_buttons_hover, anim, (xx + sprite_width), yy, 1, 1, 270, c_white, 1)
	    esquina_hover(spr_nm_buttons_hover, anim, xx, (yy + (sprite_height - pos)), 1, 1, 90, c_white, 1)
	    esquina_hover(spr_nm_buttons_hover, anim, (xx + sprite_width), (yy + (sprite_height - pos)), 1, 1, 180, c_white, 1)





}

// Una de las cuatro flechitas de las esquinas. En HD, medido en la 5.0.0: vaivén de 1,1 segundos y 1,5 píxeles,
// roja pegada al botón y naranja al separarse
function esquina_hover(_spr, _anim, _x, _y, _ex, _ey, _ang, _col, _alfa) {
	if (!global.hd)
	{
		draw_sprite_ext(_spr, _anim, _x, _y, _ex, _ey, _ang, _col, _alfa)
		exit
	}
	var _p = 0.5 - 0.5 * cos(current_time * 2 * pi / 1100)
	var _d = 1.5 * (1 - _p)   // sin redondear: si no, solo hay 4 posiciones y va a saltos
	var _sx = (_ang == 0 || _ang == 90) ? 1 : -1
	var _sy = (_ang == 0 || _ang == 270) ? 1 : -1
	draw_sprite_ext(_spr, 4, _x + _sx * _d, _y + _sy * _d, _ex, _ey, _ang, make_colour_rgb(255, round(100 * _p), 0), _alfa)
}

// ---- Animaciones de la 5.0.0 (solo en HD), medidas en sus vídeos ----
// Valor en el instante _t (milisegundos) de una lista [tiempo, valor, tiempo, valor...]
function curva(_t, _c) {
	var _n = array_length(_c)
	if (_t <= _c[0]) return _c[1];
	for (var _i = 2; _i < _n; _i += 2)
	{
		if (_t < _c[_i])
		{
			var _u = (_t - _c[_i - 2]) / (_c[_i] - _c[_i - 2])
			return lerp(_c[_i - 1], _c[_i + 1], _u);
		}
	}
	return _c[_n - 1];
}
// La ruedita: empieza pequeña, llega a su tamaño y rebota
function rueda_crece(_t) {
	return curva(_t, [0, 0.08, 60, 0.26, 130, 0.62, 190, 0.88, 230, 0.999, 290, 0.92, 330, 0.93, 390, 1]);
}
function rueda_esc5() {
	if (!global.hd || !instance_exists(obj_panel_circle)) return 1;
	if (obj_panel_circle.can_anim == 0) return 1;
	return obj_panel_circle.anim;
}
// La claqueta se queda en su sitio hasta que acaba el golpe
function claqueta_quieta() {
	if (!global.hd || !instance_exists(obj_creator_jugar_editar)) return false;
	return (current_time - obj_creator_jugar_editar.golpe_t) < 320;
}
// Copias de la pantalla: 0 = lo de detrás del panel, 1 = el panel abierto, 2 = el nivel sin botones
function sup5_copia(_i) {
	var _w = surface_get_width(application_surface), _h = surface_get_height(application_surface)
	var _s = global.sup5[_i]
	if (surface_exists(_s) && (surface_get_width(_s) != _w || surface_get_height(_s) != _h)) surface_free(_s)
	if (!surface_exists(_s))
	{
		_s = surface_create(_w, _h)
		global.sup5[_i] = _s
	}
	surface_copy(_s, 0, 0, application_surface)
	global.sup5_x[_i] = vista_x()   // dónde estaba la cámara
	global.sup5_y[_i] = vista_y()
}
function sup5_trozo(_i, _x, _y, _w, _h, _k) {
	var _s = global.sup5[_i]
	if (!surface_exists(_s)) exit
	var _ex = surface_get_width(_s) / vista_w(), _ey = surface_get_height(_s) / vista_h()
	draw_surface_part_ext(_s, (_x - vista_x()) * _ex, (_y - vista_y()) * _ey, _w * _ex, _h * _ey, _x, _y, _k / _ex, 1 / _ey, c_white, 1)
}
// Paneles de la izquierda: se abren y se cierran con lo de dentro ya puesto
function panel5_abre() {
	if (!global.hd) exit
	global.pan5_t = current_time
	global.pan5_dir = 1
	global.pan5_spr = sprite_index
	event_perform(ev_other, 7)   // los botones, desde el primer momento
	text = 1
}
function panel5_cierra() {
	if (!global.hd || global.pan5_spr != sprite_index) exit
	global.pan5_t = current_time
	global.pan5_dir = -1
}
// Al empezar a dibujar un panel: true = no lo dibujes (se está cerrando)
function panel5_antes() {
	if (!global.hd) return false;
	if (global.pan5_pinta) return false;
	if (image_speed < 0) return true;
	if (global.pan5_dir == 1 && current_time - global.pan5_t < 260) sup5_copia(0)
	return false;
}
// El panel y sus botones, sueltos, en una copia transparente: al encogerse no se llevan el nivel que se ve detrás
function panel5_uno() {
	var _a = variable_instance_exists(id, "anim") ? anim : undefined
	if (object_index == obj_button_time || object_index == obj_condiciones_button) draw_self()   // (no tienen Draw propio)
	else event_perform(ev_draw, 0)
	if (_a != undefined) anim = _a   // (las flechitas no van más deprisa por dibujarse dos veces)
}
function panel5_pinta() {
	var _w = surface_get_width(application_surface), _h = surface_get_height(application_surface)
	var _s = global.sup5[1]
	if (surface_exists(_s) && (surface_get_width(_s) != _w || surface_get_height(_s) != _h)) surface_free(_s)
	if (!surface_exists(_s))
	{
		_s = surface_create(_w, _h)
		global.sup5[1] = _s
	}
	surface_set_target(_s)
	draw_clear_alpha(c_black, 0)
	camera_apply(view_camera[0])
	gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha)
	global.pan5_pinta = 1
	with (obj_apariencia) panel5_uno()
	with (obj_bg_selection) panel5_uno()
	with (obj_autoavance) panel5_uno()
	with (obj_time) panel5_uno()
	with (obj_condiciones) panel5_uno()
	with (obj_card_logo) panel5_uno()
	with (obj_bg1) panel5_uno()
	with (obj_night_change) panel5_uno()
	with (obj_button_autoavance) panel5_uno()
	with (obj_button_time) panel5_uno()
	with (obj_tabs_condiciones) panel5_uno()
	with (obj_condiciones_button) panel5_uno()
	with (obj_button_ok) panel5_uno()
	global.pan5_pinta = 0
	gpu_set_blendmode(bm_normal)
	surface_reset_target()
	camera_apply(view_camera[0])
}
// Cuando ya está todo dibujado menos la mano
function panel5_despues() {
	if (!global.hd || global.pan5_dir == 0) exit
	var _t = current_time - global.pan5_t, _k = 1
	var _x = vista_x() + 53, _y = vista_y() - sprite_get_yoffset(global.pan5_spr), _h = sprite_get_height(global.pan5_spr), _w = 167
	if (global.pan5_spr == spr_cronometro) _w = 127
	if (global.pan5_spr == spr_panel_apariencia_anim) _w = 125
	if (global.pan5_spr == spr_panel_condiciones) _w = 292
	if (global.pan5_dir == 1)
	{
		if (!instance_exists(obj_time) && !instance_exists(obj_bg_selection) && !instance_exists(obj_apariencia) && !instance_exists(obj_autoavance) && !instance_exists(obj_condiciones))
		{
			global.pan5_dir = 0
			exit
		}
		panel5_pinta()
		_k = curva(_t, [0, 0.15, 40, 0.5, 90, 0.85, 140, 0.97, 180, 1])
		if (_k >= 1) exit
	}
	else
	{
		_k = curva(_t, [0, 0.9, 33, 0.67, 67, 0.3, 100, 0.13, 133, 0.05, 160, 0])
		if (_k <= 0)
		{
			global.pan5_dir = 0
			exit
		}
	}
	if (global.pan5_dir == 1)   // (abriéndose: primero lo de detrás, y encima el panel encogido)
	{
		gpu_set_blendenable(false)
		sup5_trozo(0, _x, _y, _w, _h, 1)
		gpu_set_blendenable(true)
	}
	gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
	sup5_trozo(1, _x, _y, _w, _h, _k)
	gpu_set_blendmode(bm_normal)
}
// Cambio de apariencia o entorno: lo de antes se va en cuadritos de 16 píxeles desde arriba a la izquierda
function trans5_empieza(_espera) {
	if (!global.hd) exit
	if (!instance_exists(obj_bg_selection) && !instance_exists(obj_apariencia)) exit
	if (global.trans5 == 1 && surface_exists(global.sup5[4]))   // aún no había acabado la anterior: esta sale de lo que ya se veía debajo
	{
		var _v = global.sup5[2]
		global.sup5[2] = global.sup5[4]
		global.sup5[4] = _v
		global.sup5_x[2] = global.sup5_x[4]
		global.sup5_y[2] = global.sup5_y[4]
	}
	if (!surface_exists(global.sup5[2])) exit
	global.trans5_t = current_time + _espera
	global.trans5 = 1
}
// Con el nivel ya dibujado y sin los botones
function trans5_dibuja() {
	if (!global.hd) exit
	if (global.trans5 == 0)
	{
		if (instance_exists(obj_bg_selection) || instance_exists(obj_apariencia)) sup5_copia(2)
		exit
	}
	sup5_copia(4)   // el nivel como está ahora, por si se vuelve a cambiar antes de acabar
	var _s = global.sup5[2]
	if (!surface_exists(_s))
	{
		global.trans5 = 0
		exit
	}
	// (pegada al nivel, no a la pantalla: si se mueve la cámara, va con ella)
	var _t = current_time - global.trans5_t, _x = global.sup5_x[2], _y = global.sup5_y[2], _w = vista_w(), _h = vista_h()
	// Si se coge o se pone algo, se acaba ya: en la imagen de antes no se vería moverse
	var _toca = (_t > 60 && mouse_check_button_pressed(mb_left) && !instance_exists(obj_bg_selection) && !instance_exists(obj_apariencia))
	with (obj_parent_resource)
	{
		if (drag == 1) _toca = true
	}
	if (_toca)
	{
		global.trans5 = 0
		exit
	}
	var _nx = ceil(_w / 16), _ny = ceil(_h / 16)
	if (_t > (_nx + _ny) * 20 + 330)
	{
		global.trans5 = 0
		exit
	}
	var _ex = surface_get_width(_s) / _w, _ey = surface_get_height(_s) / _h
	for (var _j = 0; _j < _ny; _j++)
	{
		for (var _i = 0; _i < _nx; _i++)
		{
			var _u = (_t - (_i + _j) * 20) / 330
			if (_u >= 1) continue
			if (_u <= 0)   // de aquí a la derecha aún no ha llegado
			{
				draw_surface_part_ext(_s, _i * 16 * _ex, _j * 16 * _ey, (_w - _i * 16) * _ex, min(16, _h - _j * 16) * _ey, _x + _i * 16, _y + _j * 16, 1 / _ex, 1 / _ey, c_white, 1)
				break
			}
			var _cw = 1 - _u, _ch = 1 - 0.6 * _u
			draw_surface_part_ext(_s, _i * 16 * _ex, _j * 16 * _ey, 16 * _ex, 16 * _ey, _x + _i * 16 + 8 * _u, _y + _j * 16 + 8 * 0.6 * _u, _cw / _ex, _ch / _ey, c_white, 1 - _u)
		}
	}
}
// Al cerrar la ruedita se desvanece entera
function rueda5_cierra(_sonidos) {
	if (!global.hd || global.rue5_ok == 0) exit
	global.rue5_t = current_time
	global.rue5_ok = 0
}
function rueda5_dibuja() {
	if (!global.hd) exit
	var _son = false
	if (instance_exists(obj_rueda_sonidos)) _son = (obj_rueda_sonidos.cerrando == 0)
	if (instance_exists(obj_panel_expand) || _son)
	{
		sup5_copia(3)
		global.rue5_ok = 1
		exit
	}
	global.rue5_ok = 0
	var _a = 1 - (current_time - global.rue5_t) / 170
	if (_a <= 0 || !surface_exists(global.sup5[3])) exit
	draw_surface_ext(global.sup5[3], vista_x(), vista_y(), vista_w() / surface_get_width(global.sup5[3]), vista_h() / surface_get_height(global.sup5[3]), 0, c_white, _a)
}
// Lo que hay dentro de la tarjeta elegida: dos saltitos de 2 píxeles y un descanso (medido en la 5.0.0)
function salto_carta() {
	if (!global.hd) return 0;
	var _t = current_time mod 1600
	if (_t >= 333) _t -= 333
	if (_t >= 290) return 0;
	return 2.1 * sin(_t * pi / 290);
}

// ---------- Logo de la intro (medido en la 5.0.0 a 60 fps). Milisegundos desde que asoma ----------
// (self = obj_intro_controller) empieza: el logo ya está en su sitio y lo que se mueve es el dibujo
function intro5_empieza() {
	ready = 3
	vspeed = 0
	gravity = 0
	y = camera_get_view_y(view_get_camera(0))
	date = 1
	intro5_t = current_time
	intro5_voz = 0
}
function intro5_paso() {
	var _t = current_time - intro5_t
	if (intro5_voz == 0 && _t >= 180) {
		intro5_voz = 1
		snd3dw_play(snd_SMM_intro, 0, false)
	}
	if (_t >= 4830) {
		ready = 4
		with (obj_persistent) alarm[4] = 1
	}
}
// cuánto está por debajo de su sitio: en el centro, baja un poco para coger impulso y sube de golpe
function intro5_dy(_t) {
	if (_t < 3730) return 43;
	var _b = 43 + 51 * (1 - exp(-0.012 * (_t - 3730)))
	if (_t < 4180) return _b;
	return _b * (1 - curva(_t - 4180, [0,0, 33,.036, 67,.076, 100,.137, 133,.224, 167,.347, 200,.528, 233,.785, 267,.958, 300,1]));
}
function intro5_letra(_s, _f, _lx, _ly, _e, _d, _a) {
	draw_sprite_ext(_s, _f, x + 192 + (_lx - 192) * _e, y + _d + 59 + (_ly - 59) * _e, _e, _e, 0, c_white, _a)
}
function intro5_dibuja() {
	var _t = (ready == 3) ? current_time - intro5_t : 5000
	var _d = intro5_dy(_t)
	var _e = curva(_t, [0,.9, 67,1.1, 100,1.25, 133,1.36, 167,1.43, 200,1.48, 233,1.52, 300,1.56, 367,1.584, 400,1.6, 433,1.56, 467,1.49, 500,1.4, 533,1.27, 567,1.08, 600,1.03, 633,1.08, 700,1.11, 733,1.12, 767,1.07, 800,1.02, 833,1])
	var _a = clamp(_t / 260, 0, 1)
	intro5_letra(spr_letters_super, 0, 96, 36, _e, _d, _a)
	if (current_month == 12) intro5_letra(spr_gorro_navidad, 0, 89, 27, _e, _d, _a)
	var _n = [0, 1, 2, 3, 4, 0, 1, 5, 6, 2], _x = [96, 119, 138, 157, 165, 195, 218, 237, 256, 273]
	for (var _i = 0; _i < 10; _i++) intro5_letra(spr_letters, _n[_i], _x[_i], 57, _e, _d, _a)
	if (_t >= 1020) {
		var _q = exp(-0.00566 * (_t - 1050))
		draw_sprite_ext(spr_we, 0, x + 214, y + 90 + _d + (74 + global.vdy) * _q, 1 + .87 * _q, 1 + .87 * _q, 0, c_white, 1)
	}
}

// ---- Tarjetas de Entorno en movimiento (la elegida y la que tiene la mano encima) ----
// Los tiempos y recorridos son los de los menús de SMM2 (Edit_SceneListBtn_XX_Loop, a 60 por segundo);
// otoño, playa, montaña, volcán y glitch no están allí. Sin redondear posiciones: va todo suave.
function ent_curva(_t, _t0, _v0, _p0, _t1, _v1, _p1) {   // curva con velocidad de entrada y de salida
	if (_t <= _t0) return _v0;
	if (_t >= _t1) return _v1;
	var _d = _t1 - _t0, _u = (_t - _t0) / _d
	var _u2 = _u * _u, _u3 = _u2 * _u
	return (2 * _u3 - 3 * _u2 + 1) * _v0 + (_u3 - 2 * _u2 + _u) * _d * _p0 + (3 * _u2 - 2 * _u3) * _v1 + (_u3 - _u2) * _d * _p1;
}
function ent_suave(_t, _c) {   // lista [tiempo, valor...] pasando de uno a otro sin esquinas
	var _n = array_length(_c)
	if (_t <= _c[0]) return _c[1];
	for (var _i = 2; _i < _n; _i += 2)
	{
		if (_t < _c[_i]) return ent_curva(_t, _c[_i - 2], _c[_i - 1], 0, _c[_i], _c[_i + 1], 0);
	}
	return _c[_n - 1];
}
function ent_tira(_f, _dx, _per, _dy, _a, _k) {   // dibujo que se repite cada _per píxeles
	var _d = _dx - floor(_dx / _per) * _per
	draw_sprite_ext(spr_ent_tira, _f, (_d - _per) * _k, _dy * _k, _k, _k, 0, c_white, _a)
	if (_per > 11) draw_sprite_ext(spr_ent_tira, _f, _d * _k, _dy * _k, _k, _k, 0, c_white, _a)
}
function ent_cosa(_f, _x, _y, _e, _ang, _a, _k) {
	draw_sprite_ext(spr_ent_cosas, _f, _x * _k, _y * _k, _e * _k, _e * _k, _ang, c_white, _a)
}
function entorno_anim(_n, _x, _y, _t0, _sel) {
	var _k = surface_get_width(application_surface) / vista_w()
	var _w = ceil(37 * _k), _h = ceil(19 * _k)
	if (!variable_global_exists("ent_surf")) global.ent_surf = -1
	if (surface_exists(global.ent_surf) && surface_get_width(global.ent_surf) != _w) surface_free(global.ent_surf)
	if (!surface_exists(global.ent_surf)) global.ent_surf = surface_create(_w, _h)
	var _f = (current_time - _t0) * 0.06   // fotogramas de SMM2
	var _g = _f mod 540, _m = _f mod 270, _i, _q, _v
	surface_set_target(global.ent_surf)
	draw_clear_alpha(c_black, 1)
	draw_sprite_ext(spr_ent_tras, _n, 0, 0, _k, _k, 0, c_white, 1)
	switch (_n)
	{
		case 0:   // colinas y montaña: las nubes pasan por detrás
		case 12:
			ent_tira(0, -_f * 37 / 270, 37, 0, 1, _k)
			break
		case 1:   // estrellitas que se encienden y se apagan
			_v = ent_suave(_g, [75, 0.25, 135, 1, 195, 1, 255, 0.25, 285, 0.25, 345, 1, 405, 1, 465, 0.25])
			ent_cosa(0, 13.7, 8.3, _v, 0, ent_suave(_g, [75, 0, 165, 1, 255, 0, 285, 0, 374, 1, 465, 0]), _k)
			_v = ent_suave(_g, [30, 1, 90, 0.25, 170, 0.25, 230, 1, 290, 1, 350, 0.25, 449, 0.25, 509, 1])
			ent_cosa(0, 5.7, 11.3, _v, 0, ent_suave(_g, [0, 1, 90, 0, 170, 0, 260, 1, 350, 0, 449, 0, 539, 1]), _k)
			_v = ent_suave(_g, [6, 0.25, 66, 1, 126, 1, 186, 0.25, 350, 0.25, 410, 1, 470, 1, 530, 0.25])
			ent_cosa(0, 27.8, 10.1, _v, 0, ent_suave(_g, [6, 0, 96, 1, 186, 0, 350, 0, 440, 1, 530, 0]), _k)
			break
		case 2:   // tres burbujas que suben
			if (_m >= 43 && _m < 206) ent_cosa(1, 18.5 + ent_suave(_m, [0, 27, 46, 30.7, 99, 22, 142, 28, 180, 25, 207, 30]) / 3.351, 9.5 - ent_curva(_m, 0, -35.3, 0.48, 210, 23.8, 0) / 3.351, 1, 0, 1, _k)
			if (_m >= 64 && _m < 261) ent_cosa(1, 18.5 + ent_suave(_m, [35, -37.3, 81, -33.6, 134, -42.3, 177, -36.3, 215, -39.3]) / 3.351, 9.5 - ent_curva(_m, 35, -41, 0.48, 270, 30, 0) / 3.351, 1, 0, 1, _k)
			if (_m >= 10 && _m < 160) ent_cosa(1, 18.5 + ent_suave(_m, [0, -19.3, 24, -28, 58, -22, 96, -25, 123, -15.4, 150, -19.3]) / 3.351, 9.5 - ent_curva(_m, 0, -21.2, 0.43, 150, 29, 0) / 3.351, 1, 0, 1, _k)
			break
		case 3:   // ráfagas de arena
			for (_i = 0; _i < 3; _i++)
			{
				_q = _m - 60 * _i + ((_i == 1) ? 41 : 0)   // empiezan en 0, 19 y 120
				if (_q > 0 && _q < 70)
					ent_cosa(2, lerp(46, -8, ent_curva(_q, 0, 0, 0.01, 70, 1, 0.01)), lerp(3, 11, _q / 70) + ((_i == 1) ? 3 : (_i == 2 ? -2 : 0)), 1, 0, ent_suave(_q, [0, 0, 17, 0.6, 45, 0.6, 70, 0]), _k)
			}
			break
		case 5:   // la nube grande cruza y vuelve a entrar; las pequeñas van más lejos
			ent_tira(1, -_f * 37 / 540, 37, 0, 1, _k)
			_v = (_g < 331) ? (24.2 - 56.1 * _g / 331) : (24.2 + 28 * (540 - _g) / 156)
			if (_g < 331 || _g > 384) ent_cosa(3, _v, 11.9 - 0.4 * (1 - cos(_g * 2 * pi / 90)), 1, 0, 1, _k)
			break
		case 6:   // el agua
			ent_tira(3, _f * 8 / 270, 8, 0, 1, _k)
			// el tronco sigue entero por dentro del agua, justo desde la ola: el mismo trozo de ola en azul oscuro
			_v = _f * 8 / 270
			_v = 8 - (_v - floor(_v / 8) * 8)
			for (_i = 0; _i < 3; _i++)
			{
				_q = (5 + 12 * _i + _v) mod 8
				draw_sprite_part_ext(spr_ent_tira, 3, _q, 0, 3, 19, (5 + 12 * _i) * _k, 0, _k, _k, make_colour_rgb(220, 229, 202), 1)
			}
			break
		case 7:   // niebla a dos velocidades
			ent_tira(2, -_f * 37 / 540, 37, 0, 0.5, _k)
			ent_tira(2, -_f * 111 / 540, 37, -2.5, 0.5, _k)
			break
		case 8:   // nubes, y el barco sube y baja
			ent_tira(0, -_f * 37 / 270, 37, 0.6, 1, _k)
			draw_sprite_ext(spr_ent_barco, 0, 0, (-2.19 - 0.95 * cos(_f * 2 * pi / 270)) * _k, _k, _k, 0, c_white, 1)
			break
		case 9:   // vapor que sube de la lava
			for (_i = 0; _i < 5; _i++)
			{
				_q = _f - 10 * _i
				if (_q > 0) ent_tira(7, _i * 4, 8, 5 - 1.7 * _i, 0.1 * (1 - cos(_q * 2 * pi / 180)), _k)
			}
			ent_tira(4, _f * 8 / 270, 8, 0.37 * (1 - cos(_f * 2 * pi / 140)), 1, _k)
			break
		case 10:   // hojas que caen
			for (_i = 0; _i < 6; _i++)
			{
				_q = _f / (150 + 22 * (_i mod 3)) + _i * 0.37
				_q -= floor(_q)
				ent_cosa(4 + (_i mod 2), 3 + _i * 6.4 + 2.2 * sin(_f / 24 + _i * 2), -2 + 23 * _q, 1, 35 * sin(_f / 24 + _i * 2 + 1), min(1, _f / 20), _k)
			}
			break
		case 11:
			ent_tira(0, -_f * 37 / 540, 37, 0, 1, _k)
			break
		case 13:   // chispas del volcán
			for (_i = 0; _i < 6; _i++)
			{
				_q = _f / 110 + _i / 6
				_v = _q - floor(_q)
				if (_q >= 1) ent_cosa(6, 18.5 + (_i - 2.5) * 4.2 * _v, 3 - 13 * _v + 24 * _v * _v, 1, 0, 1 - _v * _v, _k)
			}
			ent_tira(6, _f * 8 / 270, 8, 0.3 * (1 - cos(_f * 2 * pi / 140)), 1, _k)
			break
		case 14:   // lluvia de código y barras que se deslizan
			for (_i = 0; _i < 7; _i++)
			{
				_q = _f / (100 + 23 * (_i mod 3)) + _i * 0.31
				_q -= floor(_q)
				ent_cosa(7, 2 + _i * 5.5, -4 + 27 * _q, 1, 0, 0.45 + 0.55 * (_i mod 2), _k)
			}
			_v = 7 * sin(_f / 38)
			draw_set_colour(make_colour_rgb(255, 60, 172))
			draw_rectangle(0, 10.3 * _k, (12 + _v) * _k, 11.3 * _k - 1, false)
			draw_set_colour(make_colour_rgb(40, 230, 255))
			draw_rectangle((18 + 6 * sin(_f / 38 + 1)) * _k, 11.3 * _k, _w, 12.3 * _k - 1, false)
			draw_set_colour(c_white)
			break
	}
	if (_n != 8 && _n != 6) draw_sprite_ext(spr_ent_frente, _n, 0, 0, _k, _k, 0, c_white, 1)
	if (_n == 4)   // copos
	{
		_v = (_f * 19 / 540) mod 19
		draw_sprite_ext(spr_ent_tira, 8, 0, (_v - 19) * _k, _k, _k, 0, c_white, 1)
		draw_sprite_ext(spr_ent_tira, 8, 0, _v * _k, _k, _k, 0, c_white, 1)
	}
	if (_n == 11) ent_tira(5, _f * 7 / 270, 7, 0.25 * (1 - cos(_f * 2 * pi / 140)), 1, _k)
	draw_sprite_ext(spr_ent_esq, _sel, 0, 0, _k, _k, 0, c_white, 1)
	surface_reset_target()
	gpu_set_blendenable(false)
	draw_surface_ext(global.ent_surf, _x + 1, _y + 1, 1 / _k, 1 / _k, 0, c_white, 1)
	gpu_set_blendenable(true)
}
