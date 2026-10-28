var vx = camera_get_view_x(view_get_camera(0)), vy = camera_get_view_y(view_get_camera(0))
var oscuro = make_colour_rgb(89, 15, 16)
draw_set_font(global.font_google)
draw_set_halign(fa_center); draw_set_valign(fa_middle)
if (fase == 0)
{
    // ¡NIVEL SUPERADO!: mosaico que tapa la pantalla y el texto animado (como obj_superado_bg)
    if (t < 26)
    {
        for (var i = 0; i < 9; i++)
            for (var j = 0; j < 9; j++)
                draw_sprite(spr_superado_bg, t, vx + i * 43, vy + j * 24)
    }
    else
    {
        draw_set_color(make_colour_rgb(255, 206, 10))
        draw_rectangle(vx, vy, vx + 384, vy + 216, false)
        var _spr = (global.idioma == 0 || global.idioma == 2) ? spr_superado_text : spr_superado_text_en
        draw_sprite(_spr, min((t - 26) * 0.5, sprite_get_number(_spr) - 1), vx + 192 - sprite_get_width(_spr) / 2, vy + 100)
    }
}
else
{
    // Fondo amarillo y ventana blanca con cabecera amarilla
    draw_set_color(make_colour_rgb(236, 185, 8))
    draw_rectangle(vx, vy, vx + 384, vy + 216, false)
    draw_set_color(c_white);                       draw_rectangle(vx + 84, vy + 55, vx + 299, vy + 154, false)
    draw_set_color(make_colour_rgb(249, 195, 0)); draw_rectangle(vx + 84, vy + 55, vx + 299, vy + 63, false)
    draw_set_color(oscuro)
    if (fase == 1)
    {
        draw_text(vx + 192, vy + 111, txt_publicando)
        // Círculo de carga abajo a la derecha
        draw_sprite_ext(spr_load_image, 1, vx + 366, vy + 198, 1, 1, -current_time * 0.36, c_white, 1)
    }
    else
    {
        if (fase == 2)
        {
            draw_text(vx + 192, vy + 97, txt_ok)
            draw_text(vx + 192, vy + 113, "ID: " + codigo)
        }
        else
            draw_text_ext(vx + 192, vy + 103, error_txt, 12, 200)
        draw_sprite(spr_bt_parent, 0, vx + 136, vy + 130)
        draw_set_color(oscuro)
        draw_text(vx + 192, vy + 141, (fase == 2) ? txt_copiar : txt_salir)
        if (hover)
        {
            anim += 0.3
            draw_sprite_ext(spr_nm_buttons_hover, anim, vx + 136, vy + 130, 1, 1, 0, c_white, 1)
            draw_sprite_ext(spr_nm_buttons_hover, anim, vx + 248, vy + 130, 1, 1, 270, c_white, 1)
            draw_sprite_ext(spr_nm_buttons_hover, anim, vx + 136, vy + 151, 1, 1, 90, c_white, 1)
            draw_sprite_ext(spr_nm_buttons_hover, anim, vx + 248, vy + 151, 1, 1, 180, c_white, 1)
        }
    }
}
draw_set_halign(fa_left); draw_set_valign(fa_top)
