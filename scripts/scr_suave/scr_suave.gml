// Movimiento fino: la pantalla se dibuja a la resolución de la ventana (antes siempre a 2x) y la cámara,
// Mario, el fondo y el cursor se mueven en píxeles de la pantalla, no del juego. Es solo al dibujar: la
// lógica sigue usando la cámara y las posiciones de siempre.

function suave_iniciar() {
	global.pantalla_k = 2        // píxeles que se dibujan por cada píxel del juego (a lo ancho)
	global.pantalla_ky = 2       // y a lo alto
	global.cam_suave = false     // ahora mismo la cámara es la de dibujar
	global.cam_hud = []
	global.lienzo_d = 1          // píxeles reales de la pantalla por cada uno de la página, y dónde empieza el lienzo
	global.lienzo_x = 0
	global.lienzo_y = 0
	// Pantalla (ajustes): píxeles del juego que se ven de más a cada lado y arriba y abajo, además de los 384x216
	global.pant_dx = 0           // los que caben en el lienzo
	global.pant_dy = 0
	global.vdx = 0               // los que se están viendo de verdad (0 en los menús: ahí van franjas negras)
	global.vdy = 0
	global.vlx = 0               // de esos, los que quedan dentro del nivel (lo de fuera lo pinta obj_relleno)
	global.vly = 0
	global.vista_modo = 1
	global.vista_ant = [0, 0, 0, -1]   // vdx, vdy, ancho de la cámara y sala del paso anterior
	global.vista_puesta = false
	global.vuelta_t = -99999     // (ver vuelta_giro)
}

// La lógica sigue con sus 384x216 (así todo pasa igual que siempre); solo al dibujar la cámara se abre por los
// lados. Mientras, camera_get_view_* sigue dando los de siempre (tools/fix_vista.py) y vista_* todo lo que se ve.
function vista_x() { return camera_get_view_x(view_get_camera(0)) - global.vdx }
function vista_y() { return camera_get_view_y(view_get_camera(0)) - global.vdy }
function vista_w() { return camera_get_view_width(view_get_camera(0)) + 2 * global.vdx }
function vista_h() { return camera_get_view_height(view_get_camera(0)) + 2 * global.vdy }
// Hasta dónde se ve por la derecha y por abajo, sin pasar del final del nivel: lo que cae más allá ya no existe
function vista_der() { return max(camera_get_view_x(view_get_camera(0)) + camera_get_view_width(view_get_camera(0)), min(vista_x() + vista_w(), room_width)) }
function vista_aba() { return max(camera_get_view_y(view_get_camera(0)) + camera_get_view_height(view_get_camera(0)), min(vista_y() + vista_h(), room_height)) }
// ¿Se puede abrir aquí? Jugando y en el editor, con una sola vista. Las ventanas que lo paran todo (pausa, iniciar
// sesión, cambiar el nombre...) apagan también obj_levelmanager: con ellas sigue abierta igual
function vista_sala() {
	if (global.mj_activo || view_get_visible(1)) return false
	if (vista_menu()) return true
	if (room != rm_editor && room != rm_guardabot_play && room != rm_title) return false
	return instance_exists(obj_levelmanager) || instance_exists(obj_menu_pausa) || instance_exists(obj_iname_control)
		|| instance_exists(obj_iname_control2) || instance_exists(obj_rename_control) || instance_exists(obj_publicar_nivel)
		|| instance_exists(obj_superado_bg) || instance_exists(obj_mario_transform2) || sprite_exists(obj_persistent.back)
}
// Menús que ocupan una sala de 384x216: se abren aunque la sala no dé más de sí, y ellos pintan lo que se ve de más
function vista_menu() {
	return room == rm_course_world || room == rm_guardabot || room == rm_logo || room == rm_intro
		|| room == rm_credito || room == rm_gameover || room == rm_aniversario || room == rm_victoria
}
// Pantalla de "Jugar": los botones de las esquinas, pegados al borde de lo que se ve
function vista_anclar(_obj, _lx, _ly) {
	with (_obj)
	{
		if (!variable_instance_exists(id, "base_x")) { base_x = x; base_y = y }
		x = base_x + _lx * global.vdx
		y = base_y + _ly * global.vdy
	}
}
// Lo que rodea la sala del Guardabot: en ventanas altas, el techo y el suelo siguen hacia arriba y abajo; en las
// anchas, la pared sigue por los lados (los 8 píxeles del borde, del derecho y del revés para que casen)
function vista_guardabot() {
	var _x = camera_get_view_x(view_get_camera(0)), _y = camera_get_view_y(view_get_camera(0))
	if (global.vdy > 0)
	{
		var _h = min(ceil(global.vdy), 108)
		draw_sprite_part(bg_guardabot_ext, 0, 0, 108 - _h, 384, _h, _x, _y - _h)
		draw_sprite_part(bg_guardabot_ext, 0, 0, 108, 384, _h, _x, _y + 216)
		if (global.vdy > 108)   // más alta todavía: sigue el color del borde
		{
			draw_sprite_part_ext(bg_guardabot_ext, 0, 0, 0, 384, 1, _x, _y - global.vdy - 1, 1, global.vdy - 107, c_white, 1)
			draw_sprite_part_ext(bg_guardabot_ext, 0, 0, 215, 384, 1, _x, _y + 324, 1, global.vdy - 107, c_white, 1)
		}
	}
	for (var i = 0; i * 8 < global.vdx; i++)
	{
		if (i mod 2 == 0)
		{
			draw_sprite_part_ext(bg_guardabot, 0, 0, 0, 8, 216, _x - i * 8, _y, -1, 1, c_white, 1)
			draw_sprite_part_ext(bg_guardabot, 0, 376, 0, 8, 216, _x + 392 + i * 8, _y, -1, 1, c_white, 1)
		}
		else
		{
			draw_sprite_part_ext(bg_guardabot, 0, 0, 0, 8, 216, _x - 8 - i * 8, _y, 1, 1, c_white, 1)
			draw_sprite_part_ext(bg_guardabot, 0, 376, 0, 8, 216, _x + 384 + i * 8, _y, 1, 1, c_white, 1)
		}
	}
}
// Un fondo de 384x216 (o una franja) repetido por los lados que se ven de más
function vista_repetir(_spr, _sub, _x, _y, _esc, _arriba) {
	var _nx = ceil(global.vdx / 384), _ny = _arriba ? ceil(global.vdy / 216) : 0
	for (var i = -_nx; i <= _nx; i++)
		for (var j = -_ny; j <= _ny; j++)
			draw_sprite_ext(_spr, _sub, _x + i * 384, _y + j * 216, _esc, _esc, 0, c_white, 1)
}
// La cabecera azul de Niveles Mundiales, de lado a lado y hasta arriba
function vista_cabecera(_x, _y) {
	vista_repetir(spr_nm_bg, 0, _x, _y, 1, false)
	if (global.vdy > 0) draw_sprite_part_ext(spr_nm_bg, 0, 0, 0, 1, 1, _x - global.vdx, _y - global.vdy, 384 + 2 * global.vdx, global.vdy, c_white, 1)
}

