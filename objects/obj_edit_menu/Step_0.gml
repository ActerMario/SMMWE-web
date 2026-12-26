if ((room = rm_guardabot) && instance_exists(obj_edit_menu))
	snd3dw_pause(snd_guardabot)
if (vdy_menu != floor(global.vdy))
{
	var _e = floor(global.vdy) - vdy_menu
	vdy_menu = floor(global.vdy)
	with (obj_button_close_menu) y -= _e
	with (obj_profile) y += _e
	with (obj_settings_button) y += _e
}
if (vdx_menu != global.vdx)   // cambia el tamaño de la ventana con el menú abierto
{
	var _d = global.vdx - vdx_menu
	vdx_menu = global.vdx
	with (obj_button_close_menu) x += _d
	with (obj_button_home) x += _d
	with (obj_profile) x += _d
	with (obj_settings_button) x += _d
}
if (cerrando)
{
	men_des += (183 - men_des) * 0.3
	if (men_des > 181) { menu_cerrado(); exit }
}
else
{
	men_des *= 0.7
	if (men_des < 0.5) men_des = 0
}
menu_mover(round(men_des))
