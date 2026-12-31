// Letras de las versiones nativas (lo añade tools/nativo_mario.py). Las dos letras del juego van dibujadas a 4x
// (nativo/hd_droid.py) y aquí se reducen: la escala propia de la letra coloca mal draw_text en PC
function tx_k() { var _f = draw_get_font(); return (_f == fnt_web_main || _f == fnt_web_legacy) ? 0.25 : 1 }
function tx_m(_v, _k) { return (_v < 0) ? _v : _v / _k }
function tx_draw_text(_x, _y, _s) { var _k = tx_k(); draw_text_transformed(_x, _y, _s, _k, _k, 0) }
function tx_draw_text_color(_x, _y, _s, _c1, _c2, _c3, _c4, _a) { var _k = tx_k(); draw_text_transformed_color(_x, _y, _s, _k, _k, 0, _c1, _c2, _c3, _c4, _a) }
function tx_draw_text_transformed(_x, _y, _s, _xs, _ys, _ang) { var _k = tx_k(); draw_text_transformed(_x, _y, _s, _xs * _k, _ys * _k, _ang) }
function tx_draw_text_transformed_color(_x, _y, _s, _xs, _ys, _ang, _c1, _c2, _c3, _c4, _a) { var _k = tx_k(); draw_text_transformed_color(_x, _y, _s, _xs * _k, _ys * _k, _ang, _c1, _c2, _c3, _c4, _a) }
function tx_draw_text_ext(_x, _y, _s, _sep, _w) { var _k = tx_k(); draw_text_ext_transformed(_x, _y, _s, tx_m(_sep, _k), tx_m(_w, _k), _k, _k, 0) }
function tx_draw_text_ext_color(_x, _y, _s, _sep, _w, _c1, _c2, _c3, _c4, _a) { var _k = tx_k(); draw_text_ext_transformed_color(_x, _y, _s, tx_m(_sep, _k), tx_m(_w, _k), _k, _k, 0, _c1, _c2, _c3, _c4, _a) }
function tx_draw_text_ext_transformed(_x, _y, _s, _sep, _w, _xs, _ys, _ang) { var _k = tx_k(); draw_text_ext_transformed(_x, _y, _s, tx_m(_sep, _k), tx_m(_w, _k), _xs * _k, _ys * _k, _ang) }
function tx_draw_text_ext_transformed_color(_x, _y, _s, _sep, _w, _xs, _ys, _ang, _c1, _c2, _c3, _c4, _a) { var _k = tx_k(); draw_text_ext_transformed_color(_x, _y, _s, tx_m(_sep, _k), tx_m(_w, _k), _xs * _k, _ys * _k, _ang, _c1, _c2, _c3, _c4, _a) }
function tx_string_width(_s) { return string_width(_s) * tx_k() }
function tx_string_width_ext(_s, _sep, _w) { var _k = tx_k(); return string_width_ext(_s, tx_m(_sep, _k), tx_m(_w, _k)) * _k }
function tx_string_height(_s) { return string_height(_s) * tx_k() }
function tx_string_height_ext(_s, _sep, _w) { var _k = tx_k(); return string_height_ext(_s, tx_m(_sep, _k), tx_m(_w, _k)) * _k }

