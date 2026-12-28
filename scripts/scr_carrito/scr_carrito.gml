// Carrito del editor (obj_zona_boton) y su barra, como los de SMM2. Todo va respecto a la esquina de la barra.

#macro CARRO_X0 20      // donde empieza la línea del nivel
#macro CARRO_ANCHO 192  // lo que mide con el nivel más largo
#macro CARRO_BASE 24    // lo que mide ya de por sí, más CARRO_PASO por pantalla (24 + 24 * 7 = 192)
#macro CARRO_PASO 7     // lo que crece por pantalla
#macro CARRO_RAYITA 21  // entre rayita y rayita
#macro CARRO_PULGAR 12

// En una zona vertical la barra va de abajo arriba. Lo que hay en ella se mide por su «eje»: desde la izquierda
// o, en la vertical, desde donde empieza la línea hacia arriba: debajo van los dos botones, como en SMM2
#macro CARRO_V_ALTO 172
#macro CARRO_V_POS 50   // lo que ocupan los botones de abajo
#macro CARRO_V_BASE 10
#macro CARRO_V_PASO 6    // por pantalla (216 de alto)

function carro_v() { return zona_es_vertical() }
function carro_w() { if (carro_v()) return 22; return 280 }
function carro_h() { if (carro_v()) return CARRO_V_ALTO; return 22 }
function carro_eje() { if (carro_v()) return y + CARRO_V_ALTO - CARRO_V_POS - raton_y(); return raton_x() - x }
function carro_carta() { if (carro_v()) return -26; return 233 }   // el cambio de zona
function carro_giro() { if (carro_v()) return -47; return 256 }    // la flecha

function carro_colocar() {
	var _c = view_get_camera(0)
	var _barra = global.carro_abierto || mueve == 2
	sprite_index = _barra ? spr_carro_panel : spr_carro_boton
	if (_barra && carro_v()) sprite_index = spr_carro_panel_v
	image_index = 0
	var _baja = baja
	if (obj_cursor.cont_panel_right != 0 && !(pide == 4 && obj_levelmanager.editor == 1)) _baja = max(_baja, obj_cursor.anim_right * 30 / 33)   // jugando y con el panel derecho escondido
	x = camera_get_view_x(_c) + camera_get_view_width(_c) + global.vdx - (_barra ? 320 : 72)
	y = camera_get_view_y(_c) + camera_get_view_height(_c) + global.vdy - (_barra ? 25 : 24) + _baja
	if (_barra && carro_v())
	{
		x = camera_get_view_x(_c) + camera_get_view_width(_c) + global.vdx - 62
		y = camera_get_view_y(_c) + camera_get_view_height(_c) + global.vdy - 3 - CARRO_V_ALTO + _baja * 6
	}
}

// Dónde cae la G: cada pantalla del nivel mide lo mismo en la barra, y la base es para poder moverse bien por los niveles cortos
function carro_meta() {
	if (carro_v()) return CARRO_X0 + CARRO_V_BASE + round(CARRO_V_PASO * clamp(((g_pulsa == 2) ? g_alto : room_height) / 216, 0, 12))
	return CARRO_X0 + CARRO_BASE + round(CARRO_PASO * clamp(room_width / 384, 0, 24))
}
// Con la pantalla abierta a los lados, la cámara para antes de llegar al borde (como al dibujar, camara_suave_poner):
// con dos topes distintos la barra se movía sola y la G alargaba y encogía el nivel sin parar
function carro_lx() { return clamp((room_width - camera_get_view_width(view_get_camera(0))) / 2, 0, global.vdx) }
function carro_ly() { return clamp((room_height - camera_get_view_height(view_get_camera(0))) / 2, 0, global.vdy) }
function carro_max() {
	if (carro_v()) return max(0, room_height - camera_get_view_height(view_get_camera(0)) - 2 * carro_ly())
	return max(0, room_width - camera_get_view_width(view_get_camera(0)) - 2 * carro_lx())
}
// Dónde está la cámara contando desde el principio del nivel, y llevarla ahí
function carro_cam() {
	if (carro_v()) return clamp(carro_max() + carro_ly() - camera_get_view_y(view_get_camera(0)), 0, carro_max())
	return clamp(camera_get_view_x(view_get_camera(0)) - carro_lx(), 0, carro_max())
}
function carro_cam_a(_p) {
	if (carro_v()) carro_camara(0, carro_ly() + carro_max() - _p)
	else carro_camara(carro_lx() + _p, camera_get_view_y(view_get_camera(0)))
}