// Pantalla completa sin límite: lo que se ve más allá del nivel. Hay dos obj_relleno: el del fondo (el color del cielo
// sigue hacia arriba y el de abajo hacia abajo; a los lados el fondo ya se repite solo) y el del suelo, que alarga
// las casillas de suelo que tocan el borde del nivel
function relleno_foto() {
	var _w = surface_get_width(application_surface), _h = surface_get_height(application_surface)
	if (!variable_global_exists("relleno_surf")) global.relleno_surf = -1
	if (surface_exists(global.relleno_surf) && (surface_get_width(global.relleno_surf) != _w || surface_get_height(global.relleno_surf) != _h)) surface_free(global.relleno_surf)
	if (!surface_exists(global.relleno_surf)) global.relleno_surf = surface_create(_w, _h)
	surface_copy(global.relleno_surf, 0, 0, application_surface)
	return global.relleno_surf
}
function relleno_fondo() {
	var _vx = vista_x(), _vy = vista_y(), _vw = vista_w(), _vh = vista_h()
	if (_vy >= -0.5 && _vy + _vh <= room_height + 0.5) exit
	var _s = relleno_foto(), _sw = surface_get_width(_s), _k = surface_get_height(_s) / _vh, _e = _vw / _sw
	if (_vy < -0.5)
		draw_surface_part_ext(_s, 0, ceil(-_vy * _k) + 1, _sw, 1, _vx, _vy, _e, -_vy + 1 / _k, c_white, 1)
	if (_vy + _vh > room_height + 0.5)
		draw_surface_part_ext(_s, 0, floor((room_height - _vy) * _k) - 2, _sw, 1, _vx, room_height - 1 / _k, _e, _vy + _vh - room_height + 2 / _k, c_white, 1)
}
function relleno_suelo() {
	var _vx = vista_x(), _vy = vista_y(), _vw = vista_w(), _vh = vista_h()
	if (_vx >= -0.5 && _vx + _vw <= room_width + 0.5 && _vy + _vh <= room_height + 0.5) exit
	var _nc = ceil(room_width / 16), _nf = ceil(room_height / 16), _m
	if (instance_exists(obj_levelmanager) && obj_levelmanager.editor == 0 && variable_global_exists("cam_suelo") && array_length(global.cam_suelo) == _nc) _m = global.cam_suelo
	else
	{
		var _guarda = variable_global_exists("cam_suelo") ? global.cam_suelo : -1
		paredes_lista()
		_m = global.cam_suelo
		if (is_array(_guarda)) global.cam_suelo = _guarda
	}
	var _s = relleno_foto(), _kx = surface_get_width(_s) / _vw, _ky = surface_get_height(_s) / _vh
	var _c0 = floor(_vx / 16), _c1 = ceil((_vx + _vw) / 16), _f1 = max(_nf - 1, ceil((_vy + _vh) / 16))
	for (var i = _c0; i <= _c1; i++)
	{
		var _ci = clamp(i, 0, _nc - 1), _col = _m[_ci], _fuera = (i != _ci)
		for (var j = _fuera ? 0 : _nf; j <= _f1; j++)
		{
			var _fj = min(j, _nf - 1)
			if (_col[_fj] != 1) continue
			var _sx = round((_ci * 16 - _vx) * _kx), _sy = round((_fj * 16 - _vy) * _ky)
			var _sw = max(1, round(16 * _kx)), _sh = max(1, round(16 * _ky))
			// Por debajo se repite la última fila; si es la única, su mitad de abajo (arriba tiene el borde de hierba)
			if (j > _fj && _col[_fj - 1] != 1)
			{
				_sh = max(1, round(8 * _ky))
				_sy += _sh
				draw_surface_part_ext(_s, _sx, _sy, _sw, _sh, i * 16, j * 16, (16 + 1 / _kx) / _sw, 8 / _sh, c_white, 1)
				draw_surface_part_ext(_s, _sx, _sy, _sw, _sh, i * 16, j * 16 + 8, (16 + 1 / _kx) / _sw, 8 / _sh, c_white, 1)
			}
			else draw_surface_part_ext(_s, _sx, _sy, _sw, _sh, i * 16, j * 16, (16 + 1 / _kx) / _sw, 16 / _sh, c_white, 1)
		}
	}
}

// Cada paso: la imagen mide justo lo que la ventana (si pasa de 1920, la mitad, un tercio...), así no hay que
// estirarla al final: sale nítida y los dibujos no cambian de forma al moverse. En móviles, teles y fuera de la
// web, 2x.
function suave_resolucion() {
	var _w = global.gw * 2, _h = global.gh * 2, _vw = window_get_width()
	if (global.vista_modo == 2 || global.vista_modo == 4) { vista_resolucion(); exit }
	global.vdx = 0
	global.vdy = 0
	global.vlx = 0
	global.vly = 0
	if ((IS_WEB || os_type == os_windows) && obj_persistent.modo_android == 0 && !global.tv_ligero && global.rendimiento == 0 && _vw >= global.gw * 1.5)
	{
		var _n = ceil(_vw / 1920)
		_w = round(_vw / _n)
		_h = round(window_get_height() / _n)
	}
	if (_w == round(global.gw * global.pantalla_k) && _h == round(global.gh * global.pantalla_ky) && surface_get_width(application_surface) == _w && surface_get_height(application_surface) == _h) exit
	global.pantalla_k = _w / global.gw
	global.pantalla_ky = _h / global.gh
	surface_resize(application_surface, _w, _h)
}

// APK: la opción de Pantalla de los ajustes, como web_fit_window en la web (1 16:9, 2 4:3, 3 estirada, 4 completa sin
// estirar). El tamaño de la vista y los toques los arregla PickMe.java
function apk_pantalla_paso() {
	static _antes = ""
	var _modo = clamp(global.w_scale, 1, 4), _dx = 0, _dy = 0, _pw = apkPantallaAncho(), _ph = apkPantallaAlto()
	if (_modo == 2) _dy = 36
	if (_modo == 4 && _pw > 0 && _ph > 0)
	{
		if (_pw / _ph > global.gw / global.gh) _dx = (global.gh * _pw / _ph - global.gw) / 2
		else _dy = (global.gw * _ph / _pw - global.gh) / 2
	}
	var _es = string(_modo) + "," + string(_dx) + "," + string(_dy)
	if (_es == _antes) exit
	_antes = _es
	global.vista_modo = _modo
	global.pant_dx = _dx
	global.pant_dy = _dy
	pantalla_gui()
	apkPantalla(_modo, _dx, _dy)
}
// Botones táctiles: cuánto se apartan hacia los bordes si se ve más de los 384x216, y ponerlos otra vez si cambia
function vk_dx() { return floor(global.vdx) }
function vk_dy() { return floor(global.vdy) }
function vk_recolocar() {
	if (modo_android != 1 || (vk_movimientos != 1 && vk_saltos != 1)) exit
	if (vk_ancho == window_get_width() && vk_lados == vk_dx() * 1000 + vk_dy()) exit
	var _mov = vk_movimientos, _sal = vk_saltos
	if (_mov == 1) { event_user(4); event_user(2) }
	if (_sal == 1) { event_user(5); event_user(3) }
}

