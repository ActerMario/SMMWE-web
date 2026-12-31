if (!instance_exists(obj_levelmanager) || !instance_exists(obj_editormanager) || obj_levelmanager.editor != 1)
{
	instance_destroy()
	exit
}
x = camera_get_view_x(view_get_camera(0))
y = camera_get_view_y(view_get_camera(0))
if (cerrando > 0)
{
	cerrando--
	if (cerrando == 0)
	{
		if (pend != -1) global.select_resource = pend
		obj_editormanager.expand_open = 0
		instance_destroy()
	}
	exit
}
t++
anim += 0.3
if (global.hd) esc = rueda_crece(t * 1000 / 60)
else if (esc < 1)
{
	esc += 0.07
	if (esc > 1) esc = 1
}
if (rt < 1) rt = min(1, rt + 1 / 24)
var _mx = mouse_x - x, _my = mouse_y - y, _tipo = "", _val = -1, _por = -1
var _z = zonas()
for (var _i = 0; _i < array_length(_z); _i++)
{
	var _r = _z[_i]
	if (_mx >= _r[0] && _mx < _r[2] && _my >= _r[1] && _my < _r[3]) { _tipo = _r[4]; _val = _r[5] }
}
// en la rueda cuenta la porción entera, no solo la carta
var _d = point_distance(192, 125, _mx, _my), _n = array_length(cartas[pag])
if (_d < 68)
{
	_tipo = ""
	if (_d >= 27)
	{
		_por = floor(((90 - point_direction(192, 125, _mx, _my) + 180 / _n + 720) mod 360) / (360 / _n)) mod _n
		_tipo = "carta"
		_val = _por
	}
}
if ((esc < 1 || rt < 1) && _tipo == "carta") { _tipo = ""; _val = -1; _por = -1 }
if (_tipo != encima || _val != encima_v)
{
	encima = _tipo
	encima_v = _val
	porcion = _por
	if (_tipo == "carta")
	{
		var _f = cartas[pag][_val]
		if (objs[_f] != -1)   // los grises no suenan
		{
			elegida = _f
			clic(round(_val * 8 / _n))   // el clic de la rueda de objetos, según en qué parte está
		}
	}
	else if (_tipo == "boton")
	{
		snd3dw_stop(snd_panel_right_move)
		snd3dw_play(snd_panel_right_move, 0, false)
	}
}
if (t < (global.hd ? 24 : 16)) exit
if (mj_kp(global.izquierda)) cambiar(pag - 1, -1)
else if (mj_kp(global.derecha)) cambiar(pag + 1, 1)
else if (mouse_check_button_pressed(mb_left))
{
	if (_d < 27 && pag == 6 && !global.cucaracha_ok)
	{
		toques++
		clic(toques)
		if (toques >= 5)
		{
			global.cucaracha_ok = true
			cucaracha()
			elegida = 47
			snd3dw_play(snd_sfx_47, 0, false)
		}
	}
	else if (_tipo == "boton") cambiar(pag_ini[_val], 0)
	else if (_tipo == "flecha") cambiar(pag + _val, _val)
	else if (_tipo == "carta") elegir(cartas[pag][_val])
	else if (_tipo == "cerrar")
	{
		snd3dw_play(snd_close_palette2, 0, false)
		cerrar()
	}
}
