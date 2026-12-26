// Texturas personalizadas en la web (extensions/WebImport/web_import.js).
// Cada textura llega como "nombre\nimagenes\nurl" y sustituye al sprite del mismo nombre,
// conservando su origen, como hace la 3.5.1.
// Caja de colisión: si la imagen del pack mide lo mismo que la original, se conserva la original
// (los objetos chocan igual). Si mide distinto, en botones y demás interfaz la zona de clic sigue
// al dibujo de cada fotograma (un fotograma vacío no se pulsa); en el resto, la caja de la imagen.
// El pack puede cambiarlo en texture_config.ini ([Hitbox] y secciones [obj_...], ver abajo).
function scr_texturas_aplicar() {
	if (!variable_global_exists("tex_sprites"))
	{
		global.tex_sprites = []   // [sprite, l, t, r, b (caja original), cargado, ancho, alto (originales)]
		global.tex_obj = []
		global.tex_ini_ver = 0
		global.tex_interfaz = {}
		var _ui = tex_sprites_interfaz()
		for (var i = 0; i < array_length(_ui); i++)
			global.tex_interfaz[$ _ui[i]] = true
	}

	// Las cajas se fijan cuando la imagen nueva ya ha cargado
	for (var i = 0; i < array_length(global.tex_sprites); i++)
	{
		var _q = global.tex_sprites[i]
		if (!_q[5] && sprite_get_width(_q[0]) > 0)
		{
			_q[@ 5] = true
			tex_caja_sprite(_q)
		}
	}

	// texture_config.ini nuevo: se vuelven a poner las cajas y se leen los objetos
	var _ver = web_texturas_ini_version()
	if (_ver != global.tex_ini_ver)
	{
		global.tex_ini_ver = _ver
		for (var i = 0; i < array_length(global.tex_sprites); i++)
			if (global.tex_sprites[i][5])
				tex_caja_sprite(global.tex_sprites[i])
		tex_leer_objetos()
	}

	repeat (40)
	{
		var _t = web_texturas_siguiente()
		if (_t == "")
			exit
		var _p = string_split(_t, "\n")
		if (array_length(_p) < 3)
			continue
		var _spr = asset_get_index(_p[0])
		if (_spr < 0 || asset_get_type(_p[0]) != asset_sprite)
			continue
		var _n = max(1, tex_num(_p[1], 1))
		// Si ya estaba sustituido, la caja original es la que se guardó la primera vez
		var _q = undefined
		for (var j = 0; j < array_length(global.tex_sprites); j++)
			if (global.tex_sprites[j][0] == _spr)
			{
				_q = global.tex_sprites[j]
				break
			}
		if (is_undefined(_q))
		{
			_q = [_spr, sprite_get_bbox_left(_spr), sprite_get_bbox_top(_spr), sprite_get_bbox_right(_spr), sprite_get_bbox_bottom(_spr), false, sprite_get_width(_spr), sprite_get_height(_spr)]
			array_push(global.tex_sprites, _q)
		}
		sprite_replace(_spr, _p[2], _n, false, false, sprite_get_xoffset(_spr), sprite_get_yoffset(_spr))
		_q[@ 5] = false
	}
}

// Número de un texto del ini (o _def si no lo es)
function tex_num(_s, _def) {
	try { return real(string_trim(_s)) } catch (_e) { return _def }
}

// "l,t,r,b" -> array de 4 números, o undefined
function tex_caja_texto(_s) {
	var _p = string_split(_s, ",")
	if (array_length(_p) != 4)
		return undefined
	var _c = []
	for (var i = 0; i < 4; i++)
	{
		var _n = tex_num(_p[i], undefined)
		if (is_undefined(_n))
			return undefined
		_c[i] = floor(_n)
	}
	return _c
}

