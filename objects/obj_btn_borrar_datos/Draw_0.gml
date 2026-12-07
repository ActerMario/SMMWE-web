// Todo se dibuja con rectángulos en coordenadas enteras para que quede pixelado como el resto de la UI
var cx = camera_get_view_x(view_get_camera(0))
var cy = camera_get_view_y(view_get_camera(0))

// Cuadrado con esquinas recortadas, como spr_social
var caja = function(_x, _y, _w, _h, _col, _alpha) {
    draw_set_color(_col)
    draw_set_alpha(_alpha)
    draw_rectangle(_x + 1, _y, _x + _w - 2, _y + _h - 1, false)
    draw_rectangle(_x, _y + 1, _x + _w - 1, _y + _h - 2, false)
    draw_set_alpha(1)
}

// El botón se sigue dibujando debajo de la advertencia mientras está abierta
if (en_ajustes)
{
    // Mismo estilo que FPS / CRÉDITOS / VSYNC
    var ax = cx + abx, ay = cy + aby
    draw_sprite(spr_settings_minibutton, 0, ax, ay)
    var c_icono = tex_col("SettingsMenuColor", make_colour_rgb(89, 15, 16))
    draw_set_color(c_icono)
    draw_rectangle(ax + 12, ay + 3, ax + 15, ay + 3, false)
    draw_rectangle(ax + 8, ay + 4, ax + 19, ay + 5, false)
    draw_rectangle(ax + 9, ay + 7, ax + 18, ay + 15, false)
    draw_set_color(c_white)
    draw_rectangle(ax + 11, ay + 8, ax + 11, ay + 14, false)
    draw_rectangle(ax + 14, ay + 8, ax + 14, ay + 14, false)
    draw_rectangle(ax + 16, ay + 8, ax + 16, ay + 14, false)
    if (hover == 1)
    {
        anim_h += 0.3
        draw_sprite_ext(spr_nm_buttons_hover, anim_h, ax, ay, 1, 1, 0, c_white, 1)
        draw_sprite_ext(spr_nm_buttons_hover, anim_h, ax + abw, ay, 1, 1, 270, c_white, 1)
        draw_sprite_ext(spr_nm_buttons_hover, anim_h, ax, ay + abh - 2, 1, 1, 90, c_white, 1)
        draw_sprite_ext(spr_nm_buttons_hover, anim_h, ax + abw, ay + abh - 2, 1, 1, 180, c_white, 1)
    }
}
else
{
    var x0 = cx + bx, y0 = cy + by
    if (hover == 1)
        caja(x0, y0, bw, bh, make_colour_rgb(190, 30, 45), 1)
    else
        caja(x0, y0, bw, bh, c_white, 0.23)
    // Papelera
    draw_set_color(c_white)
    draw_rectangle(x0 + 6, y0 + 2, x0 + 9, y0 + 2, false)    // asa
    draw_rectangle(x0 + 3, y0 + 3, x0 + 12, y0 + 4, false)   // tapa
    draw_rectangle(x0 + 4, y0 + 6, x0 + 11, y0 + 13, false)  // cubo
    var hueco = (hover == 1) ? make_colour_rgb(190, 30, 45) : make_colour_rgb(120, 120, 120)
    draw_set_color(hueco)
    draw_rectangle(x0 + 6, y0 + 7, x0 + 6, y0 + 12, false)
    draw_rectangle(x0 + 9, y0 + 7, x0 + 9, y0 + 12, false)
}
if (confirmando)
{
    draw_set_alpha(0.6)
    draw_set_color(c_black)
    draw_rectangle(cx, cy, cx + 384, cy + 216, false)
    draw_set_alpha(1)

    // Ventana
    caja(cx + mx - 1, cy + my - 1, mw + 2, mh + 2, c_white, 1)
    caja(cx + mx, cy + my, mw, mh, make_colour_rgb(32, 32, 40), 1)

    draw_set_font(global.font_google)
    draw_set_halign(fa_center)
    draw_set_valign(fa_top)
    draw_set_color(make_colour_rgb(255, 70, 80))
    draw_text(cx + mx + mw div 2, cy + my + 10, txt_aviso)
    draw_set_color(c_white)
    draw_text_ext(cx + mx + mw div 2, cy + my + 30, txt_detalle, 12, mw - 20)

    // Botones Sí / No
    caja(cx + sx, cy + oy, ow, oh, (hover == 2) ? make_colour_rgb(230, 50, 60) : make_colour_rgb(170, 30, 40), 1)
    caja(cx + nx, cy + oy, ow, oh, (hover == 3) ? make_colour_rgb(120, 120, 130) : make_colour_rgb(80, 80, 90), 1)
    draw_set_color(c_white)
    draw_set_valign(fa_middle)
    draw_text(cx + sx + ow div 2, cy + oy + oh div 2, txt_si)
    draw_text(cx + nx + ow div 2, cy + oy + oh div 2, txt_no)
}
draw_set_halign(fa_left)
draw_set_valign(fa_top)
draw_set_color(c_white)
draw_set_alpha(1)
