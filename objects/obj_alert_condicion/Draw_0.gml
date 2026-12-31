if (lose == 1 || gana == 1)
    position = 0
draw_set_alpha(alpha)
if (room == rm_guardabot_play)
{
    var _cx = camera_get_view_x(view_get_camera(0))
    var _cy = camera_get_view_y(view_get_camera(0))
    draw_sprite(spr_cond_alert, 0, _cx + 54 + 6, _cy + 98 - position)
    if (global.condiciones_type != 0)
    {
        if (cond_vale(global.condiciones_object)) cond_pinta(global.condiciones_object, _cx + 74, _cy + 108 - position, 28)
    }
    else if (global.apariencia == 3)
        draw_sprite(spr_cond_icons_coins, global.condiciones_count, _cx + 65 + 6, _cy + 105 - position)
    else
        draw_sprite(spr_cond_icons, global.condiciones_count, _cx + 65 + 6, _cy + 105 - position)
    draw_set_font(global.font_google)
    draw_set_color(c_white)
    if (global.condiciones_type != 0) draw_text_ext(_cx + 112, _cy + ((lose == 1 || gana == 1) ? 100 : 106) - position, cond_texto(), 10, 200)
    else draw_text(_cx + 106 + 6, _cy + 101 - position, string_hash_to_newline(texto[cond_count]))
    if (gana == 1)
    {
        draw_set_color(make_colour_rgb(255, 230, 80))
        draw_text(_cx + 112, _cy + 127, tr("¡Condición especial cumplida!", "Clear condition met!", "Condição especial cumprida!", "Condizione speciale soddisfatta!", "已达成条件！"))
    }
    if (lose == 1)
    {
        draw_set_color(make_colour_rgb(255, 112, 51))
        draw_text(_cx + 106 + 6, _cy + 127, string_hash_to_newline(scr_language(171)))
    }
}
draw_set_alpha(1)
