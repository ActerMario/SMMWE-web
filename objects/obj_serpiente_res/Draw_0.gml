bal_ini()
if (!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0) { bal_fin(); exit }
if (drag == 1)
    rejilla_pinta(grid_selected, drop_lock, x, y, elem mod 100, 1, 0, c_white, 1)
else if (mouse_up == 1 && (global.cursor == 0 || global.cursor == 2))
    rejilla_pinta(grid_selected, 0, x, y, elem mod 100, 1, 0, c_white, 1)
serp_ed_dibujar()
bal_fin()