// Caja de colisión de un sprite del pack. [Hitbox] spr_x=original, spr_x=imagen (la caja de la
// imagen nueva), spr_x=dibujo (lo dibujado en cada fotograma), spr_x=l,t,r,b (a mano, en píxeles
// del sprite). Sin nada: ver arriba.
function tex_caja_sprite(_q) {
	var _spr = _q[0]
	var _nombre = sprite_get_name(_spr)
	var _h = string_lower(web_texturas_ini("Hitbox", _nombre))
	if (_h == "")
	{
		if (sprite_get_width(_spr) == _q[6] && sprite_get_height(_spr) == _q[7])
			_h = "original"
		else
			_h = variable_struct_exists(global.tex_interfaz, _nombre) ? "dibujo" : "imagen"
	}
	if (_h == "dibujo" || _h == "precisa")
	{
		sprite_collision_mask(_spr, true, 0, 0, 0, 0, 0, bboxkind_precise, 0)
		return
	}
	if (_h == "imagen" || _h == "auto" || _h == "image")
	{
		sprite_collision_mask(_spr, false, 0, 0, 0, 0, 0, bboxkind_rectangular, 0)
		return
	}
	var _c = tex_caja_texto(_h)
	if (is_undefined(_c))
		_c = [_q[1], _q[2], _q[3], _q[4]]
	sprite_collision_mask(_spr, false, 2, _c[0], _c[1], _c[2], _c[3], bboxkind_rectangular, 0)
}

// Sprite rectangular que solo sirve de máscara: caja l,t,r,b respecto al origen del objeto
function tex_mascara(_l, _t, _r, _b) {
	var _w = max(1, _r - _l + 1), _h = max(1, _b - _t + 1)
	var _sf = surface_create(_w, _h)
	surface_set_target(_sf)
	draw_clear_alpha(c_white, 1)
	surface_reset_target()
	var _spr = sprite_create_from_surface(_sf, 0, 0, _w, _h, false, false, -_l, -_t)
	surface_free(_sf)
	sprite_collision_mask(_spr, false, 1, 0, 0, 0, 0, bboxkind_rectangular, 0)
	return _spr
}

// Secciones [obj_...] de texture_config.ini:
//   x=, y=        posición fija en la pantalla
//   dx=, dy=      mover desde donde aparece
//   visible=0     ocultar (y deja de pulsarse, salvo click=1)
//   click=0       que no se pueda pulsar ni choque
//   caja=l,t,r,b  zona de clic/colisión respecto al origen del objeto
function tex_leer_objetos() {
	global.tex_obj = []
	var _lista = web_texturas_ini_objetos()
	if (_lista == "")
		exit
	var _secs = string_split(_lista, "\n")
	for (var i = 0; i < array_length(_secs); i++)
	{
		var _sec = _secs[i]
		var _obj = asset_get_index(_sec)
		if (_obj < 0 || asset_get_type(_sec) != asset_object)
			continue
		var _o = {
			obj: _obj,
			x: tex_num(web_texturas_ini(_sec, "x"), undefined),
			y: tex_num(web_texturas_ini(_sec, "y"), undefined),
			dx: tex_num(web_texturas_ini(_sec, "dx"), 0),
			dy: tex_num(web_texturas_ini(_sec, "dy"), 0),
			vis: tex_num(web_texturas_ini(_sec, "visible"), undefined),
			mask: -1
		}
		var _click = tex_num(web_texturas_ini(_sec, "click"), undefined)
		if (is_undefined(_click))
			_click = (_o.vis == 0) ? 0 : 1
		var _c = tex_caja_texto(web_texturas_ini(_sec, "caja"))
		if (_click == 0)
		{
			if (!variable_global_exists("tex_sin_clic"))
				global.tex_sin_clic = tex_mascara(-1000000, -1000000, -999999, -999999)
			_o.mask = global.tex_sin_clic
		}
		else if (!is_undefined(_c))
			_o.mask = tex_mascara(_c[0], _c[1], _c[2], _c[3])
		array_push(global.tex_obj, _o)
	}
}

// Fin del paso: se aplica a las instancias de los objetos del ini
function scr_texturas_objetos() {
	if (!variable_global_exists("tex_obj") || array_length(global.tex_obj) == 0)
		exit
	var _cx = camera_get_view_x(view_camera[0]), _cy = camera_get_view_y(view_camera[0])
	var _ver = global.tex_ini_ver
	for (var i = 0; i < array_length(global.tex_obj); i++)
	{
		var _o = global.tex_obj[i]
		with (_o.obj)
		{
			if (!variable_instance_exists(id, "__tex_ver") || __tex_ver != _ver)
			{
				__tex_ver = _ver
				x += _o.dx
				y += _o.dy
			}
			if (!is_undefined(_o.x))
				x = _cx + _o.x
			if (!is_undefined(_o.y))
				y = _cy + _o.y
			if (!is_undefined(_o.vis))
				visible = (_o.vis != 0)
			if (_o.mask >= 0)
				mask_index = _o.mask
		}
	}
}