// Lo mismo en 4:3 y en pantalla completa: la imagen mide los 384x216 más lo que se ve de más
function vista_resolucion() {
	if (window_get_width() <= 0 || window_get_height() <= 0) exit   // minimizada: mide 0, y dividir entre 0 cerraba el juego
	var _n = ceil(window_get_width() / 1920)
	var _k = window_get_width() / _n / (global.gw + 2 * global.pant_dx)
	var _ky = window_get_height() / _n / (global.gh + 2 * global.pant_dy)
	if ((!IS_WEB && os_type == os_android) || global.rendimiento == 1) { _k = 2; _ky = 2 }   // en el móvil, 2x como siempre
	if (_k <= 0 || _ky <= 0) exit
	var _ex = 0, _ey = 0, _z = 1
	if (vista_sala())
	{
		var _c = view_get_camera(0)
		_z = camera_get_view_width(_c) / global.gw   // (con el zoom del editor se ve el doble)
		if (vista_menu()) _z = 1
		// Siempre se llena la ventana entera; la cámara, eso sí, no se sale del nivel más de lo imprescindible
		_ex = global.pant_dx
		_ey = global.pant_dy
	}
	var _w = round((global.gw + 2 * _ex) * _k), _h = round((global.gh + 2 * _ey) * _ky)
	global.vdx = max(0, (_w / _k - global.gw) / 2 * _z)
	global.vdy = max(0, (_h / _ky - global.gh) / 2 * _z)
	global.vlx = global.vdx
	global.vly = global.vdy
	if (!vista_menu())
	{
		global.vlx = clamp((room_width - global.gw * _z) / 2, 0, global.vdx)
		global.vly = clamp((room_height - global.gh * _z) / 2, 0, global.vdy)
	}
	global.pantalla_k = _k
	global.pantalla_ky = _ky
	if (surface_get_width(application_surface) != _w || surface_get_height(application_surface) != _h) surface_resize(application_surface, _w, _h)
}

// En el editor, al cambiar de modo de pantalla (o el tamaño de la ventana) lo que se ve de más cambia: si la
// cámara estaba pegada a un borde del nivel, sigue pegada (al salir de 4:3 se quedaba 36 píxeles alta)
function vista_recolocar() {
	var _a = global.vista_ant, _ax = _a[0], _ay = _a[1], _aw = _a[2], _as = _a[3]
	if (room != rm_editor || !instance_exists(obj_levelmanager) || !instance_exists(obj_editormanager)) { global.vista_ant = [global.vlx, global.vly, 0, -1]; exit }
	var _c = view_get_camera(0), _w = camera_get_view_width(_c), _h = camera_get_view_height(_c)
	global.vista_ant = [global.vlx, global.vly, _w, room]
	if (_as != room || _aw != _w || obj_levelmanager.editor != 1) exit
	if (abs(_ax - global.vlx) < 0.5 && abs(_ay - global.vly) < 0.5) exit
	var _cx = camera_get_view_x(_c), _cy = camera_get_view_y(_c), _nx = _cx, _ny = _cy
	if (_cx <= _ax + 1.5) _nx = ceil(global.vlx)
	else if (_cx + _w + _ax >= room_width - 1.5) _nx = floor(room_width - _w - global.vlx)
	if (_cy + _h + _ay >= room_height - 1.5) _ny = floor(room_height - _h - global.vly)
	else if (_cy <= _ay + 1.5) _ny = ceil(global.vly)
	if (_nx == _cx && _ny == _cy) exit
	camera_set_view_pos(_c, _nx, _ny)
	with (obj_editormanager) { x += _nx - _cx; y += _ny - _cy }
}

// Para dibujar objetos: redondea a píxeles de la pantalla, menos lo que está justo en la cuadrícula. Redondeando cada
// bloque por su cuenta, entre dos bloques pegados quedaba una raya de un píxel por la que se veía el fondo
function suave(_v) {
	if (_v mod 8 == 0) return _v
	return round(_v * global.pantalla_k) / global.pantalla_k
}
function suave_y(_v) {
	if (_v mod 8 == 0) return _v
	return round(_v * global.pantalla_ky) / global.pantalla_ky
}
// Redondea siempre (la cámara, los fondos y el ratón)
function suave_c(_v) {
	return round(_v * global.pantalla_k) / global.pantalla_k
}
function suave_cy(_v) {
	return round(_v * global.pantalla_ky) / global.pantalla_ky
}

// Ratón sin redondear al píxel del juego y con la cámara que se está dibujando: mouse_x va con la del paso
// anterior, y con ella el cursor se movía al moverse la cámara. Con más vistas, el de siempre.
// (en HTML5 la posición en la ventana cuenta también la franja negra: el lienzo va centrado en la página)
function raton_x() {
	var _w = window_get_width()
	if (_w <= 0 || view_get_visible(1) || os_browser == browser_not_a_browser) return mouse_x
	var _c = view_get_camera(0)
	return camera_get_view_x(_c) + suave_c(((window_mouse_get_x() * global.lienzo_d - global.lienzo_x) / _w * (global.gw + 2 * global.pant_dx) - global.pant_dx) * camera_get_view_width(_c) / global.gw)
}
function raton_y() {
	var _h = window_get_height()
	if (_h <= 0 || view_get_visible(1) || os_browser == browser_not_a_browser) return mouse_y
	var _c = view_get_camera(0)
	return camera_get_view_y(_c) + suave_cy(((window_mouse_get_y() * global.lienzo_d - global.lienzo_y) / _h * (global.gh + 2 * global.pant_dy) - global.pant_dy) * camera_get_view_height(_c) / global.gh)
}

