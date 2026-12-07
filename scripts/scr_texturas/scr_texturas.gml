// Texturas personalizadas en la web (extensions/WebImport/web_import.js).
// Cada textura llega como "nombre\nimagenes\nurl" y sustituye al sprite del mismo nombre,
// conservando su origen, como hace la 3.5.1.
function scr_texturas_aplicar() {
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
		sprite_replace(_spr, _p[2], _n, false, false, sprite_get_xoffset(_spr), sprite_get_yoffset(_spr))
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
