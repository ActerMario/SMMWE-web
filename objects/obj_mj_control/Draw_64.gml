var _gw = display_get_gui_width(), _gh = display_get_gui_height()
// En red: cuenta atrás 3, 2, 1, ¡ADELANTE! en el centro de la pantalla
if (global.mp_red && global.mp_cuenta >= 0)
{
	var _t = web_mp_frame() - global.mp_cuenta
	if (_t >= 0 && _t < MP_CUENTA + 60)
	{
		var _txt = (_t < MP_CUENTA) ? string(3 - (_t div 60)) : tr("¡ADELANTE!", "GO!", "VAI!", "VIA!", "出发！")
		var _fase = (_t < MP_CUENTA) ? (_t mod 60) : (_t - MP_CUENTA)
		var _s = (_gw / 384) * ((_t < MP_CUENTA) ? 4 : 3) * (1 + max(0, 6 - _fase) * 0.08)
		draw_set_font(global.font_google)
		draw_set_halign(fa_center); draw_set_valign(fa_middle)
		draw_set_colour(c_black)
		for (var _o = 0; _o < 8; _o++)
			draw_text_transformed(_gw / 2 + lengthdir_x(_s * 1.2, _o * 45), _gh / 2 + lengthdir_y(_s * 1.2, _o * 45), _txt, _s, _s, 0)
		draw_set_colour(make_colour_rgb(255, 214, 0))
		draw_text_transformed(_gw / 2, _gh / 2, _txt, _s, _s, 0)
		// Competitivo: aviso arriba mientras dura la cuenta atrás
		if (!is_undefined(global.mp_sala) && global.mp_sala.modo == "comp" && _t < MP_CUENTA)
		{
			var _k = _gw / 384, _av = tr("¡Gana quien llegue primero a la meta!", "First to the goal wins!", "Ganha quem chegar primeiro à meta!", "Vince chi arriva prima al traguardo!", "先到终点者获胜！")
			draw_set_alpha(0.8); draw_set_colour(make_colour_rgb(40, 48, 60))
			draw_roundrect_ext(_gw / 2 - 120 * _k, 6 * _k, _gw / 2 + 120 * _k, 26 * _k, 8 * _k, 8 * _k, false)
			draw_set_alpha(1); draw_set_colour(c_white)
			draw_text_transformed(_gw / 2, 16 * _k, _av, _k, _k, 0)
		}
		draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
	}
}
// En red: aviso para salir de la partida (en vez de la pausa)
if (global.mp_red && global.mp_salir_t > current_time)
{
	var _tx = tr("¿Salir de la partida?", "Leave the match?", "Sair da partida?", "Uscire dalla partita?", "离开比赛？")
	var _t2 = tr("Pulsa Enter (o Start) otra vez", "Press Enter (or Start) again", "Aperte Enter (ou Start) de novo", "Premi di nuovo Invio (o Start)", "再按一次 Enter（或 Start）")
	draw_set_font(global.font_google)
	draw_set_halign(fa_center); draw_set_valign(fa_middle)
	var _s = _gw / 384
	draw_set_alpha(0.75); draw_set_colour(c_black)
	draw_rectangle(_gw / 2 - 110 * _s, _gh / 2 - 22 * _s, _gw / 2 + 110 * _s, _gh / 2 + 22 * _s, false)
	draw_set_alpha(1); draw_set_colour(c_white)
	draw_text_transformed(_gw / 2, _gh / 2 - 8 * _s, _tx, _s, _s, 0)
	draw_set_colour(c_ltgray)
	draw_text_transformed(_gw / 2, _gh / 2 + 9 * _s, _t2, _s * 0.8, _s * 0.8, 0)
	draw_set_colour(c_white)
	draw_set_halign(fa_left); draw_set_valign(fa_top)
}
// Rayas negras entre las vistas de la pantalla dividida
if (!split) exit
draw_set_colour(c_black)
draw_rectangle(_gw / 2 - 1, 0, _gw / 2 + 1, _gh, false)
if (array_length(global.mj_jug) > 2) draw_rectangle(0, _gh / 2 - 1, _gw, _gh / 2 + 1, false)
draw_set_colour(c_white)