// "Cámara horizontal invertida" de la 3.6.0: la cámara se adelanta a Mario hacia donde corre.
// (fórmula leída de obj_levelmanager/Step_0 de la 3.6.0: dos seguimientos lentos al 12 %; lo que se retrasa la
// mirada, con tope de 50, se suma por delante multiplicado por 2 * (1 + offset), con offset de 0 a 1.5)
// Si Mario muere, la cámara se queda quieta donde estaba (antes perdía de golpe lo adelantado y daba un tirón)
// Igual mientras Mario está dentro de una tubería o una puerta y no hay a quién seguir (se saltaba las paredes)
function camara_quieta() {
	if (editor != 0 || global.mj_activo || instance_exists(follow) || cam_listo == 0) return false
	return instance_exists(obj_deadmario) || (!instance_exists(obj_autoscroll) && fallow_mario != 1)
}
function camara_adelantar() {
	if (camara_quieta()) { x = cam_fin; cam_listo = 2; exit }
	if (cam_listo == 2) cam_listo = 0
	if (editor != 0 || global.mj_activo || !instance_exists(follow)) { cam_listo = 0; cam_mezcla = 0; exit }
	var _fx = follow.x
	// Al empezar o tras un salto grande (tuberías, puertas) se coloca de golpe, como hace el telón del original
	if (!cam_listo || abs(_fx - cam_normal) > 300) { cam_listo = 1; cam_normal = _fx; cam_mira = _fx; cam_desv = 0 }
	cam_normal += (_fx - cam_normal) * 0.12
	cam_mira += (_fx - cam_mira) * 0.12
	cam_desv = clamp(lerp(cam_desv, _fx - cam_mira, 0.25), -50, 50)
	cam_mezcla = lerp(cam_mezcla, global.camara_invertida ? 1 : 0, 0.2)
	if (cam_mezcla < 0.001) cam_mezcla = 0   // apagada también sigue a Mario al 12 %, como la 3.6.0
	if (cam_mezcla > 0.999) cam_mezcla = 1
	if (instance_exists(obj_autoscroll) || fallow_mario == 1) exit
	cam_base = x
	cam_adel = 1
	x = cam_normal + cam_desv * 2 * (1 + global.camara_offset * 1.5) * cam_mezcla
}

// Como en la 3.6.0 V2: la cámara invertida solo cambia lo que se ve. Los objetos se despiertan, disparan y desaparecen
// según la cámara normal, para que los niveles se comporten igual en los dos modos.
// global.cam_dif: cuánto se separa la vista de donde estaría la cámara normal (0 con la cámara normal)
function logica_x() { return vista_x() - global.cam_dif }
function logica_der() { return vista_der() - global.cam_dif }
function camara_dif() {
	if (camara_quieta()) exit
	if (editor != 0 || global.mj_activo || cam_mezcla == 0 || !instance_exists(follow) || instance_exists(obj_autoscroll) || fallow_mario == 1) { global.cam_dif = 0; exit }
	var _w = camera_get_view_width(view_get_camera(0)) / 2, _a = _w + global.vlx, _b = max(_a, room_width - _w - global.vlx)
	var _n = (cam_min > cam_max) ? (cam_min + cam_max) / 2 : clamp(clamp(cam_normal, _a, _b), cam_min, cam_max)
	global.cam_dif = round(clamp(x, _a, _b)) - round(clamp(_n, _a, _b))
}
// Tras despertar lo cercano a la cámara normal: la decoración que se ve y, si la vista se separa mucho, lo que hay más
// allá. Eso último sigue dormido (solo se dibuja): si se moviera, no llegaría igual que con la cámara normal.
function camara_dormidos() {
	global.cam_dorm = []
	var _l = logica_x(), _v = vista_x(), _w = vista_w(), _a = _l - 128, _b = _l + _w + 128
	var _x0 = max(_a, min(_l, _v) - 32), _x1 = min(_b, max(_l, _v) + _w + 32)
	instance_activate_region(_x0, (vista_y() - 32), _x1 - _x0, ((vista_h() + 32) + 32), true)
	if (abs(global.cam_dif) <= 112) exit
	if (global.cam_dif > 0) { _x0 = _b; _x1 = _v + _w + 16 }
	else { _x0 = _v - 16; _x1 = _a }
	if (_x1 <= _x0) exit
	instance_activate_region(_x0, -96, _x1 - _x0, room_height + 192, true)
	with (obj_deactivation) camara_dormir(_a, _b)
	with (obj_platform_parent) camara_dormir(_a, _b)
}
function camara_dormir(_a, _b) {
	if (bbox_right >= _a && bbox_left <= _b) exit
	if (visible && sprite_index >= 0) array_push(global.cam_dorm, [sprite_index, image_index, x, y, image_xscale, image_yscale, image_angle, image_blend, image_alpha])
	instance_deactivate_object(id)
}
function camara_dormidos_dibujar() {
	for (var _i = 0; _i < array_length(global.cam_dorm); _i++)
	{
		var _d = global.cam_dorm[_i]
		draw_sprite_ext(_d[0], _d[1], _d[2], _d[3], _d[4], _d[5], _d[6], _d[7], _d[8])
	}
}

