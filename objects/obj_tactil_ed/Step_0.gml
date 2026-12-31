t++
if (fase == 0) { if (t >= 14) { fase = 1; t = 0 } exit }
if (fase == 2) { if (t >= 16) instance_destroy(); exit }
var mx = mouse_x - vista_x() - global.vdx, my = mouse_y - vista_y() - global.vdy, _ty = -floor(global.vdy)
var _antes = hover
hover = ""
if (my < _ty + 19 && mx >= 129 && mx < 192) hover = "reiniciar"
else if (my < _ty + 19 && mx >= 192 && mx < 255) hover = "guardar"
if (hover != _antes && hover != "" && coge < 0 && barra < 0) { snd3dw_stop(snd_settings_move); snd3dw_play(snd_settings_move, 0, false) }
if (keyboard_check_pressed(vk_escape)) hover = "guardar"
if (mouse_check_button_pressed(mb_left) || (hover == "guardar" && keyboard_check_pressed(vk_escape)))
{
	if (hover == "reiniciar")
	{
		snd3dw_stop(snd_aceptar); snd3dw_play(snd_aceptar, 0, false)
		var _g = global.tactil
		_g[@ tactil_estilo()] = tactil_nuevo(tactil_estilo())
	}
	else if (hover == "guardar")
	{
		snd3dw_stop(snd_aceptar); snd3dw_play(snd_aceptar, 0, false)
		tactil_guardar()
		fase = 2; t = 0; coge = -1; barra = -1
		exit
	}
	else
	{
		for (var _i = 0; _i < 3; _i++) if (mx >= 144 && mx < 254 && abs(my - _ty - 33 - _i * 16) < 8) barra = _i
		if (barra < 0)
		{
			var _n = array_length(global.tactil[tactil_estilo()]), _mejor = 9999
			for (var _i = 0; _i < _n; _i++)
			{
				var _c = tactil_caja(_i), _d = point_distance(mx, my, _c[0] + _c[2] / 2, _c[1] + _c[3] / 2)
				if (mx >= _c[0] - 3 && my >= _c[1] - 3 && mx < _c[0] + _c[2] + 3 && my < _c[1] + _c[3] + 3 && _d < _mejor) { coge = _i; _mejor = _d }
			}
			if (coge >= 0)
			{
				var _q = global.tactil[tactil_estilo()][coge]
				sel = coge
				coge_x = _q[0] + _q[5] * vk_dx() - mx
				coge_y = _q[1] + vk_dy() - my
				snd3dw_stop(snd_pass_carditems); snd3dw_play(snd_pass_carditems, 0, false)
			}
		}
	}
}
if (!mouse_check_button(mb_left)) { coge = -1; barra = -1 }
if (barra >= 0) barra_pon(barra, (mx - 150) / 84)
if (coge >= 0)
{
	tactil_pon(coge, mx + coge_x, my + coge_y)
	// que no se pierda fuera de la pantalla: siempre se ve su centro
	var _c = tactil_caja(coge), _cx = _c[0] + _c[2] / 2, _cy = _c[1] + _c[3] / 2
	var _dx = clamp(_cx, -vk_dx() + 4, 380 + vk_dx()) - _cx, _dy = clamp(_cy, -vk_dy() + 4, 212 + vk_dy()) - _cy
	if (_dx != 0 || _dy != 0) tactil_pon(coge, mx + coge_x + _dx, my + coge_y + _dy)
}
