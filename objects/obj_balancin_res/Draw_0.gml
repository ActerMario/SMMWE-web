bal_ini()
if (!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0) { bal_fin(); exit }
if (drag == 1)
    rejilla_pinta(grid_selected, drop_lock, x, y, elem, 1, 0, c_white, 1)
else if (mouse_up == 1 && (global.cursor == 0 || global.cursor == 2))
    rejilla_pinta(grid_selected, 0, x, y, elem, 1, 0, c_white, 1)
balancin_pinta(elem, x_draw + elem * 8, y_draw + 8, 0, m_alpha)
if (drag == 0 && (mouse_up == 1 || poder_girar != 0))
{
    if (poder_girar != 2) draw_sprite(spr_move_semisolid, 0, x + 16 * elem - 16, y)
    if (poder_girar != 1) draw_sprite(spr_move_semisolid, 0, x, y)
}
bal_fin()