// Al dibujar en 4:3 o en pantalla completa sin estirar la cámara 0 está abierta (scr_suave), pero para el juego sigue
// midiendo lo de siempre, también para el ratón (lo que en la web hace tools/fix_vista.py)
global.vista_puesta = false
// (al entrar en otra sala la cámara es nueva: lo que se abrió para el ratón ya no cuenta)
function vn_sala_mira() { if (global.vn_abre && room != global.vn_sala) { global.vn_abre = false; global.vista_puesta = false } }
function vn_si(_c) { vn_sala_mira(); return global.vista_puesta && _c == view_get_camera(0) }
function vn_camera_get_view_x(_c) { vn_sala_mira(); if (global.vn_abre && _c == view_get_camera(0)) return global.vn_cx; return camera_get_view_x(_c) + (vn_si(_c) ? (camera_get_view_width(_c) - global.vista_w0) / 2 : 0) }
function vn_camera_get_view_y(_c) { vn_sala_mira(); if (global.vn_abre && _c == view_get_camera(0)) return global.vn_cy; return camera_get_view_y(_c) + (vn_si(_c) ? (camera_get_view_height(_c) - global.vista_h0) / 2 : 0) }
function vn_camera_get_view_width(_c) { return vn_si(_c) ? global.vista_w0 : camera_get_view_width(_c) }
function vn_camera_get_view_height(_c) { return vn_si(_c) ? global.vista_h0 : camera_get_view_height(_c) }
// Si se ve más de los 384x216, el sitio se saca de la interfaz, que cubre la ventana entera: así también vale para lo
// que está pegado a los bordes (el motor recorta lo que cae fuera de los 384x216)
function vn_ancha() { return (global.pant_dx > 0 || global.pant_dy > 0) && !view_get_visible(1) }
function vn_device_mouse_x(_d) {
	if (!vn_ancha()) return device_mouse_x(_d)
	var _c = view_get_camera(0), _z = vn_camera_get_view_width(_c) / global.gw
	return vn_camera_get_view_x(_c) + _z * (device_mouse_x_to_gui(_d) / display_get_gui_width() * (global.gw + 2 * global.pant_dx) - global.pant_dx)
}
function vn_device_mouse_y(_d) {
	if (!vn_ancha()) return device_mouse_y(_d)
	var _c = view_get_camera(0), _z = vn_camera_get_view_height(_c) / global.gh
	return vn_camera_get_view_y(_c) + _z * (device_mouse_y_to_gui(_d) / display_get_gui_height() * (global.gh + 2 * global.pant_dy) - global.pant_dy)
}
function vn_mouse_x() { return vn_ancha() ? vn_device_mouse_x(0) : mouse_x }
function vn_mouse_y() { return vn_ancha() ? vn_device_mouse_y(0) : mouse_y }
// Los eventos de ratón de los objetos los reparte el motor entre el Begin Step y el Step, con la cámara: mientras tanto
// se abre a todo lo que se ve (para el juego sigue midiendo lo de siempre)
global.vn_abre = false
if (!variable_global_exists("pant_dx")) { global.pant_dx = 0; global.pant_dy = 0 }   // (se leen antes de que se creen)
function vn_raton_abre() {
	if (global.vn_abre || global.vista_puesta || !vn_ancha()) exit
	if (variable_global_exists("mp_red") && global.mp_red) exit   // en red la cámara de la lógica es igual en todos: no se toca
	var _c = view_get_camera(0)
	global.vn_cx = camera_get_view_x(_c)
	global.vn_cy = camera_get_view_y(_c)
	global.vista_w0 = camera_get_view_width(_c)
	global.vista_h0 = camera_get_view_height(_c)
	var _mx = global.pant_dx * global.vista_w0 / global.gw, _my = global.pant_dy * global.vista_h0 / global.gh
	global.vn_ct = camera_get_view_target(_c)
	camera_set_view_target(_c, noone)   // (si no, se va detrás de lo que sigue con los márgenes de siempre)
	camera_set_view_size(_c, global.vista_w0 + 2 * _mx, global.vista_h0 + 2 * _my)
	// (con la cámara del final del paso anterior, que es con la que se colocaron los botones y se dibujó)
	var _hay = (global.vn_esala == room)
	camera_set_view_pos(_c, (_hay ? global.vn_ex : global.vn_cx) - _mx, (_hay ? global.vn_ey : global.vn_cy) - _my)
	global.vn_ax = camera_get_view_x(_c)
	global.vn_ay = camera_get_view_y(_c)
	global.vn_aw = camera_get_view_width(_c)
	global.vn_ah = camera_get_view_height(_c)
	global.vn_cam = _c
	global.vn_sala = room
	global.vista_puesta = true
	global.vn_abre = true
}
global.vn_esala = -1
function vn_fin_paso() {
	var _c = view_get_camera(0)
	global.vn_ex = camera_get_view_x(_c)
	global.vn_ey = camera_get_view_y(_c)
	// Estos se colocan en el paso, antes de que el motor lleve la cámara a su sitio: jugando con la pantalla ancha
	// quedaban lejos de donde se ven, y no se podían pulsar
	with (obj_creator_jugar_editar) if (instance_exists(obj_cursor))
	{
		x = global.vn_ex + 4 - obj_cursor.anim_creator - global.vdx
		y = global.vn_ey + 186 + global.vdy
	}
	with (obj_button_superado) { x = global.vn_ex + x1; y = global.vn_ey + 148 }
	global.vn_esala = room
}
function vn_fin_sala() { vn_raton_cierra(); global.vn_esala = -1 }
function vn_raton_cierra() {
	vn_sala_mira()
	if (!global.vn_abre) exit
	global.vn_abre = false
	global.vista_puesta = false
	var _c = global.vn_cam, _t = camera_get_view_target(_c)
	if (view_get_camera(0) != _c) exit   // (otra sala)
	// Si algo la ha movido o la ha hecho más grande (zoom) entre medias, se respeta
	var _q = (camera_get_view_x(_c) != global.vn_ax || camera_get_view_y(_c) != global.vn_ay)
	var _w = (camera_get_view_width(_c) != global.vn_aw) ? camera_get_view_width(_c) : global.vista_w0, _h = (camera_get_view_height(_c) != global.vn_ah) ? camera_get_view_height(_c) : global.vista_h0
	camera_set_view_size(_c, _w, _h)
	if (!_q) camera_set_view_pos(_c, global.vn_cx, global.vn_cy)
	if (real(_t) < 0) camera_set_view_target(_c, global.vn_ct)
}

// Quitar y poner los gráficos HD desde los ajustes (red_nativa/cambia_hd.h). Las letras se quedan siempre en HD
global.hd_puesto = -1
global.hd_hay = false   // (la APK de 32 bits va sin los gráficos HD: gasta menos de la mitad de memoria)
function hd_paso() {
	if (global.hd_puesto == global.hd) return 0
	global.hd_hay = (nat_mp_hd(global.hd) > 0)
	if (!global.hd_hay) global.hd = 0
	global.hd_puesto = global.hd
	return 1
}
