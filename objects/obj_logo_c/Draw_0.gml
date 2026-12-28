draw_set_font(global.font_google)
draw_set_color(c_letter)
draw_set_halign(fa_center)
// En la 3.5.1 el título sale al doble de tamaño
draw_text_transformed_colour(x_pos, (y + 27), string_hash_to_newline(scr_language(0)), 2, 2, 0, c_title, c_title, c_title, c_title, 1)
draw_text(x_pos, (y + 66), string_hash_to_newline(scr_language(1)))
draw_set_halign(fa_left)


// Precarga de texturas de la pantalla de inicio (ver Create). Se dibujan en cada paso mientras dura
// esta pantalla (la imagen de cada página se descarga aparte y solo se sube cuando ya ha llegado),
// sobre una superficie pequeña que no se ve, para que no quede nada en la pantalla
if (!surface_exists(precarga_sup))
    precarga_sup = surface_create(8, 8)
surface_set_target(precarga_sup)
for (var _i = 0; _i < array_length(precarga); _i++)
{
    var _s = precarga[_i]
    for (var _f = 0; _f < sprite_get_number(_s); _f++)
        draw_sprite(_s, _f, 0, 0)
}
draw_set_font(global.font_google_legacy)
draw_text(0, 0, "Aa")
draw_set_font(global.font_google)
surface_reset_target()

// Enter, clic o toque: no hace falta esperar los 4 segundos
if (!variable_instance_exists(id, "logo_t")) logo_t = current_time
if (current_time - logo_t > 700 && (keyboard_check_pressed(vk_enter) || mouse_check_button_pressed(mb_left)))
{
    with (obj_persistent) if (alarm[4] > 1) alarm[4] = 1
}
