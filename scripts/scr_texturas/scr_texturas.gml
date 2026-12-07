// Texturas personalizadas en la web (extensions/WebImport/web_import.js).
// Cada textura llega como "nombre\nimagenes\nurl" y sustituye al sprite del mismo nombre,
// conservando su origen, como hace la 3.5.1.
// Además se conserva la caja de colisión original: así los botones se pulsan en el mismo
// sitio y los objetos chocan igual aunque la imagen del pack tenga otro tamaño.
// El pack puede cambiarlo en texture_config.ini ([Hitbox] y secciones [obj_...], ver abajo).
function scr_texturas_aplicar() {
	if (!variable_global_exists("tex_sprites"))
	{
		global.tex_sprites = []   // [sprite, l, t, r, b (caja original), cargado]
		global.tex_obj = []
		global.tex_ini_ver = 0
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
			_q = [_spr, sprite_get_bbox_left(_spr), sprite_get_bbox_top(_spr), sprite_get_bbox_right(_spr), sprite_get_bbox_bottom(_spr), false]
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

// Caja de colisión de un sprite del pack. [Hitbox] spr_x=imagen (la de la imagen nueva),
// spr_x=l,t,r,b (a mano, en píxeles del sprite) o nada (la original).
function tex_caja_sprite(_q) {
	var _spr = _q[0]
	var _h = string_lower(web_texturas_ini("Hitbox", sprite_get_name(_spr)))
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
		return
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
		return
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
