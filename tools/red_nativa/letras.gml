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
function vn_si(_c) { return global.vista_puesta && _c == view_get_camera(0) }
function vn_camera_get_view_x(_c) { return camera_get_view_x(_c) + (vn_si(_c) ? (camera_get_view_width(_c) - global.vista_w0) / 2 : 0) }
function vn_camera_get_view_y(_c) { return camera_get_view_y(_c) + (vn_si(_c) ? (camera_get_view_height(_c) - global.vista_h0) / 2 : 0) }
function vn_camera_get_view_width(_c) { return vn_si(_c) ? global.vista_w0 : camera_get_view_width(_c) }
function vn_camera_get_view_height(_c) { return vn_si(_c) ? global.vista_h0 : camera_get_view_height(_c) }
function vn_rx(_x) {
	if (!global.vista_puesta) return _x
	var _c = view_get_camera(0)
	return vn_camera_get_view_x(_c) + (_x - camera_get_view_x(_c)) * global.vista_w0 / camera_get_view_width(_c)
}
function vn_ry(_y) {
	if (!global.vista_puesta) return _y
	var _c = view_get_camera(0)
	return vn_camera_get_view_y(_c) + (_y - camera_get_view_y(_c)) * global.vista_h0 / camera_get_view_height(_c)
}
function vn_mouse_x() { return vn_rx(mouse_x) }
function vn_mouse_y() { return vn_ry(mouse_y) }
function vn_device_mouse_x(_d) { return vn_rx(device_mouse_x(_d)) }
function vn_device_mouse_y(_d) { return vn_ry(device_mouse_y(_d)) }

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
