// Página 2 de Ajustes (como en SMM:WE 3.5.1): texturas, IP de la API y Unlock FPS.

#macro AJ_INI "api.ini"

function aj_vx() { return camera_get_view_x(view_get_camera(0)) }
function aj_vy() { return camera_get_view_y(view_get_camera(0)) }

// Lee de api.ini si la API está en manual y qué dirección usa
function aj_api_cargar() {
	ini_open(AJ_INI)
	global.api_manual = ini_read_real("api", "manual", 0)
	global.api_url_manual = ini_read_string("api", "url", "")
	global.api_token = ini_read_string("api", "token", "")
	ini_close()
	if (!variable_global_exists("unlock_fps")) global.unlock_fps = 0
}

function aj_api_guardar() {
	ini_open(AJ_INI)
	ini_write_real("api", "manual", global.api_manual)
	ini_write_string("api", "url", global.api_url_manual)
	ini_write_string("api", "token", global.api_token)
	ini_close()
}

// Servidor hecho para el 3.5.1 que se usa a través del puente del worker ("" = el nuestro)
function aj_api_externo() {
	if (!variable_global_exists("api_manual") || global.api_manual != 1 || global.api_url_manual == "")
		return ""
	if (global.api_url_manual == ONLINE_URL + "/")
		return ""
	return global.api_url_manual
}

// Al cambiar de servidor la sesión de la otra cuenta ya no sirve
function aj_api_cambiado(_antes) {
	if (aj_api_externo() != _antes && online_logged_in())
	{
		online_clear_session()
		scr_toast(0, tr("Sesión cerrada al cambiar de servidor", "Logged out after changing server", "Sessão encerrada ao mudar de servidor", "Disconnesso dopo il cambio di server", "更换服务器后已退出登录"))
	}
}

// Deja la dirección como la escribe el SMM:WE original: con http(s):// y acabada en /
function aj_api_normalizar(_u) {
	_u = string_trim(_u)
	if (_u == "") return ""
	if (string_pos("://", _u) == 0) _u = "http://" + _u
	if (string_char_at(_u, string_length(_u)) != "/") _u += "/"
	return _u
}

function aj_pagina1_destruir() {
	instance_destroy(obj_settings_custom)
	instance_destroy(obj_button_settings_idioma)
	instance_destroy(obj_button_settings_sombras)
	instance_destroy(obj_selecting_player)
	instance_destroy(obj_selecting_fps)
	instance_destroy(obj_button_creditos)
	instance_destroy(obj_vsync)
	instance_destroy(obj_button_settings_estrella)
	instance_destroy(obj_button_settings_controls)
	instance_destroy(obj_button_settings_sm4j)
	instance_destroy(obj_window_select)
	instance_destroy(obj_st_slider)
}

function aj_pagina2_crear() {
	global.keymod = 2
	with (aj_crear(aj_vx() + 8, aj_vy() + 51, obj_aj_textura)) tipo = 0
	with (aj_crear(aj_vx() + 86, aj_vy() + 51, obj_aj_textura)) tipo = 1
	aj_crear(aj_vx() + 8, aj_vy() + 101, obj_aj_api)
	if (global.api_manual == 1)
		aj_crear(aj_vx() + 86, aj_vy() + 101, obj_aj_api_set)
	aj_crear(aj_vx() + 8, aj_vy() + 142, obj_aj_fps)
}

function aj_pagina2_destruir() {
	instance_destroy(obj_aj_textura)
	instance_destroy(obj_aj_api)
	instance_destroy(obj_aj_api_set)
	instance_destroy(obj_aj_fps)
}

// Botón con hover del 3.5.1: esquinas animadas usando el tamaño de la máscara
function aj_hover(_x, _y) {
	anim += 0.3
	scr_anim_hover(_x, _y + 1, anim, 2)
}

// Los botones de Ajustes van delante del panel (profundidad -19, como los de la página 1)
function aj_crear(_x, _y, _obj) {
	return instance_create_depth(_x, _y, -19, _obj)
}
