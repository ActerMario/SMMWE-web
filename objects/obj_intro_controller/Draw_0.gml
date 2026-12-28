if (date == 1)
{
    draw_set_font(global.font_google)
    draw_set_color(c_white)
    draw_set_alpha(alpha)
    draw_sprite_ext(spr_calendar, 0, 16 - global.vdx, 16 - global.vdy, 1, 1, 0, c_white, alpha)
    draw_text(34 - global.vdx, 13 - global.vdy, string_hash_to_newline((day)))
    draw_set_alpha(1)
}
if (ready >= 3)
{
    intro5_dibuja()   // HD, como en la 5.0.0 (scr_anim_hover)
    exit
}
draw_sprite(spr_letters_super, 0, (x + 96), (y + 36))
// En diciembre, gorro de Papá Noel sobre la "S" de SUPER
if (current_month == 12)
    draw_sprite(spr_gorro_navidad, 0, (x + 89), (y + 27))
draw_sprite(spr_letters, 0, (x + 96), (y + 57))
draw_sprite(spr_letters, 1, (x + 119), (y + 57))
draw_sprite(spr_letters, 2, (x + 138), (y + 57))
draw_sprite(spr_letters, 3, (x + 157), (y + 57))
draw_sprite(spr_letters, 4, (x + 165), (y + 57))
draw_sprite(spr_letters, 0, (x + 195), (y + 57))
draw_sprite(spr_letters, 1, (x + 218), (y + 57))
draw_sprite(spr_letters, 5, (x + 237), (y + 57))
draw_sprite(spr_letters, 6, (x + 256), (y + 57))
draw_sprite(spr_letters, 2, (x + 273), (y + 57))
if (we_ver == 1)
    draw_sprite_ext(spr_we, 0, (x + 214 + 37 * (1 - we_esc)), (y + 90 + 7 * (1 - we_esc)), we_esc, we_esc, 0, c_white, 1)


