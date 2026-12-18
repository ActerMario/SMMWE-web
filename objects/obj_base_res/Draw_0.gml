if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0))
    exit
if (drag == 1)
    draw_sprite_ext(grid_selected, drop_lock, x, y, image_xscale, image_yscale, 0, c_white, 1)
else if (mouse_up == 1 && global.cursor == 0)
    draw_sprite_ext(grid_selected, 0, x, y, image_xscale, image_yscale, 0, c_white, 1)
// Al agrandarse (expand) crece desde el centro
draw_sprite_ext(sprite_index, 0, (x_draw + 16 - 16 * s_scalex), (y_draw + 16 - 16 * s_scaley), s_scalex, s_scaley, 0, c_white, 1)
if (object_index != obj_base_res && drag == 0)
    base_burbuja(x_draw, y_draw, (object_index == obj_keybase_res), progresivo)
if (mouse_up == 1 && drag == 0 && global.cursor == 2)
    draw_sprite_ext(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
