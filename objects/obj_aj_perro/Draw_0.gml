draw_self()
draw_sprite(spr_aj_perrito, 0, x - 21, y - 1)   // el perrito, para quien no sepa quién es Perrazo
draw_set_font(global.font_google)
draw_set_color(tex_col("SettingsMenuColor", make_colour_rgb(89, 15, 16)))
draw_text(x + 25, y + 1, scr_language((global.perro_deshace == 1) ? 30 : 31))
if (effect_hover == 1)
    aj_hover(x, y - 1)
