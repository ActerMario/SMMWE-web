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
	// Ajustes de la 3.6.0: volumen de la música y cámara adelantada
	ini_open(AJ_INI)
	global.vol_musica = clamp(ini_read_real("juego", "musica", 1), 0, 1)
	global.camara_invertida = ini_read_real("juego", "camara", 0)
	global.camara_offset = clamp(ini_read_real("juego", "offset", 0), 0, 1)
	global.sombras = (ini_read_real("juego", "sombras", 1) == 0) ? 0 : 1
	global.autoguardado = clamp(floor(ini_read_real("juego", "autoguardado", 0)), 0, 7)
	ini_close()
	if (!variable_global_exists("unlock_fps")) global.unlock_fps = 0
	global.ag_t = current_time; global.ag_de = ""; global.ag_f = 0; global.ag_aviso = -99999   // guardado automático: desde cuándo cuenta, de qué nivel y pasos que faltan
}

function aj_juego_guardar() {
	ini_open(AJ_INI)
	ini_write_real("juego", "musica", global.vol_musica)
	ini_write_real("juego", "camara", global.camara_invertida)
	ini_write_real("juego", "offset", global.camara_offset)
	ini_write_real("juego", "sombras", global.sombras)
	ini_write_real("juego", "autoguardado", global.autoguardado)
	ini_close()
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
	instance_destroy(obj_aj_sombras)
	instance_destroy(obj_aj_autoguardado)
	instance_destroy(obj_button_settings_estrella)
	instance_destroy(obj_button_settings_controls)
	instance_destroy(obj_button_settings_sm4j)
	instance_destroy(obj_window_select)
	instance_destroy(obj_st_slider)
	instance_destroy(obj_aj_musica)
}

function aj_pagina2_crear() {
	global.keymod = 2
	with (aj_crear(aj_vx() + 8, aj_vy() + 51, obj_aj_textura)) tipo = 0
	with (aj_crear(aj_vx() + 86, aj_vy() + 51, obj_aj_textura)) tipo = 1
	aj_crear(aj_vx() + 8, aj_vy() + 101, obj_aj_api)
	if (global.api_manual == 1)
		aj_crear(aj_vx() + 86, aj_vy() + 101, obj_aj_api_set)
	if (obj_persistent.modo_android == 0) aj_crear(aj_vx() + 231, aj_vy() + 51, obj_aj_fps)   // (en móvil no sale, como en la 3.6.0)
	else if (!IS_WEB)   // APK: 16:9, 4:3, estirada y completa sin estirar
		for (var i = 0; i < 4; i++) with (aj_crear(aj_vx() + 231 + 29 * i, aj_vy() + 51, obj_window_select)) { value = i; image_draw = i; active = (clamp(global.w_scale, 1, 4) == i + 1) ? 1 : 0 }
	if (IS_WEB || global.hd_hay) aj_crear(aj_vx() + 231, aj_vy() + 100, obj_btn_settings_hd)   // gráficos en HD (en la web lo aplica tools/hd/hd.py leyendo global.hd; en PC y Android, hd_paso)
	aj_crear(aj_vx() + 8, aj_vy() + 144, obj_aj_camara)
	aj_crear(aj_vx() + 12, aj_vy() + 176, obj_aj_offset)
}