function carro_camara(_x, _y) {
	var _c = view_get_camera(0), _w = camera_get_view_width(_c), _h = camera_get_view_height(_c)
	var _lx = carro_lx(), _ly = carro_ly()
	_x = clamp(round(_x), _lx, max(_lx, room_width - _w - _lx))
	_y = clamp(round(_y), _ly, max(_ly, room_height - _h - _ly))
	with (obj_editormanager)
	{
		x = _x + _w / 2
		y = _y + _h / 2
		speed = 0
	}
	camera_set_view_pos(_c, _x, _y)
}

function carro_ir(_fin) {
	ir = true
	ir_x = 0
	if (_fin) ir_x = room_width
	ir_y = camera_get_view_y(view_get_camera(0))
	if (carro_v())
	{
		ir_x = 0
		ir_y = room_height
		if (_fin) ir_y = 0
	}
	if (global.zona == 0)   // (en la zona secundaria no hay ni salida ni meta)
	{
		instance_activate_object(obj_ground2)
		instance_activate_object(obj_ground3)
		var _s = obj_ground2
		if (_fin) _s = obj_ground3
		if (instance_exists(_s)) ir_y = clamp(_s.y - 150, 0, max(0, room_height - camera_get_view_height(view_get_camera(0))))
	}
	var _c = view_get_camera(0), _lx = carro_lx(), _ly = carro_ly()
	ir_x = clamp(ir_x, _lx, max(_lx, room_width - camera_get_view_width(_c) - _lx))
	ir_y = clamp(ir_y, _ly, max(_ly, room_height - camera_get_view_height(_c) - _ly))
	snd3dw_play(snd_cambio_objecto, 0, false)
}

function carro_arrastrar() {
	var _hueco = carro_meta() - CARRO_X0 - CARRO_PULGAR
	if (_hueco > 0) carro_cam_a(clamp((carro_eje() - agarre - CARRO_X0) / _hueco, 0, 1) * carro_max())
}
function carro_pulgar_x() {
	var _m = carro_max()
	if (_m <= 0) return CARRO_X0
	return CARRO_X0 + (carro_meta() - CARRO_X0 - CARRO_PULGAR) * carro_cam() / _m
}

// La G pulsada: moverla alarga o acorta el nivel, como el tirador de la meta (obj_ground3), y la cámara se
// queda en la meta
function carro_g_paso() {
	if (g_pulsa == 0) exit
	if (obj_levelmanager.editor != 1 || obj_editormanager.zoom != 0 || obj_editormanager.expand_open != 0 || !global.carro_abierto)
	{
		g_pulsa = 0
		exit
	}
	if (!mouse_check_button(mb_left))
	{
		if (g_pulsa == 1) carro_ir(true)
		else
		{
			snd3dw_stop(snd_rieles)
			snd3dw_play(snd_colocar_objectos, 0, false)
			if (carro_v()) zona_alto(g_alto)   // (se cambia de verdad al soltar)
		}
		g_pulsa = 0
		exit
	}
	var _mx = carro_eje()
	if (g_pulsa == 1)
	{
		if (abs(_mx - g_x) < 2) exit
		g_alto = room_height
		g_pulsa = 2
		instance_activate_object(obj_ground3)
	}
	if (carro_v())
	{
		var _a = clamp(round(clamp((_mx - agarre - CARRO_X0 - CARRO_V_BASE) / CARRO_V_PASO, 0, 12) * 13.5) * 16, 432, ZONA_ALTO_MAX)
		if (_a != g_alto && !snd3dw_playing(snd_rieles)) snd3dw_play(snd_rieles, 0, false)
		g_alto = _a
		exit
	}
	if (!instance_exists(obj_ground3)) exit
	// Lo contrario de carro_meta
	var _t = clamp((_mx - agarre - CARRO_X0 - CARRO_BASE) / CARRO_PASO, 0, 24)   // pantallas
	var _min = 384
	if (global.bg_level == "castle") _min = 496
	var _d = clamp(round(_t * 24) * 16, _min, 9216) - room_width
	if (_d != 0)
	{
		with (obj_ground3)
		{
			event_user(0)
			x += _d
		}
		room_width += _d
	}
	carro_camara(room_width, camera_get_view_y(view_get_camera(0)))
}

