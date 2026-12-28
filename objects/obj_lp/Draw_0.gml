if (ancho_completo)
{
    // Candado y principio de spr_lg2 + final redondeado del recuadro largo (spr_lg)
    draw_sprite_part(spr_lg2, image_index, 0, 0, 80, 20, x, y)
    if (global.hd)
        draw_sprite_part(spr_lg, image_index, 80, 0, 52, 20, x + 80, y)
    else
        // La trama del recuadro largo va al revés que la del corto: dándole la vuelta en vertical encajan
        draw_sprite_part_ext(spr_lg, image_index, 80, 0, 52, 20, x + 80, y + 20, 1, -1, c_white, 1)
}
else
    draw_self()
draw_set_font(global.font_google)
string_l = string_length(new_texto)
if (string_l > 13)
    string_l = 13
new_string = string_repeat("*", string_l)
draw_set_color(c_black)
draw_text((x + 20), (y + 2), string_hash_to_newline(new_string))

