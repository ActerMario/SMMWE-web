// Controles de cada jugador, una vez por paso, antes que nadie
if (!global.mj_activo) exit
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