// Al abrir, el carrito crece una vez, desaparece y la barra sale pequeña y medio
// transparente de su esquina de abajo a la derecha; al cerrar, lo mismo al revés y sin crecer
#macro CARRO_SALTOS 6    // el botón crece una vez y, ya grande, sale la barra
#macro CARRO_HUECO 3     // al cerrarse, lo que tarda en volver el botón
#macro CARRO_ENTRA 7   // lo que tarda la barra en crecer al abrirse
#macro CARRO_CRECE 7   // y en encoger al cerrarse

function carro_animar() {
	if (mueve == 0) exit
	mueve_t++
	if (mueve == 1)
	{
		if (mueve_t == CARRO_SALTOS)
		{
			global.carro_abierto = true
			snd3dw_play(snd_panel_derecho, 0, false)
		}
		if (mueve_t >= CARRO_SALTOS + CARRO_ENTRA) mueve = 0
	}
	else if (mueve_t >= CARRO_CRECE + CARRO_HUECO) mueve = 0
}

function carro_paso() {
	carro_colocar()   // con la cámara de ahora: el dibujado la puede haber movido
	carro_animar()
	zona_pedir_paso()   // (scr_zonas)
	var _raton = mouse_check_button(mb_left)
	if (ir)
	{
		if (obj_levelmanager.editor != 1 || obj_editormanager.zoom != 0 || keyboard_check(global.izquierda) || keyboard_check(global.derecha) || keyboard_check(global.arriba) || keyboard_check(global.abajo)) ir = false
		else
		{
			var _cx = camera_get_view_x(view_get_camera(0)), _cy = camera_get_view_y(view_get_camera(0))
			var _dx = ir_x - _cx, _dy = ir_y - _cy
			if (abs(_dx) <= 4 && abs(_dy) <= 4)
			{
				carro_camara(ir_x, ir_y)
				ir = false
			}
			else carro_camara(_cx + sign(_dx) * ceil(abs(_dx) * 0.2), _cy + sign(_dy) * ceil(abs(_dy) * 0.2))
		}
	}
	if (arrastra)
	{
		if (_raton && obj_levelmanager.editor == 1) carro_arrastrar()
		else arrastra = false
	}
	carro_g_paso()
	// Al arrastrar algo por encima se aparta
	var _c = view_get_camera(0)
	var _izq = camera_get_view_x(_c) + camera_get_view_width(_c) + global.vdx - (global.carro_abierto ? 320 : 72)
	var _encima = obj_levelmanager.editor == 1 && (obj_cursor.move == 1 || obj_erase.active == 1) && obj_cursor.x > _izq - 4 && obj_cursor.x < camera_get_view_x(_c) + camera_get_view_width(_c) + global.vdx - 40 && obj_cursor.y > camera_get_view_y(_c) + camera_get_view_height(_c) + global.vdy - 26
	if (global.carro_abierto && carro_v())
	{
		_izq = camera_get_view_x(_c) + camera_get_view_width(_c) + global.vdx - 62
		_encima = obj_levelmanager.editor == 1 && (obj_cursor.move == 1 || obj_erase.active == 1) && obj_cursor.x > _izq - 4 && obj_cursor.x < _izq + 24 && obj_cursor.y > camera_get_view_y(_c) + camera_get_view_height(_c) + global.vdy - 6 - CARRO_V_ALTO
	}
	if (_encima) baja = min(30, baja + 6)
	else baja = max(0, baja - 6)
	carro_colocar()
	// Pulsar fuera la cierra
	if (global.carro_abierto && pide != 4 && !clic_fuera && mueve == 0 && !arrastra && g_pulsa == 0 && mouse_check_button_pressed(mb_left) && obj_levelmanager.editor == 1 && !point_in_rectangle(raton_x(), raton_y(), x, y, x + carro_w(), y + carro_h()))
	{
		global.carro_abierto = false
		clic_fuera = true
		mueve = 2
		mueve_t = 0
		effect_hover = 0
		carro_colocar()
	}
}

// La tarjeta 1/2 solo se apaga editando en red. Si no hay ninguna tubería, te la da para ponerla (zona_pedir_tubo)
function carro_zona_activa() { return !global.ed_red && pide != 4 }

