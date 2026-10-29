draw_set_font(global.font_google)
draw_set_color(c_letter)
draw_set_halign(fa_center)
draw_text_color(x_pos, (y + 32), string_hash_to_newline(scr_language(0)), c_title, c_title, c_title, c_title, 1)
draw_text(x_pos, (y + 66), string_hash_to_newline(scr_language(1)))
draw_set_halign(fa_left)


// Precarga de texturas de la pantalla de inicio (ver Create). Se dibujan en cada paso mientras dura
// esta pantalla: la imagen de cada página se descarga aparte y solo se sube cuando ya ha llegado
draw_set_alpha(0.004)
for (var _i = 0; _i < array_length(precarga); _i++)
{
    var _s = precarga[_i]
    for (var _f = 0; _f < sprite_get_number(_s); _f++)
        draw_sprite_ext(_s, _f, 0, 0, 1, 1, 0, c_white, 0.004)
}
draw_set_font(global.font_google_legacy)
draw_text(0, 0, "Aa")
draw_set_font(global.font_google)
draw_set_alpha(1)