// ---- La cámara se para contra las paredes ----
// Pared: una columna de casillas de suelo o de bloques (los que se rompen, mientras sigan ahí) que tapa la pantalla de arriba abajo, sin ningún hueco a la
// vista. La cámara se queda con media pared en el borde, sin enseñar lo que hay detrás.
// global.cam_suelo[columna][fila]: dónde hay suelo; se apunta al empezar a jugar (luego las piezas lejanas se desactivan)
function paredes_lista() {
	var _w = ceil(room_width / 16), _h = ceil(room_height / 16), _m = array_create(_w, 0)
	for (var i = 0; i < _w; i++) _m[i] = array_create(_h, 0)
	with (obj_ground)
	{
		var _c = round(x / 16), _f = round(y / 16)
		if (_c >= 0 && _c < _w && _f >= 0 && _f < _h) _m[_c][_f] = 1
	}
	with (obj_rock_res)
	{
		var _c2 = floor((bbox_left + 8) / 16), _f2 = floor((bbox_top + 8) / 16)
		if (_c2 >= 0 && _c2 < _w && _f2 >= 0 && _f2 < _h) _m[_c2][_f2] = 1
	}
	// Bloques que se pueden romper o abrir: 2 (se mira cada vez si siguen ahí). objeto, tamaño en casillas
	var _l = [[obj_block_res, 1], [obj_block_gold_res, 1], [obj_qblock_res, 1], [obj_ice_res, 1], [obj_noteblock_res, 1], [obj_noteblock_s_res, 1], [obj_musicblock_res, 1], [obj_onoffblock_res, 1], [obj_onoffblock2_res, 1], [obj_pinchos_res, 1], [obj_base_res, 2], [obj_pipebase_res, 2], [obj_coin_res, 1]]
	for (var k = 0; k < array_length(_l); k++)
	{
		var _o = _l[k], _t = _o[1]
		with (_o[0])
		{
			var _c3 = round(x / 16), _f3 = round(y / 16)
			for (var a = 0; a < _t; a++) for (var b = 0; b < _t; b++)
				if (_c3 + a >= 0 && _c3 + a < _w && _f3 + b >= 0 && _f3 + b < _h) paredes_poner(_m, _c3 + a, _f3 + b, (_o[0] == obj_coin_res) ? 12 : 2)   // (12 = hueco: las monedas solo cuentan con el P, cuando son ladrillos)
		}
	}
	with (obj_ground2) paredes_suelo(_m, _w, _h)
	with (obj_ground3) paredes_suelo(_m, _w, _h)
	global.cam_suelo = _m
}
// El suelo del inicio y el de la meta son una sola pieza grande
function paredes_suelo(_m, _w, _h) {
	var _c0 = max(0, floor(x / 16)), _c1 = min(_w, floor(x / 16) + size_x)
	var _f0 = max(0, floor(y / 16)), _f1 = min(_h, floor(y / 16) + size_y)
	for (var i = _c0; i < _c1; i++) for (var j = _f0; j < _f1; j++) paredes_poner(_m, i, j, 1)
}
function paredes_poner(_m, _i, _j, _v) {
	var _col = _m[_i]
	_col[@ _j] = _v
	return 1
}
// ¿Sigue tapada esa casilla? Las de bloques (2 o más) cuentan los pasos que llevan sin él: un golpe o un giro no abren
function pared_llena(_m, _c, _j) {
	var _col = _m[_c], _v = _col[_j]
	if (_v < 2) return _v == 1
	var _px = _c * 16 + 8, _py = _j * 16 + 8
	if (collision_point(_px, _py, obj_solid, false, true) || collision_point(_px, _py, obj_physicssolid, false, true) || collision_point(_px, _py, obj_flipblock_anim, false, true)) _v = 2
	else _v = min(_v + 1, 12)
	_col[@ _j] = _v
	return _v < 12
}
// Primera columna que es pared desde _c hacia _dir (-1 si no hay ninguna cerca)
function pared_buscar(_c, _dir, _f0, _f1, _n) {
	var _m = global.cam_suelo, _w = array_length(_m)
	repeat (_n)
	{
		if (_c < 0 || _c >= _w) return -1
		var _j = _f0
		while (_j <= _f1 && pared_llena(_m, _c, _j)) _j++
		if (_j > _f1) return _c
		_c += _dir
	}
	return -1
}
// En obj_levelmanager, con la cámara ya colocada en su sitio. cam_par: 0 empieza el nivel, 1 jugando, 2 recién salido
// de una tubería a otra zona
function camara_paredes() {
	if (camara_quieta()) { cam_par = 2; exit }   // (al volver Mario se coloca ya contra la pared)
	if (editor != 0 || global.mj_activo || !instance_exists(follow) || !variable_global_exists("cam_suelo") || instance_exists(obj_autoscroll) || fallow_mario == 1)
	{
		cam_corr = 0; cam_salto = 0; cam_ver = 0; cam_min = -1000000; cam_max = 1000000
		if (editor != 0) cam_par = 0
		exit
	}
	var _des = clamp(x, 192, max(192, room_width - 192)), _med = vista_w() / 2, _ct = 0
	var _nf = array_length(global.cam_suelo[0])
	var _f0 = clamp(floor((vista_y() + 8) / 16), 0, _nf - 1), _f1 = clamp(floor((vista_y() + vista_h() - 9) / 16), 0, _nf - 1)
	var _c = floor(follow.x / 16), _n = ceil(_med / 8) + 2
	var _pd = pared_buscar(_c + 1, 1, _f0, _f1, _n), _pi = pared_buscar(_c - 1, -1, _f0, _f1, _n)
	var _max = (_pd >= 0) ? _pd * 16 + 8 - _med : 1000000, _min = (_pi >= 0) ? _pi * 16 + 8 + _med : -1000000
	cam_min = _min; cam_max = _max
	if (_min > _max) _ct = (_min + _max) / 2 - _des   // entre dos paredes más juntas que la pantalla: en medio
	else _ct = clamp(_des, _min, _max) - _des
	var _tele = (cam_par == 2 || abs(follow.x - cam_seg) > 48)   // una puerta o una tubería
	if (cam_par == 0)
	{
		// Si al empezar ya se ve lo de detrás de una pared, se sigue viendo (pero la cámara no va más allá)
		cam_ver = 1
		cam_salto = -_ct
	}
	else if (_tele) { cam_ver = 0; cam_salto = 0 }
	else if (abs(_ct - cam_corr) > abs(_des - cam_des) + 1)   // aparece o desaparece una pared (rota): sin tirones
	{
		cam_paso = 0
		cam_ver = 0
		cam_salto -= _ct - cam_corr
	}
	if (cam_ver)
	{
		cam_salto = (_ct < 0) ? clamp(cam_salto, 0, -_ct) : clamp(cam_salto, -_ct, 0)
		if (cam_salto == 0) cam_ver = 0
	}
	else
	{
		cam_paso += 0.15   // arranca despacio y frena al llegar
		cam_salto -= sign(cam_salto) * min(abs(cam_salto) * 0.1, cam_paso)
		if (abs(cam_salto) < 0.3) cam_salto = 0
	}
	cam_par = 1
	cam_corr = _ct
	cam_des = _des
	cam_seg = follow.x
	if (_ct + cam_salto == 0) exit
	if (cam_adel == 0) { cam_base = x; cam_adel = 1 }
	x = _des + _ct + cam_salto
}

// En obj_levelmanager, antes de redondear su posición: la misma cámara, sin redondeos acumulados
function camara_fina() {
	if (camara_quieta()) exit
	cam_fin = x
	if (global.mj_activo || !instance_exists(follow)) { fino_x = round(x); fino_y = round(y); exit }
	var _lx = round(x), _ly = round(y)
	if (instance_exists(obj_autoscroll) || fallow_mario == 1 || cam_adel != 0) fino_x = x
	else fino_x = clamp(fino_x + (follow.x - fino_x) * 0.2, _lx - 2.5, _lx + 2.5)
	if (abs(y - (follow.y + 32)) < 0.01 || abs(y - (follow.y - 8)) < 0.01) fino_y = y
	else fino_y = clamp(fino_y + (y - fino_y) * 0.35, _ly - 1.5, _ly + 1.5)
	if (abs(fino_y - _ly) < 0.05) fino_y = _ly
}

