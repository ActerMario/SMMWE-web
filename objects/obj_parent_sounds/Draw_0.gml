bal_ini()
// Pegado a algo: pequeñito, en la esquina de abajo de su casilla
if (elem == 1 && pega != noone && drag == 0)
{
	if (obj_levelmanager.editor == 0 || outside_view()) { bal_fin(); exit }
	if (mouse_up == 1) rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	draw_sprite_ext(sprite_index, image_index, x_draw + 6, y_draw + 6, 0.625 * s_scalex, 0.625 * s_scaley, 0, c_white, m_alpha)
}
else event_inherited()
bal_fin()
