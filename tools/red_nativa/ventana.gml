
// (solo en PC: lo añade tools/nativo_mario.py) La ventana según los ajustes: 1 16:9 y 2 4:3, con los tamaños de siempre;
// 3 estirada y 4 completa sin estirar, que se agrandan y se maximizan como cualquier ventana. FULL (o F11): sin bordes
function pc_ventana_paso() {
	static _antes = "", _w0 = 0, _h0 = 0
	if (!instance_exists(obj_persistent)) exit
	if (keyboard_check_pressed(vk_f11)) obj_persistent.fullscreen = !obj_persistent.fullscreen
	var _modo = clamp(global.w_scale, 1, 4), _libre = (_modo >= 3) ? 1 : 0, _full = (obj_persistent.fullscreen == 1) ? 1 : 0, _t = obj_persistent.filter + 1
	var _es = string(_modo) + "," + string(_full) + "," + string(_t)
	if (_es != _antes)
	{
		if (_antes == "") { window_set_min_width(384); window_set_min_height(216) }
		if (nat_mp_ventana(_libre, _full, global.gw * _t, (global.gh + ((_modo == 2) ? 72 : 0)) * _t) > 0) _antes = _es
	}
	nat_mp_ventana_paso()
	var _pw = window_get_width(), _ph = window_get_height(), _dx = 0, _dy = 0
	if (_pw <= 0 || _ph <= 0) exit
	if (_modo == 2) _dy = 36
	if (_modo == 4)
	{
		if (_pw / _ph > global.gw / global.gh) _dx = (global.gh * _pw / _ph - global.gw) / 2
		else _dy = (global.gw * _ph / _pw - global.gh) / 2
	}
	// La ventana la cambia la DLL: se le dice al motor lo que mide para que el lienzo mida lo mismo (si no, el juego salía en una esquina)
	if ((_w0 != _pw || _h0 != _ph) && !_libre) window_set_size(_pw, _ph)
	if (global.vista_modo == _modo && global.pant_dx == _dx && global.pant_dy == _dy && _w0 == _pw && _h0 == _ph) exit
	_w0 = _pw; _h0 = _ph
	global.vista_modo = _modo
	global.pant_dx = _dx
	global.pant_dy = _dy
	pantalla_gui()
}