function carro_pulsar() {
	var _mx = carro_eje()
	effect_hover = 0
	if (mueve != 0 || pide == 2 || pide == 3) exit
	if (pide == 1) zona_pedir_fin()
	if (!global.carro_abierto)
	{
		mueve = 1
		mueve_t = 0
		exit
	}
	if (pide == 4 && ((_mx >= carro_giro() && _mx < carro_giro() + 21) || (_mx >= carro_carta() && _mx < carro_carta() + 22))) exit   // (falta colocar la tubería)
	if (_mx >= carro_giro() && _mx < carro_giro() + 21) { zona_girar(); exit }   // (scr_zonas)
	if (_mx >= carro_carta() && _mx < carro_carta() + 22)
	{
		if (!global.ed_red) zona_boton()   // (scr_zonas)
		else
		{
			snd3dw_play(snd_wrong, 0, false)
			zona_cambiar()   // (avisa de que en red no se puede)
		}
		exit
	}
	if (_mx < 0) exit
	if (_mx < 19) { carro_ir(false); exit }
	var _g = carro_meta(), _p = carro_pulgar_x()
	if (_mx >= _g && _mx < _g + 16)   // al soltarla va a la meta; si se mueve, la arrastra
	{
		ir = false
		g_pulsa = 1
		g_x = _mx
		agarre = g_x - _g
		exit
	}
	if (_mx < _g)
	{
		ir = false
		arrastra = true
		agarre = CARRO_PULGAR / 2
		if (_mx >= _p && _mx <= _p + CARRO_PULGAR) agarre = _mx - _p
		carro_arrastrar()
		exit
	}
}

// El clic de fuera que cierra la barra solo la cierra: hasta que se suelta no coloca ni coge nada del nivel
function carro_tapa_clic() {
	if (!instance_exists(obj_zona_boton) || !instance_exists(obj_levelmanager) || obj_levelmanager.editor != 1) return false
	if (obj_zona_boton.pide == 2 || obj_zona_boton.pide == 3) return true   // yendo a la otra zona o eligiendo su orientación
	if (obj_zona_boton.clic_fuera && !mouse_check_button(mb_left) && !mouse_check_button_released(mb_left)) obj_zona_boton.clic_fuera = false
	// Colocando la tubería en la otra zona, la barra sigue abierta y solo tapa ella
	if (obj_zona_boton.pide == 4 && !obj_zona_boton.clic_fuera)
	{
		var _tapa = false
		with (obj_zona_boton)
			if (arrastra || g_pulsa != 0 || point_in_rectangle(raton_x(), raton_y(), x - 2, y - 2, x + carro_w() + 2, y + carro_h() + 2)) _tapa = true
		return _tapa
	}
	return global.carro_abierto || obj_zona_boton.mueve == 1 || obj_zona_boton.clic_fuera
}

// Con la barra abierta los demás botones del editor no sacan las esquinas rojas: pulsar fuera la cierra.
// (Los menús que se abren por encima sí)
function carro_sin_esquinas() {
	if (!instance_exists(obj_zona_boton) || !instance_exists(obj_levelmanager)) return false
	if (!global.carro_abierto || obj_levelmanager.editor != 1) return false
	return !instance_exists(obj_settings_panel) && !instance_exists(obj_edit_menu) && !instance_exists(obj_ventana_verificar)
}

// Y tampoco suenan ni se pulsan (desde menu_tapa): el clic solo cierra la barra. Colocando la tubería de la otra
// zona no, que entonces la barra no se cierra
function carro_tapa_boton() {
	if (object_index == obj_zona_boton || !instance_exists(obj_zona_boton) || !instance_exists(obj_levelmanager)) return false
	if (obj_levelmanager.editor != 1 || obj_zona_boton.pide != 0) return false
	return carro_sin_esquinas() || obj_zona_boton.clic_fuera
}

// Esquinas del cursor encima de un botón de la barra (como scr_anim_hover)
function carro_esquinas(_x, _y, _w, _h) {
	esquina_hover(spr_nm_buttons_hover, anim, _x, _y, 1, 1, 0, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, anim, _x + _w, _y, 1, 1, 270, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, anim, _x, _y + _h, 1, 1, 90, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, anim, _x + _w, _y + _h, 1, 1, 180, c_white, 1)
}

