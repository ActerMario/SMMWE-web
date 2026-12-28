if instance_exists(obj_panel_expand)
{
    if (rueda_moviendo()) exit   // los dibuja la animación (scr_rueda)
    // Circulito de la página a la que lleva (sus huecos y su color)
    var _e5 = rueda_esc5(), _d5 = 14.5 * (1 - _e5)   // crecen a la vez que la grande
    var _pm = obj_panel_expand.value - 2, _xm = x
    if (image_index == 1) { _pm = obj_panel_expand.value; _xm = x + 1 }
    if (_pm >= 0 && _pm < 14)
    {
        // con las cartas que tiene esa página
        rueda_pinta(false, _pm, _xm + 14, y + 15, 0.5 * _e5, 0, 0, 1)
    }
    if (image_index == 0)
    {
        if (obj_panel_expand.value != 1)
            draw_sprite_ext(sprite_index, image_index, x + _d5, y + _d5, image_xscale * _e5, image_yscale * _e5, image_angle, image_blend, image_alpha);
    }
    else if (obj_panel_expand.value != 14)
        draw_sprite_ext(sprite_index, image_index, x + _d5, y + _d5, image_xscale * _e5, image_yscale * _e5, image_angle, image_blend, image_alpha);
}
