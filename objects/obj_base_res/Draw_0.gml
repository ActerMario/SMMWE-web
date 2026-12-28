bal_ini()
if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0))
    exit
if (drag == 1)
    rejilla_pinta(grid_selected, drop_lock, x, y, image_xscale, image_yscale, 0, c_white, 1)
else if (mouse_up == 1 && global.cursor == 0)
    rejilla_pinta(grid_selected, 0, x, y, image_xscale, image_yscale, 0, c_white, 1)
// Al agrandarse (expand) crece desde el centro
draw_sprite_ext(sprite_index, base_subimagen(), (x_draw + 16 - 16 * s_scalex), (y_draw + 16 - 16 * s_scaley), s_scalex, s_scaley, 0, c_white, 1)
// (la burbuja con cuántas monedas o llaves pide va en Draw End, encima de todo)
if (mouse_up == 1 && drag == 0 && global.cursor == 2)
    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
bal_fin()
