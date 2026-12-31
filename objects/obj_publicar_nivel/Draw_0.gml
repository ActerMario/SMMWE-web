var vx = camera_get_view_x(view_get_camera(0)), vy = camera_get_view_y(view_get_camera(0))
var oscuro = tex_col("OnlineLevelsColor", make_colour_rgb(89, 15, 16))
draw_set_font(global.font_google)
// Fondo como obj_superado_bg del original: pantalla en pequeño ampliada 9 veces, texto y franja
if (fase == 0 && t < 52)
    draw_sprite_ext(spr_superado_bg, t * 0.5, vista_x(), vista_y(), 9 * vista_w() / 384, 9 * vista_h() / 216, 0, c_white, 1)
else if (fase == 0 && t < 112)
{
    draw_sprite_ext(spr_superado_bg, 25, vista_x(), vista_y(), 9 * vista_w() / 384, 9 * vista_h() / 216, 0, c_white, 1)
    var _spr = (global.idioma == 0 || global.idioma == 2) ? spr_superado_text : spr_superado_text_en
    draw_sprite(_spr, min((t - 52) * 0.5, 20.5), vx + 85, vy + 104)
}
else
    draw_sprite_ext(spr_superado_bg2, (fase == 0) ? min((t - 112) * 0.5, 12) : 12, vista_x(), vista_y(), 9 * vista_w() / 384, 9 * vista_h() / 216, 0, c_white, 1)
if (fase == 0)
    exit
// Ventana (spr_expand_bg oscurece y spr_window_alert, mismas posiciones que el original)
draw_sprite_ext(spr_expand_bg, 2, vista_x(), vista_y(), vista_w() / 16, vista_h() / 16, 0, c_white, 1)
draw_sprite_stretched(spr_window_alert, 0, vx + 84, vy + 55, 216, 100)
draw_set_halign(fa_center); draw_set_valign(fa_top)
draw_set_color(oscuro)
if (fase == 4)
{
    draw_text_ext(vx + 192, vy + 64, tr("¿Cuándo se podrán leer los comentarios?", "When can players read the comments?", "Quando os comentários poderão ser lidos?", "Quando si potranno leggere i commenti?", "何时可以查看评论？"), 12, 200)
    var _o4 = [tr("En cualquier momento", "At any time", "A qualquer momento", "In qualsiasi momento", "随时"), tr("Tras superar el nivel", "After clearing the course", "Após superar o nível", "Dopo aver superato il livello", "通关后")]
    draw_set_valign(fa_middle)
    for (var i = 0; i < 2; i++)
    {
        var _b4 = vy + 98 + i * 26
        draw_set_color(make_colour_rgb(222, 205, 180)); px_roundrect(vx + 116, _b4 + 1, vx + 267, _b4 + 20, 6, 6, false)
        draw_set_color((opc == i) ? make_colour_rgb(255, 206, 0) : make_colour_rgb(255, 250, 236)); px_roundrect(vx + 116, _b4, vx + 267, _b4 + 19, 6, 6, false)
        draw_set_color(oscuro)
        draw_text(vx + 192, _b4 + 10, _o4[i])
    }
}
else if (fase == 1)
{
    draw_text(vx + 192, vy + 103, txt_publicando)
    draw_sprite_ext(spr_load_image, 0, vx + 350, vy + 186, 1, 1, -t * 8, c_white, 1)
}
else
{
    if (fase == 2)
    {
        draw_text(vx + 192, vy + 89, txt_ok)
        draw_text(vx + 192, vy + 105, "ID: " + codigo)
    }
    else
    {
        draw_set_color(c_red)
        draw_text_ext(vx + 192, vy + 95, error_txt, 12, 200)
    }
    draw_sprite(spr_bt_parent, 0, vx + 136, vy + 130)
    draw_set_valign(fa_middle)
    draw_set_color(oscuro)
    draw_text(vx + 192, vy + 141, (fase == 2) ? txt_copiar : txt_salir)
    if (hover)
    {
        anim += 0.3
        esquina_hover(spr_nm_buttons_hover, anim, vx + 136, vy + 130, 1, 1, 0, c_white, 1)
        esquina_hover(spr_nm_buttons_hover, anim, vx + 248, vy + 130, 1, 1, 270, c_white, 1)
        esquina_hover(spr_nm_buttons_hover, anim, vx + 136, vy + 151, 1, 1, 90, c_white, 1)
        esquina_hover(spr_nm_buttons_hover, anim, vx + 248, vy + 151, 1, 1, 180, c_white, 1)
    }
}
draw_set_halign(fa_left); draw_set_valign(fa_top)
