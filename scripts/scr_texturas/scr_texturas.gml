// Texturas personalizadas en la web (extensions/WebImport/web_import.js).
// Cada textura llega como "nombre\nimagenes\nurl" y sustituye al sprite del mismo nombre,
// conservando su origen, como hace la 3.5.1.
// Además se conserva la caja de colisión original: así los botones se pulsan en el mismo
// sitio y los objetos chocan igual aunque la imagen del pack tenga otro tamaño.
function scr_texturas_aplicar() {
	if (!variable_global_exists("tex_pendientes"))
		global.tex_pendientes = []

	// Cajas de colisión pendientes: se fijan cuando la imagen nueva ya ha cargado
	for (var i = array_length(global.tex_pendientes) - 1; i >= 0; i--)
	{
		var _q = global.tex_pendientes[i]
		if (sprite_get_width(_q[0]) > 0)
		{
			sprite_collision_mask(_q[0], false, 2, _q[1], _q[2], _q[3], _q[4], bboxkind_rectangular, 0)
			array_delete(global.tex_pendientes, i, 1)
		}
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
		var _n = max(1, real(_p[1]))
		// Si ya estaba sustituido, la caja original es la que se guardó la primera vez
		var _caja = [_spr, sprite_get_bbox_left(_spr), sprite_get_bbox_top(_spr), sprite_get_bbox_right(_spr), sprite_get_bbox_bottom(_spr)]
		for (var j = 0; j < array_length(global.tex_pendientes); j++)
			if (global.tex_pendientes[j][0] == _spr)
			{
				_caja = global.tex_pendientes[j]
				array_delete(global.tex_pendientes, j, 1)
				break
			}
		sprite_replace(_spr, _p[2], _n, false, false, sprite_get_xoffset(_spr), sprite_get_yoffset(_spr))
		array_push(global.tex_pendientes, _caja)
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