// Pre-Draw: la cámara cae siempre en un píxel exacto de la pantalla; jugando, además, sin redondear a los del
// juego. (Con la iluminación de noche no: su superficie se prepara en el paso con la cámara redondeada.)
function camara_suave_poner() {
	if (global.cam_suave || global.mj_activo) exit
	var _m = instance_exists(obj_levelmanager) ? instance_find(obj_levelmanager, 0) : noone
	if (_m == noone && global.vdx == 0 && global.vdy == 0) exit
	var _c = view_get_camera(0), _t = camera_get_view_target(_c)
	if (real(_t) < 0) _t = noone   // (en PC y Android, sin objetivo es -1, que además es "self": la cámara se iba a la esquina)
	var _w = camera_get_view_width(_c), _h = camera_get_view_height(_c)
	if (_w <= 0 || _h <= 0) exit
	var _cx = camera_get_view_x(_c), _cy = camera_get_view_y(_c)
	// El motor mueve la cámara hacia su objetivo después de este evento, y aquí se le quita: hay que seguirlo a
	// mano o la cámara se queda clavada (pasaba en el editor al mover a Mario)
	if (_t != noone && instance_exists(_t))   // (también mientras el zoom crece o encoge)
	{
		var _bx = min(camera_get_view_border_x(_c), _w / 2), _by = min(camera_get_view_border_y(_c), _h / 2)
		var _tx = floor(_t.x), _ty = floor(_t.y)
		if (_tx - _bx < _cx) _cx = _tx - _bx
		if (_tx + _bx > _cx + _w) _cx = _tx + _bx - _w
		if (_ty - _by < _cy) _cy = _ty - _by
		if (_ty + _by > _cy + _h) _cy = _ty + _by - _h
	}
	var _mx0 = global.vdx, _my0 = global.vdy   // lo que se ve de más tampoco se sale del nivel
	var _lx0 = global.vlx, _ly0 = global.vly
	var _mx = max(_lx0, room_width - _w - _lx0), _my = max(_ly0, room_height - _h - _ly0)
	if (!vista_menu() && (_mx0 > 0 || _my0 > 0 || (_t != noone && instance_exists(_t))))
	{
		_cx = clamp(_cx, _lx0, _mx)
		_cy = clamp(_cy, _ly0, _my)
	}
	var _x = suave_c(_cx - _mx0) + _mx0, _y = suave_cy(_cy - _my0) + _my0
	global.cam_lx = _cx
	global.cam_ly = _cy
	if (_m != noone && _m.editor == 0 && variable_instance_exists(_m, "fino_x") && !instance_exists(obj_lighting) && _t != noone
		&& camera_get_view_border_x(_c) * 2 >= _w && camera_get_view_border_y(_c) * 2 >= _h)
	{
		var _lx = clamp(floor(_m.x) - _w / 2, _lx0, _mx), _ly = clamp(floor(_m.y) - _h / 2, _ly0, _my)
		var _fx = suave_c(clamp(_m.fino_x - _w / 2, _lx0, _mx) - _mx0) + _mx0, _fy = suave_cy(clamp(_m.fino_y - _h / 2, _ly0, _my) - _my0) + _my0
		if (abs(_fx - _lx) <= 4 && abs(_fy - _ly) <= 4)
		{
			global.cam_lx = _lx
			global.cam_ly = _ly
			_x = _fx
			_y = _fy
		}
	}
	if (_x == _cx && _y == _cy && _mx0 == 0 && _my0 == 0) exit
	// Los botones que se colocan en el paso según la cámara van con ella
	var _dx = _x - camera_get_view_x(_c), _dy = _y - camera_get_view_y(_c)
	var _os = [obj_creator_jugar_editar, obj_toast, obj_silbido, obj_button_home, obj_play_screen, obj_button_superado]
	global.cam_hud = []
	for (var i = 0; i < array_length(_os); i++)
		with (_os[i])
		{
			array_push(global.cam_hud, [id, x, y])
			x += _dx
			y += _dy
		}
	global.cam_objetivo = _t
	camera_set_view_target(_c, noone)
	camera_set_view_pos(_c, _x - _mx0, _y - _my0)
	if (_mx0 > 0 || _my0 > 0)
	{
		camera_set_view_size(_c, _w + 2 * _mx0, _h + 2 * _my0)
		if (IS_WEB) web_vista(_mx0, _my0)
		global.vista_puesta = true
		global.vista_w0 = _w
		global.vista_h0 = _h
	}
	global.cam_suave = true
}

// Post-Draw: todo vuelve a su sitio para la lógica
function camara_suave_quitar() {
	if (!global.cam_suave) exit
	global.cam_suave = false
	var _c = view_get_camera(0)
	if (global.vista_puesta)
	{
		if (IS_WEB) web_vista(0, 0)
		global.vista_puesta = false
		camera_set_view_size(_c, global.vista_w0, global.vista_h0)
	}
	camera_set_view_pos(_c, global.cam_lx, global.cam_ly)
	camera_set_view_target(_c, global.cam_objetivo)
	for (var i = 0; i < array_length(global.cam_hud); i++)
	{
		var _h = global.cam_hud[i]
		if (instance_exists(_h[0]))
		{
			var _q = _h[0]
			_q.x = _h[1]
			_q.y = _h[2]
		}
	}
	global.cam_hud = []
}
// Sombras: qué hace cada tipo de objeto, jugando (sombra_ju) y en el editor (sombra_ed). 0 = no hace sombra, 1 = normal,
// 2 = se dibuja a su manera (ver obj_sombras), 3 = suelo. Se prepara una vez, al arrancar
function sombra_tablas() {
	global.sombra_ed = []
	global.sombra_ju = []
	for (var _o = 0; object_exists(_o); _o++)
	{
		var _e = (object_is_ancestor(_o, obj_parent_resource) || _o == obj_ground2 || _o == obj_mario_editor)
		var _j = (_o != obj_levelmanager && _o != obj_editormanager)
		// Ni las decoraciones, ni el cursor, ni los efectos de los sonidos (el de la N64 y demás se dibujan sobre la pantalla)
		if (object_is_ancestor(_o, obj_decoracion_parent) || _o == obj_cursor || _o == obj_efecto_sonido || object_is_ancestor(_o, obj_efecto_sonido)
			|| _o == obj_efecto_musica || object_is_ancestor(_o, obj_efecto_musica) || _o == obj_efecto_musica_bonus
			|| _o == obj_effect_touch || _o == obj_effect_link)
		{
			_e = false
			_j = false
		}
		var _t = 1
		if (_o == obj_key_fallow || _o == obj_marioU || _o == obj_mario_editor || _o == obj_tuberia || _o == obj_tuberia_res || _o == obj_serpiente) _t = 2
		if (_o == obj_modelbgo || _o == obj_modelsolid || _o == obj_modelbgo_dec || _o == obj_ground || _o == obj_ground2 || _o == obj_ground3) _t = 3
		global.sombra_ed[_o] = _e ? _t : 0
		global.sombra_ju[_o] = _j ? _t : 0
	}
}

