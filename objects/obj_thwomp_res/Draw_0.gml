bal_ini()
if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0))
    exit
if (drag == 1)
    rejilla_pinta(grid_selected, drop_lock, x, y, 1, 1, 0, c_white, 1)
else if (mouse_up == 1 && global.cursor == 0)
    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
if (paracaidas == 1)
    draw_sprite(p_sprite, global.apariencia, (x_draw + para_x), (y_draw - para_y))
if (progresivo >= 10)   // de aire
    thwomp_aire_silueta(x_draw + crece_dx(), y_draw + crece_dy(), s_scalex, s_scaley, c_white, m_alpha * 0.5)
draw_sprite_ext(sprite_index, image_index, x_draw + crece_dx(), y_draw + crece_dy(), s_scalex, s_scaley, 0, c_white, m_alpha)
if (wings == 1)
    draw_sprite(w_sprite, global.apariencia, (x_draw + wings_x), (y_draw - wings_y))
if (mouse_up == 1 && drag == 0 && global.cursor == 2)
    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
if (drag == 0)
{
    if (direct_t == 0)
    {
        // Todas las direcciones
        draw_sprite(spr_button_change_thwomp_todas, 0, (x + 16), (y + 16))   // el rombo de OpenWE (Torpedo Ted) en el recuadro de la flecha
    }
    else
        draw_sprite_ext(spr_button_change_thwomp, 0, (x + 16), (y + 16), 1, 1, rotacion, c_white, 1)
}
// Rayo de las estrellas (1 naranja, 2 azul), animado
if ((progresivo mod 10) >= 1)
    draw_sprite((((progresivo mod 10) >= 2) ? spr_energy_lvl2_element : spr_energy_element), ((current_time div 90) mod 8), (x + 17), (y + 15))   // el dibujo de la 3.6.0
bal_fin()
