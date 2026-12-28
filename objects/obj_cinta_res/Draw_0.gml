bal_ini()
if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0))
    { bal_fin(); exit }
if (drag == 1)
    cinta_ed_rejilla((drop_lock == 1) ? 1 : 0, (floor(((mouse_x + xx) / 16)) * 16), (floor(((mouse_y + yy) / 16)) * 16))
else if ((mouse_up == 1) && (global.cursor == 0))
    cinta_ed_rejilla(0, x, y)
if (size_y == 4 || size_y == 5)
{
    var _fl = (direct_t == 1) ? 2 : 0
    if (color != 0) _fl++
    cinta_inc_pinta(cinta_inc_spr(0), cinta_inc(size_y), size_x, x_draw, y_draw, -1 - _fl, c_white, 1)
}
else
for (h = 0; h < size_x; h++)
{
    if (h == 0)
    {
        if (direct_t == 1)
            index = 0
        else
            index = 3
    }
    else if (h == (size_x - 1))
    {
        if (direct_t == 1)
            index = 2
        else
            index = 5
    }
    else if (direct_t == 1)
        index = 1
    else
        index = 4
    draw_sprite(sprite_index, index, (x_draw + (h * 16)), y_draw)
}
if (drag == 0)
{
    if (draw_p == 1 || (draw_p == 0 && mouse_up == 1))
        draw_sprite_ext(spr_move_puentes, (draw_p == 1) ? anim : 0, (x + ((16 * size_x) - 16)), cinta_fin_y(), 1, 1, 0, c_white, 1)
    if (draw_p == 2 || (draw_p == 0 && mouse_up == 1 && riel_flecha_propia_x() != x + 8))
        draw_sprite_ext(spr_move_puentes, (draw_p == 2) ? anim : 0, x, y, 1, 1, 0, c_white, 1)
    if (draw_p == 0)
        draw_sprite_ext(spr_change_direction, direct_t, (riel_flecha_propia_x() - 9), (cinta_flecha_y() - 10), 1, 1, 0, c_white, 1)
}
if ((mouse_up == 1) && ((drag == 0) && (global.cursor == 2)))
    cinta_ed_rejilla(0, x, y)
bal_fin()
