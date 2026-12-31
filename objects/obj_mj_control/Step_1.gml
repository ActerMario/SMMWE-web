// Controles de cada jugador, una vez por paso, antes que nadie
if (!global.mj_activo) exit
// Si el Post-Draw no llegó a ejecutarse, la cámara de la lógica vuelve aquí a su sitio
if (vista_cambiada)
{
	vista_cambiada = false
	camera_set_view_pos(view_get_camera(0), vista_x, vista_y)
	if (vista_obj != noone) camera_set_view_target(view_get_camera(0), vista_obj)
}
// En red, la cámara de la lógica (la misma en todos) sigue al nivel a mano: el motor la movería entre Pre-Draw y Post-Draw,
// justo cuando está prestada para dibujar, y se quedaba fuera del nivel (Lakitu, el sol, el POW o los sonidos la usan)
if (global.mp_red && !split && instance_exists(obj_levelmanager))
{
	var _cl = view_get_camera(0), _cw = camera_get_view_width(_cl), _ch = camera_get_view_height(_cl)
	camera_set_view_pos(_cl, clamp(round(obj_levelmanager.x - _cw / 2), 0, max(0, room_width - _cw)), clamp(round(obj_levelmanager.y - _ch / 2), 0, max(0, room_height - _ch)))
	with (obj_settings_panel) aj_seguir_camara()   // Ajustes abiertos: los botones van con ella antes de mirar el ratón o crear otros
}
// Chat en red: la T abre un cuadro de texto; lo que se escribe se manda a la sala
if (global.mp_red && !IS_WEB)
{
	if (is_undefined(chat_txt))
	{
		if (keyboard_check_pressed(ord("T")) && global.mp_pausa == 0) { chat_txt = ""; io_clear(); keyboard_string = "" }
	}
	else
	{
		if (string_length(keyboard_string) > 60) keyboard_string = string_copy(keyboard_string, 1, 60)
		chat_txt = keyboard_string
		var _env = keyboard_check_pressed(vk_enter)
		if (_env && string_trim(chat_txt) != "") mp_enviar({ t: "chat", x: string_trim(chat_txt) })
		if (_env || keyboard_check_pressed(vk_escape) || global.mp_pausa != 0) { chat_txt = undefined; io_clear() }
	}
}
else if (global.mp_red)
{
	if (keyboard_check_pressed(ord("T")) && !web_chat_abierto() && global.mp_pausa == 0)
	{
		web_chat_abrir(tr("Escribe y pulsa Enter", "Type and press Enter", "Escreva e pressione Enter", "Scrivi e premi Invio", "输入后按回车"))
		io_clear()
	}
	var _cx = web_chat_leer()
	if (_cx != "") mp_enviar({ t: "chat", x: _cx })
}
mj_actualizar_entrada()
mp_pausa_paso()
// Start de cualquier mando = Enter (pausa)
if (start_pulsado) { keyboard_key_release(vk_return); start_pulsado = false }
for (var j = 0; j < array_length(global.mj_jug); j++)
{
	var _p = global.mj_jug[j].pad
	if (_p != MJ_TECLADO && gamepad_is_connected(_p) && gamepad_button_check_pressed(_p, gp_start))
	{
		keyboard_key_press(vk_return)
		start_pulsado = true
	}
}
