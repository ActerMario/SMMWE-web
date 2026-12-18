if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0) || outside_view())
    exit
if (drag == 1)
    draw_sprite_ext(grid_selected, drop_lock, x, y, 1, 1, 0, c_white, 1)
else if (mouse_up == 1 && global.cursor == 0)
    draw_sprite_ext(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
if (paracaidas == 1)
    draw_sprite_ext(p_sprite, global.apariencia, (x_draw + para_x), (y_draw - para_y), s_scalex, s_scaley, 1, c_white, m_alpha)
if (object_index == obj_ground && relieve_3dw_ed() && s_scalex == 1 && s_scaley == 1 && rotacion == 0)
    relieve_3dw_pinta(sprite_index, image_index, x_draw, y_draw, -0.5, c_white, m_alpha)
else
    draw_sprite_ext(sprite_index, image_index, x_draw + crece_dx(), y_draw + crece_dy(), s_scalex, s_scaley, rotacion, c_white, m_alpha)
if (wings == 1)
    draw_sprite_ext(w_sprite, global.apariencia, (x_draw + wings_x), (y_draw - wings_y), s_scalex, s_scaley, 1, c_white, m_alpha)
if (mouse_up == 1 && drag == 0 && global.cursor == 2)
    draw_sprite_ext(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)