// Color de texto del pack (texture_config.ini, sección [Texts]) o el de siempre si no lo trae.
// Claves: SettingsMenuColor, OnlineLevelsColor, PanelCircleColor, MainMenuColorDeselected, MainMenuColorSelected
function tex_col(_clave, _def) {
	if (!IS_WEB)
		return _def
	var _c = web_texturas_color(_clave)
	return (_c < 0) ? _def : _c
}

// Generado por tools/gen_tex_interfaz.py (build.sh lo actualiza)
// <interfaz>
function tex_sprites_interfaz() { return [
	"spr_aj_api_ip_set_0", "spr_aj_flecha_der", "spr_aj_import_delete_textures_0", "spr_alert_setname",
	"spr_back_button_white", "spr_bt_aceptar_autoscroll", "spr_bt_delete", "spr_bt_lg", "spr_bt_parent_white",
	"spr_bt_rename", "spr_btn_invite", "spr_btn_online", "spr_button_autoavance_bg", "spr_button_close",
	"spr_button_load", "spr_button_meteoritos_active_1", "spr_button_save", "spr_button_save_changes",
	"spr_button_speed_water", "spr_button_speed_water_selected", "spr_button_time_down", "spr_button_time_up",
	"spr_button_trail", "spr_buttons_plays", "spr_card_bgs", "spr_card_block_blocks", "spr_card_block_sounds",
	"spr_card_bout", "spr_card_bout_lava_anim", "spr_card_bout_purple_anim", "spr_card_bout_water_anim",
	"spr_card_expand", "spr_card_item", "spr_card_item_selected", "spr_card_multiplayer", "spr_cards_NSMBU",
	"spr_cards_SMB", "spr_cards_SMB2", "spr_cards_SMB3", "spr_cards_SMW", "spr_cards_entorno", "spr_carro_boton",
	"spr_carteles", "spr_cb_button", "spr_change_night", "spr_change_view", "spr_clean", "spr_clean_selected",
	"spr_condiciones_button_down", "spr_condiciones_button_up", "spr_conditions_clear", "spr_controls_arrows",
	"spr_controls_b", "spr_controls_b2", "spr_create_account", "spr_creator_create", "spr_creator_create_base",
	"spr_creator_play", "spr_creator_play_base", "spr_cronometro", "spr_dog", "spr_etiquetas_bg",
	"spr_expand_panels", "spr_expand_panels_big", "spr_expand_panels_left", "spr_expand_panels_left_big",
	"spr_expand_panels_top", "spr_expand_panels_top_big", "spr_gb_button_import", "spr_gb_button_reload",
	"spr_header_icons", "spr_input_desc", "spr_lg", "spr_lg2", "spr_lg3", "spr_menu", "spr_next_before",
	"spr_notifications_toast", "spr_panel_apariencia_anim", "spr_panel_autoavance_anim", "spr_panel_autoscroll",
	"spr_panel_checkpoint", "spr_panel_condiciones", "spr_panel_entorno_anim", "spr_panel_save_load",
	"spr_panel_time", "spr_profile", "spr_rename", "spr_robot", "spr_rocket", "spr_rocket_go", "spr_scrollbar",
	"spr_settings_btn_hd", "spr_settings_button_about", "spr_settings_button_activate",
	"spr_settings_button_api_ip", "spr_settings_button_credito", "spr_settings_button_disabled",
	"spr_settings_button_language", "spr_settings_button_sombras", "spr_settings_minibutton", "spr_social",
	"spr_social_hover", "spr_st_btn_controls", "spr_st_btn_controls2", "spr_tabs_bg_condiciones",
	"spr_title_oprime", "spr_window_button"
] }
// </interfaz>