function aj_pagina2_destruir() {
	instance_destroy(obj_aj_textura)
	instance_destroy(obj_aj_api)
	instance_destroy(obj_aj_api_set)
	instance_destroy(obj_aj_fps)
	instance_destroy(obj_window_select)
	instance_destroy(obj_btn_settings_hd)
	instance_destroy(obj_aj_camara)
	instance_destroy(obj_aj_offset)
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

// Cuánto baja o sube cada fila de Ajustes si la pantalla es más alta (4:3): el título arriba del todo, los botones de
// abajo abajo del todo y las filas de en medio repartidas. _y: su altura en los 216 de siempre
function aj_fila(_y) {
	var _alto = floor(global.vdy)
	if (_alto <= 0) return 0
	if (_y < 30) return -_alto
	if (_y >= 170) return _alto
	if (global.keymod == 1) return round(_alto * (_y - 100) / 80)   // configurar los controles
	if (_y < 80) return -_alto
	if (_y < 122) return round(-0.35 * _alto)
	return round(0.35 * _alto)
}

// Web: los textos del panel van pegados a la cámara, pero los botones son instancias en la sala.
// Si la cámara se mueve con Ajustes abierto (móvil), los botones se desplazaban y se montaban con los textos.
function aj_seguir_camara() {
	var _cx = camera_get_view_x(view_get_camera(0)), _cy = camera_get_view_y(view_get_camera(0))
	if (!variable_instance_exists(id, "aj_cx")) { aj_cx = _cx; aj_cy = _cy }
	var _dx = _cx - aj_cx, _dy = _cy - aj_cy
	aj_cx = _cx; aj_cy = _cy
	// Si la pantalla es más ancha, los de la izquierda se van a la izquierda y los de la derecha a la derecha
	// (aj_desp: lo que ya se ha movido cada uno)
	var _ancho = floor(global.vdx)
	var _objs = [obj_st_slider, obj_settings_custom, obj_button_settings_idioma, obj_button_settings_sombras, obj_btn_settings_hd, obj_selecting_player, obj_selecting_fps, obj_button_creditos, obj_vsync, obj_aj_sombras, obj_aj_autoguardado, obj_button_settings_close, obj_button_settings_close2, obj_button_settings_estrella, obj_button_settings_controls, obj_button_settings_sm4j, obj_window_select, obj_aj_textura, obj_aj_api, obj_aj_api_set, obj_aj_fps, obj_aj_musica, obj_aj_camara, obj_aj_offset, obj_configurar_controles_reset, obj_settings_controls]
	for (var _i = 0; _i < array_length(_objs); _i++) {
		with (_objs[_i])
		{
			if (!variable_instance_exists(id, "aj_desp")) { aj_desp = 0; aj_despy = 0 }
			var _x0 = x + _dx - aj_desp   // donde iría en los 384 de siempre
			aj_desp = (_x0 - _cx < 190 && object_index != obj_aj_autoguardado) ? -_ancho : _ancho   // (el autoguardado, al lado de Aceptar)
			xstart += _x0 + aj_desp - x
			x = _x0 + aj_desp
			var _y0 = y + _dy - aj_despy
			aj_despy = aj_fila(_y0 - _cy)
			ystart += _y0 + aj_despy - y
			y = _y0 + aj_despy
		}
	}
}

// ---- Sombras y guardado automático (como en la 5.0.0) ----
function aj_abajo_crear() {
	aj_crear(aj_vx() + 133, aj_vy() + 191, obj_aj_sombras)
	aj_crear(aj_vx() + 175, aj_vy() + 191, obj_aj_autoguardado)
}
function autoguardar_segundos() {
	var _s = [0, 30, 60, 120, 180, 300, 600, 1800]
	return _s[global.autoguardado]
}
function autoguardar_texto() {
	var _s = autoguardar_segundos()
	if (_s == 0) return tr("Desactivado", "Off", "Desativado", "Disattivato", "关闭")
	if (_s < 60) return string(_s) + tr(" Segundos", " Seconds", " Segundos", " Secondi", "秒")
	if (_s == 60) return "1" + tr(" Minuto", " Minute", " Minuto", " Minuto", "分钟")
	return string(_s div 60) + tr(" Minutos", " Minutes", " Minutos", " Minuti", "分钟")
}
// ¿Se puede guardar ahora mismo? En el editor, sin nada abierto ni a medio arrastrar
function autoguardar_libre() {
	if (obj_levelmanager.editor != 1 || obj_editormanager.expand_open != 0 || obj_editormanager.zoom != 0) return false
	if (global.resource_create != 0 || mouse_check_button(mb_any) || global.zona_negro != 0) return false
	if (!instance_exists(obj_mario_editor) || !instance_exists(obj_cursor) || obj_cursor.move_view != 0) return false
	if (instance_exists(obj_creator_jugar_editar) && obj_creator_jugar_editar.image_speed != 0) return false
	if (instance_exists(obj_arrow_lock) && obj_arrow_lock.visible) return false   // (tampoco deja guardar a mano)
	return !instance_exists(obj_edit_menu) && !instance_exists(obj_settings_panel) && !instance_exists(obj_ventana) && !instance_exists(obj_load_image) && !instance_exists(obj_panel_save_load) && !instance_exists(obj_window_alert)
}
// En obj_editormanager, cada paso. Solo si el nivel ya se guardó a mano una vez (o se abrió del Guardabot): escribe en ese
// mismo archivo. Antes de guardar hay que despertar todo el nivel (instance_deactivate = 0), como al guardar a mano
function autoguardar_paso() {
	if (autoguardar_segundos() == 0 || global.save_changes == 0 || global.ed_red || !instance_exists(obj_levelmanager))
	{
		if (global.ag_f > 0) global.instance_deactivate = 1
		global.ag_f = 0
		global.ag_t = current_time
		exit
	}
	if (string(global.save_changes) != global.ag_de) { global.ag_de = string(global.save_changes); global.ag_t = current_time }
	if (global.ag_f == 0)
	{
		if (current_time - global.ag_t < autoguardar_segundos() * 1000) exit
		if (global.instance_deactivate != 1 || !autoguardar_libre()) exit
		global.instance_deactivate = 0
		global.ag_f = 4
		exit
	}
	if (!autoguardar_libre())   // se ha tocado algo justo ahora: se intenta otra vez luego
	{
		global.ag_f = 0
		if (obj_levelmanager.editor == 1 && !(instance_exists(obj_creator_jugar_editar) && obj_creator_jugar_editar.image_speed != 0) && !instance_exists(obj_load_image)) global.instance_deactivate = 1
		exit
	}
	global.ag_f--
	if (global.ag_f > 0) exit
	if (instance_exists(obj_parent_resource))
	{
		if (!IS_WEB)
		{
			if (os_type == os_android) carpeta_niveles()
			else if (!directory_exists(global.directorio)) directory_create(global.directorio)
		}
		SaveStringToFile(global.directorio + global.save_changes, nivel_serializar())
		global.ag_aviso = current_time
	}
	global.instance_deactivate = 1
	global.ag_t = current_time
}

// El disquete con el visto que sale abajo a la derecha al guardarse solo, como en la 5.0.0 (lo pide obj_zona_boton)
function autoguardar_aviso() {
	var _t = current_time - global.ag_aviso
	if (_t < 0 || _t > 2200) exit
	var _s = 1, _a = 1
	if (_t < 200) _s = _t / 200 * 1.15
	else if (_t < 300) _s = 1.15 - 0.15 * (_t - 200) / 100
	else if (_t > 1900) _a = 1 - (_t - 1900) / 300
	draw_sprite_ext(spr_ag_aviso, 0, vista_x() + vista_w() - 54, vista_y() + vista_h() - 35, _s, _s, 0, c_white, _a)
}

// ---- El menú principal empuja la pantalla ----
// Coloca los botones del menú con _px por salir
function menu_mover(_px) {
	var _d = _px - men_px
	men_px = _px
	if (_d == 0) exit
	with (obj_button_close_menu) x += _d
	with (obj_button_home) x += _d
	with (obj_settings_button) x += _d
}
// Lo que ya hay dibujado (el nivel y sus botones) se vuelve a dibujar _px más a la izquierda
function menu_empujar(_px) {
	if (_px <= 0) exit
	var _w = surface_get_width(application_surface), _h = surface_get_height(application_surface)
	if (!variable_global_exists("menu_surf")) global.menu_surf = -1
	if (surface_exists(global.menu_surf) && (surface_get_width(global.menu_surf) != _w || surface_get_height(global.menu_surf) != _h)) surface_free(global.menu_surf)
	if (!surface_exists(global.menu_surf)) global.menu_surf = surface_create(_w, _h)
	surface_copy(global.menu_surf, 0, 0, application_surface)
	gpu_set_blendenable(false)
	draw_surface_ext(global.menu_surf, vista_x() - _px, vista_y(), vista_w() / _w, vista_h() / _h, 0, c_white, 1)
	gpu_set_blendenable(true)
}
// Al acabar de esconderse
function menu_cerrado() {
with (obj_edit_menu)
    instance_destroy()
if instance_exists(obj_editormanager)
    obj_editormanager.expand_open = 0
// El botón amarillo del menú está debajo de esta X: al reactivarse recibía este mismo clic y
// volvía a abrir el menú (pasaba en el Guardabot). Lo bloqueamos hasta que salte su alarma.
if instance_exists(obj_menu_editor_ext)
{
    with (obj_menu_editor_ext)
    {
        can_press = 0
        alarm[0] = 15
    }
}
if instance_exists(obj_guardabot)
{
   snd3dw_resume(snd_guardabot)
    with (obj_guardabot)
        can_anim = 1
}
}
