// (todo en variables locales: antes cambiaba texto, ancho, xx e yy de quien llamaba)
function scr_toast(argument0, argument1) {
	with (obj_toast)
		instance_destroy()
	var _texto = argument1, _ancho = string_width(string_hash_to_newline(_texto)) + 49
	var _xx = 384 - _ancho - 16, _yy = 216
	var _toast = instance_create(_xx, _yy, obj_toast)
	_toast.xx = _xx
	_toast.yy = _yy
	_toast.ancho = _ancho
	_toast.texto = _texto
	_toast.icon = argument0
	// Por delante de los Ajustes y de las ventanas (antes salía detrás del panel)
	_toast.depth = -2000
}