/// Sombra de los objetos que se dibujan por piezas (se llama dentro de cada uno, desde obj_sombras). Devuelve si ya la ha hecho
function sombra_piezas() {
	var _o = object_index, _i, _k, _s, _n
	if (yo_sombra()) return true
	if (meta_3dw_sombra()) return true
	if (ideas_sombra()) return true
	if (_o == obj_tubot_res) { tubot_pinta(spr_3dw_tubot, pz, x_draw - x + 3, y_draw - y + 3, c_black, 0.6 * m_alpha); return true }
	if (_o == obj_tubot) { tubot_pinta(spr_3dw_tubot, pz, 3, 3, c_black, 0.6); return true }
	if (_o == obj_tubot_luz) return true
	if (_o == obj_keyflip)   // se gira con Mario (cogido_dibujar)
	{
		draw_sprite_ext(sprite_index, image_index, suave(x) + 3 + ((mira < 0) ? 16 : 0), y + 3, mira, 1, 0, c_black, 0.4 * image_alpha)
		return true
	}
	if (_o == obj_cinta || _o == obj_cinta_switch)
	{
		if (inc != 0)
		{
			cinta_inc_pinta(cinta_inc_spr(0), inc, size_x, x + 3, y + 3, floor(image_index), c_black, 0.4 * image_alpha)
			return true
		}
		for (_i = 0; _i < size_x; _i++)
		{
			_s = sprite2
			if (_i == 0) _s = sprite1
			else if (_i == size_x - 1) _s = sprite3
			sombra_pieza(_s, image_index, x + _i * 16, y)
		}
		return true
	}
	if (_o == obj_plataforma || _o == obj_plataforma_blue)
	{
		if (_o == obj_plataforma_blue && wings == 1)
		{
			sombra_pieza(sprite_wings, anim, x - 8, y - 20)
			sombra_pieza(sprite_wings, anim, x + size_x * 16 + 8, y - 20, -1)
		}
		sombra_fila(sprite, size_x, x, y)
		return true
	}
	if (_o == obj_platform_help)
	{
		for (_i = 0; _i < image_xscale; _i++) sombra_pieza(sprite_index, image_index, x + _i * 16, y)
		return true
	}
	if (_o == obj_vine_green)
	{
		if (arbol_3dw()) { arbol_sombra(x, y, size_y); return true }
		for (_i = 0; _i < size_y; _i++)
		{
			_k = 1
			if (_i == 0 && !(place_meeting(x, y - 16, obj_modelsolid) && !place_meeting(x, y, obj_modelsolid))) _k = 0
			else if (_i > 0 && _i == size_y - 1 && !(place_meeting(x, y + 16, obj_modelsolid) && !place_meeting(x, y, obj_modelsolid))) _k = 2
			sombra_pieza(sprite, _k, x, y + _i * 16)
		}
		return true
	}
	if (_o == obj_bullebill_base || _o == obj_bullebill_base_red)
	{
		_s = (_o == obj_bullebill_base) ? sprites : sprite
		for (_i = 0; _i < size_y; _i++) sombra_pieza(_s, min(_i, 2), x, y + _i * 16)
		return true
	}
	// En el editor
	if ((_o == obj_cinta_res || _o == obj_cinta_on_res) && size_y > 3)
	{
		cinta_inc_pinta(cinta_inc_spr(0), cinta_inc(size_y), size_x, x_draw + 3, y_draw + 3, 0, c_black, 0.4 * image_alpha)
		return true
	}
	if (_o == obj_cinta_res)
	{
		_k = (direct_t == 1) ? 0 : 3
		sombra_fila(sprite_index, size_x, x_draw, y_draw, _k)
		return true
	}
	if (_o == obj_cinta_on_res)
	{
		for (_i = 0; _i < size_x; _i++)
		{
			_k = (direct_t == 1) ? 2 : 1
			if (_i == 0) _k = 0
			else if (_i == size_x - 1) _k = 3
			sombra_pieza(sprite_index, _k, x_draw + _i * 16, y_draw)
		}
		return true
	}
	if (_o == obj_platform_res) { sombra_fila(sprite_index, size_x, x_draw, y_draw + riel_plat_bajar_res()); return true }
	if (_o == obj_platform_blue_res || _o == obj_puente_res) { sombra_fila(sprite_index, size_x, x_draw, y_draw); return true }
	if (_o == obj_bullebill_base_res || _o == obj_bullebill_base_red_res)
	{
		for (_i = 0; _i < size_y; _i++) sombra_pieza(sprite_index, min(_i, 2), x_draw, y_draw + _i * 16)
		return true
	}
	if (_o == obj_koopaling)
	{
		if (est != -1) kp_pintar(3, 3, c_black, 0.4 * image_alpha)
		return true
	}
	if (_o == obj_koop_bala)
	{
		kb_pintar(3, 3, c_black, 0.4 * image_alpha)
		return true
	}
	if (object_is_ancestor(_o, obj_koop_res))
	{
		kp_res_pinta(x_draw + 3, y_draw + 3, c_black, 0.4 * image_alpha)
		return true
	}
	if (_o == obj_spiketop || _o == obj_pezhueso)
	{
		draw_sprite_ext(sprite_index, image_index, x + 3, y + 8 * esc + 3, direct * esc, esc, ang, c_black, 0.4 * image_alpha)
		return true
	}
	if (_o == obj_spiketop_res || _o == obj_pezhueso_res)
	{
		e2_res_pinta(_o == obj_pezhueso_res, x_draw + 3, y_draw + 3, c_black, 0.4 * image_alpha)
		return true
	}
	if (_o == obj_balancin_res)
	{
		sombra_pieza(balancin_sprite(), clamp(elem, 3, 15) - 3, x_draw + elem * 8, y_draw + 8)
		return true
	}
	if (_o == obj_balancin)   // la tabla girada (su sprite es solo el rectángulo para chocar) y lo que el eje asoma por debajo
	{
		draw_sprite_ext(balancin_sprite(), clamp(ancho div 16, 3, 15) - 3, x + 3, y + 3, 1, 1, ang, c_black, 0.4 * image_alpha)
		var _r = [5, 4, 3, 2]   // media anchura del eje en cada fila bajo el centro
		if (global.apariencia == 1) { if (en_riel) _r = [7, 7, 6, 6, 5, 3]; else _r = [5, 5, 4, 3] }
		else if (global.apariencia == 2) { if (en_riel) _r = [8, 8, 8, 8, 8, 7]; else _r = [6, 6, 5, 5, 4, 2] }
		else if (global.apariencia == 3) _r = [6, 6, 5, 4, 3]
		else if (en_riel) _r = [5, 5, 5, 4, 3]
		var _c = dcos(ang), _n = dsin(ang), _w = 0, _v = 0
		for (_i = (global.apariencia == 3) ? 0 : 1; _i < array_length(_r); _i++)
		{
			_w = _r[_i]
			_v = _i + 1
			draw_sprite_ext(spr_carro_punto, 0, x + 3 - _w * _c + _v * _n, y + 3 + _w * _n + _v * _c, _w * 2, 1, ang, c_black, 0.4 * image_alpha)
		}
		return true
	}
	if (_o == obj_serpiente_res)
	{
		for (_i = 0; _i < elem mod 100; _i++) sombra_pieza(serp_sprite(), 0, x_draw + _i * 16, y_draw)
		return true
	}
	if (_o == obj_serpiente)
	{
		if (estado != 3) for (_i = 0; _i <= largo; _i++) sombra_pieza(serp_sprite(), 0, pz[_i][0], pz[_i][1] + cae[_i])
		return true
	}
	if (_o == obj_pokey_res)
	{
		for (_i = 0; _i < size_y; _i++) sombra_pieza(sprite_index, min(_i, 1), x_draw, y_draw + _i * 16)
		return true
	}
	if (_o == obj_vine_res)
	{
		if (arbol_3dw()) { arbol_sombra(x_draw, y_draw, size_y); return true }
		for (_i = 0; _i < size_y; _i++)
		{
			_k = 1
			if (_i == 0) _k = 0
			else if (_i == size_y - 1) _k = 2
			sombra_pieza(sprite_index, _k, x_draw, y_draw + _i * 16)
		}
		return true
	}
	if (_o == obj_mushroom_platform_res)
	{
		sombra_fila(sprite_index, size_x, x_draw, y_draw)
		_n = x_draw + size_x * 8
		for (_i = 1; _i < size_y; _i++)
		{
			_k = (_i == 1) ? 0 : 3
			if (size_y mod 2 == 1) sombra_pieza(sprite_index, 3 + _k, _n - 8, y_draw + _i * 16)
			else
			{
				sombra_pieza(sprite_index, 4 + _k, _n - 16, y_draw + _i * 16)
				sombra_pieza(sprite_index, 5 + _k, _n, y_draw + _i * 16)
			}
		}
		return true
	}
	return false
}

