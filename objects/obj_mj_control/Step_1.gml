// Controles de cada jugador, una vez por paso, antes que nadie
if (!global.mj_activo) exit
// Si el Post-Draw no llegó a ejecutarse, la cámara de la lógica vuelve aquí a su sitio
if (vista_cambiada)
{
	vista_cambiada = false
	camera_set_view_pos(view_get_camera(0), vista_x, vista_y)
	if (vista_obj != noone) camera_set_view_target(view_get_camera(0), vista_obj)
}
// Chat en red: la T abre un cuadro de texto; lo que se escribe se manda a la sala
if (global.mp_red)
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
