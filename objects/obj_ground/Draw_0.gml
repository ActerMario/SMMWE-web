event_inherited()
// Esquinas de rampa encima de la pieza normal (ver scr_auto_tile_slope)
if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0) || outside_view())
    exit
if (!variable_instance_exists(id, "rampa_ov1"))
    exit
if (rampa_ov1 >= 0)
    draw_sprite_ext(sprite_index, rampa_ov1, x_draw, y_draw, s_scalex, s_scaley, rotacion, c_white, m_alpha)
if (rampa_ov2 >= 0)
    draw_sprite_ext(sprite_index, rampa_ov2, x_draw, y_draw, s_scalex, s_scaley, rotacion, c_white, m_alpha)