// Una pieza de la barra, a (_x, _y) de su esquina, con el tamaño y la transparencia de la animación
function carro_pieza(_spr, _img, _x, _y, _w, _h, _col, _a) {
	draw_sprite_ext(_spr, _img, carro_x + _x * carro_e, carro_y + _y * carro_e, _w * carro_e, _h * carro_e, 0, _col, _a * carro_a)
}

// Lo mismo por el eje de la barra: un trozo de línea de _l de largo y _g de grueso, y un dibujo entero
function carro_linea(_t, _p, _l, _g, _col) {
	if (carro_v()) carro_pieza(spr_carro_punto, 0, _p, CARRO_V_ALTO - CARRO_V_POS - _t - _l, _g, _l, _col, 1)
	else carro_pieza(spr_carro_punto, 0, _t, _p, _l, _g, _col, 1)
}
function carro_dib(_spr, _img, _t, _p, _a) {
	if (carro_v()) carro_pieza(_spr, _img, round(11 - sprite_get_width(_spr) / 2), CARRO_V_ALTO - CARRO_V_POS - _t - sprite_get_height(_spr), 1, 1, c_white, _a)
	else carro_pieza(_spr, _img, _t, _p, 1, 1, c_white, _a)
}
// Esquinas de un botón de la barra: _t y _l por el eje, _w lo que mide de ancho
function carro_marco(_t, _l, _w) {
	if (carro_v()) carro_esquinas(x + 11 - _w / 2, y + CARRO_V_ALTO - CARRO_V_POS - _t - _l, _w, _l)
	else carro_esquinas(x + _t, y + 3, _l, 16)
}