function sombra_pieza(_s, _k, _x, _y, _ex = 1) {
	draw_sprite_ext(_s, _k, _x + 3, _y + 3, _ex, 1, 0, c_black, 0.4 * image_alpha)
}

/// Fila de piezas: principio, medio y final a partir de _b
function sombra_fila(_s, _n, _x, _y, _b = 0) {
	for (var _i = 0; _i < _n; _i++)
	{
		var _k = _b + 1
		if (_i == 0) _k = _b
		else if (_i == _n - 1) _k = _b + 2
		sombra_pieza(_s, _k, _x + _i * 16, _y)
	}
}
// La rueda del ratón mueve las listas poco a poco: _c, el nombre de la lista; _s, dónde está; _d, lo que se pide; _max, el tope
function lista_rueda(_c, _s, _d, _max) {
	if (!variable_instance_exists(id, "rs_c")) { rs_c = ""; rs_p = 0 }
	if (rs_c != _c || mouse_check_button_pressed(mb_left)) { rs_c = _c; rs_p = 0 }
	rs_p += _d
	if (rs_p == 0) return _s
	var _k = max(1, global.pantalla_ky), _m = round(rs_p * 0.22 * _k) / _k   // (a píxeles enteros de la pantalla)
	if (_m == 0 || abs(rs_p) <= 1 / _k) _m = (abs(rs_p) <= 1 / _k) ? rs_p : sign(rs_p) / _k
	rs_p -= _m
	var _n = clamp(_s + _m, 0, _max)
	if (_n != _s + _m) rs_p = 0
	return _n
}
// Lo que hay que mover un texto con fa_middle para que quede de verdad en el medio (la letra en HD cae más abajo)
function texto_dy() { return -2.5 }   // (igual con la letra normal y con la HD: las dos tienen la línea de base en el mismo sitio)
// ¿Se escribe con el teclado del móvil? En un móvil o tableta, y en cualquier pantalla que se acabe de tocar con el dedo
function teclado_movil() {
	if (obj_persistent.modo_android == 1) return true
	if (IS_WEB) return (web_toco_dedo() == 1)
	return false
}

// ---------- Subterráneo de noche: el nivel se ve del revés, como en Super Mario Maker 2 ----------
// Es solo dibujo: se le da la vuelta a lo ya dibujado y encima van el marcador y los botones, del derecho. Los choques
// y la red no se enteran, y en los mandos se cambian arriba y abajo (mj_vuelta). Lo hace obj_vuelta (por delante del nivel y por detrás de lo demás)
function vuelta_es() {
	if (global.bg_level != "underground" || global.modo_noche != 1) return false
	if (room != rm_editor && room != rm_guardabot_play) return false
	return !instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0
}
// Dónde se ve una altura del nivel
function vuelta_y(_y) { return vuelta_es() ? 2 * vista_y() + vista_h() - _y : _y }
function vuelta_dibujar() {
	var _ed = instance_exists(obj_levelmanager) ? obj_levelmanager.editor : ed_antes
	var _es = vuelta_es()
	// Al pasar de editar a jugar (y al volver) gira con su animación y su sonido; al cambiar de zona, sin más, que ya hay telón
	if (room == rm_editor && _ed != ed_antes && _es != es_antes)
	{
		global.vuelta_t = current_time
		snd3dw_play(snd_vuelta, 0, false)
	}
	ed_antes = _ed
	es_antes = _es
	if (!_es) exit
	var _s = relleno_foto(), _k = surface_get_width(_s) / (global.gw * 2), _ky = surface_get_height(_s) / (global.gh * 2)
	gpu_set_blendenable(false)
	if (view_get_visible(1))   // pantalla dividida: cada cuadro el suyo
	{
		var _c = view_get_camera(view_current), _rx = view_get_xport(view_current) * _k, _ry = view_get_yport(view_current) * _ky, _rw = view_get_wport(view_current) * _k, _rh = view_get_hport(view_current) * _ky
		var _vw = camera_get_view_width(_c), _vh = camera_get_view_height(_c)
		draw_surface_part_ext(_s, _rx, _ry, _rw, _rh, camera_get_view_x(_c), camera_get_view_y(_c) + _vh, _vw / _rw, -_vh / _rh, c_white, 1)
	}
	else draw_surface_ext(_s, vista_x(), vista_y() + vista_h(), vista_w() / surface_get_width(_s), -vista_h() / surface_get_height(_s), 0, c_white, 1)
	gpu_set_blendenable(true)
	with (obj_levelmanager) event_user((global.apariencia == 3) ? 10 : 9)   // el marcador
}
// La animación: de -1 (como estaba) a 1 (del revés), frenando. Medida fotograma a fotograma en Super Mario Maker 2
function vuelta_giro() {
	var _t = (current_time - global.vuelta_t) / 530
	if (_t < 0 || _t >= 1) return 1
	return 1 - 2 * sqr(1 - _t)
}