function carro_dibujar() {
	if (obj_levelmanager.editor != 1 && obj_cursor.anim_right >= 33) exit
	if (obj_editormanager.zoom != 0) exit
	zona_pedir_dibujar()   // (scr_zonas)
	zona_pedir_aviso()     // el letrero, por delante de la tubería
	autoguardar_aviso()    // (scr_ajustes2)
	var _n = (global.zona == 1) ? 1 : 0
	if (!global.carro_abierto && mueve != 2)
	{
		var _s = 1
		if (mueve == 1) _s = 1 + 0.25 * sin(pi / 2 * mueve_t / CARRO_SALTOS)
		draw_sprite_ext(spr_carro_boton, _n, x + sprite_width * (1 - _s) / 2, y + sprite_height * (1 - _s) / 2, _s, _s, 0, c_white, 1)
		if (effect_hover == 1)
		{
			anim += 0.3
			scr_anim_hover(x, y, anim, 0)
		}
		exit
	}
	// Cuánto ha salido la barra (0 a 1), y con eso su tamaño y su transparencia
	var _k = 1
	if (mueve == 1) _k = (mueve_t - CARRO_SALTOS + 1) / CARRO_ENTRA
	else if (mueve == 2) _k = 1 - mueve_t / CARRO_CRECE
	if (_k <= 0) exit
	_k = min(_k, 1)
	carro_e = 0.4 + 0.6 * _k
	carro_a = 0.3 + 0.7 * _k
	carro_x = x + carro_w() * (1 - carro_e)
	carro_y = y + carro_h() * (1 - carro_e)
	var _v = carro_v(), _z = carro_zona_activa(), _g = carro_meta(), _fin = CARRO_X0 + CARRO_ANCHO + 14
	if (_v) _fin = 116
	carro_pieza(_v ? spr_carro_panel_v : spr_carro_panel, 0, 0, 0, 1, 1, c_white, 1)
	// Lo que aún se podría alargar el nivel
	if (_g + 15 < _fin - 4)
	{
		carro_linea(_g + 15, 10, _fin - _g - 19, 2, make_colour_rgb(98, 108, 108))
		carro_linea(_fin - 4, 9, 4, 4, make_colour_rgb(98, 108, 108))
	}
	// El nivel, con rayitas desde la salida, separadas como en SMM2 (no se mueven al alargarlo: salen más)
	carro_linea(17, 9, _g - 16, 4, make_colour_rgb(214, 196, 180))
	carro_linea(17, 10, _g - 16, 2, make_colour_rgb(255, 250, 240))
	for (var _r = 18 + CARRO_RAYITA; _r < _g - 2; _r += CARRO_RAYITA) carro_linea(_r, 10, 1, 2, make_colour_rgb(150, 120, 116))
	// Salida y meta; en la zona 2, que no las tiene, círculos
	var _ss = spr_carro_s, _sg = spr_carro_g, _sq = spr_carro_g_sel
	if (global.zona == 1)
	{
		_ss = spr_carro_p
		_sg = spr_carro_p2
		_sq = spr_carro_p2_sel
	}
	carro_dib(_ss, 0, _v ? 1 : 2, 3, 1)
	if (g_pulsa != 2) carro_dib(_sg, 0, _g, 3, 1)
	carro_dib(spr_carro_pulgar, 0, carro_pulgar_x(), 6, 1)
	if (g_pulsa == 2)
	{
		// Arrastrándola: la G al revés (fondo marrón) y una flecha marrón a cada lado,
		// que van y vienen un poco todo el rato
		var _vai = round(1 + sin(current_time / 110))
		carro_dib(_sq, 0, _g, 3, 1)
		var _cen = _v ? 11 : 10, _marron = make_colour_rgb(89, 15, 16)
		for (var i = 0; i < 4; i++)
		{
			carro_linea(_g - 2 - i - _vai, _cen - 3 + i, 1, 7 - i * 2, _marron)
			carro_linea(_g + 16 + i + _vai, _cen - 3 + i, 1, 7 - i * 2, _marron)
		}
	}
	carro_dib(spr_carro_zona, _n, carro_carta() + (_v ? 0 : 1), 3, _z ? 1 : 0.35)
	// La flecha dice cómo es la zona 2; en la 1 está apagada
	var _gira = (global.zona == 1 && !global.ed_red && pide != 4), _fl = spr_carro_flecha
	if (_gira) _fl = spr_carro_flecha_h
	if (_gira && _v) _fl = spr_carro_flecha_v
	carro_dib(_fl, 0, carro_giro() + (_v ? 0 : 1), 3, 1)
	if (mueve != 0) exit
	var _mx = carro_eje(), _my = raton_y() - y
	if (_v) _my = raton_x() - x
	if (g_pulsa != 2 && !arrastra && _my >= 0 && _my < 22 && !menu_tapa(depth) && obj_editormanager.expand_open == 0)
	{
		anim += 0.3
		if (_mx >= 0 && _mx < 19) carro_marco(2, 16, 16)
		else if (_mx >= _g && _mx < _g + 16) carro_marco(_g + ((_v) ? 2 : 0), (global.zona == 1) ? 16 : 15, (global.zona == 1) ? 16 : 15)
		else if (_z && _mx >= carro_carta() && _mx < carro_carta() + 22) carro_marco(carro_carta() + (_v ? 2 : 1), _v ? 16 : 20, 20)
		else if (_gira && _mx >= carro_giro() && _mx < carro_giro() + 21) carro_marco(carro_giro() + (_v ? 2 : 1), _v ? 16 : 20, 20)
	}
}

// Al arrastrar el tirador de la salida o de la meta hasta un borde, la cámara avanza hacia ese lado (en
// obj_editormanager). Cogerlo cerca del borde no la mueve: hay que tirar un poco. Devuelve si se está arrastrando
function camara_tirador() {
	var _meta = instance_exists(obj_ground3) && obj_ground3.poder_girar == 1
	if (!_meta && !(instance_exists(obj_ground2) && obj_ground2.poder_girar == 1)) return false
	hspeed = 0
	vspeed = 0
	if (!mouse_check_button(mb_left) || zoom != 0 || expand_open != 0) return true
	var _c = view_get_camera(0), _w = camera_get_view_width(_c), _h = camera_get_view_height(_c)
	var _mx = raton_x() - camera_get_view_x(_c), _my = raton_y() - camera_get_view_y(_c)
	if (_meta)   // (la salida solo cambia de altura)
	{
		if (_mx > min(max(_w - 64, global.tirador_x + 4), _w - 4)) hspeed = 4
		else if (_mx < max(min(64, global.tirador_x - 4), 4)) hspeed = -4
	}
	if (_my > min(max(_h - 32, global.tirador_y + 16), _h - 4)) vspeed = 4
	else if (_my < max(min(48, global.tirador_y - 16), 4)) vspeed = -4
	return true
}
