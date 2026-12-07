var vx = camera_get_view_x(view_get_camera(0)), vy = camera_get_view_y(view_get_camera(0))
var vw = camera_get_view_width(view_get_camera(0)), vh = camera_get_view_height(view_get_camera(0))
var oscuro = tex_col("OnlineLevelsColor", make_colour_rgb(89, 15, 16)), amarillo = make_colour_rgb(249, 195, 0), crema = make_colour_rgb(250, 226, 190)
var x0 = vx + wx, y0 = vy + wy
// Fondo oscurecido
draw_set_alpha(0.5); draw_set_color(c_black)
draw_rectangle(vx, vy, vx + vw, vy + vh, false)
draw_set_alpha(1)
// Ventana: cabecera amarilla, franja blanca con el aviso y cuerpo crema
draw_set_color(crema);    draw_rectangle(x0, y0, x0 + ww - 1, y0 + wh - 1, false)
draw_set_color(amarillo); draw_rectangle(x0, y0, x0 + ww - 1, y0 + 13, false)
draw_set_color(c_white);  draw_rectangle(x0, y0 + 14, x0 + ww - 1, y0 + 51, false)
draw_set_font(global.font_google)
draw_set_halign(fa_center); draw_set_valign(fa_middle)
draw_set_color(oscuro)
draw_text(x0 + ww / 2, y0 + 7, titulo)
draw_text(x0 + ww / 2, y0 + 26, aviso[0])
draw_text(x0 + ww / 2, y0 + 38, aviso[1])
// Cerrar (cuadro negro con la X blanca)
draw_set_color((hover == -1) ? make_colour_rgb(60, 60, 60) : c_black)
draw_rectangle(x0 + 287, y0 + 6, x0 + 301, y0 + 20, false)
draw_set_color(c_white)
for (var k = 0; k < 7; k++)
{
    draw_rectangle(x0 + 290 + k, y0 + 9 + k, x0 + 291 + k, y0 + 10 + k, false)
    draw_rectangle(x0 + 297 - k, y0 + 9 + k, x0 + 298 - k, y0 + 10 + k, false)
}
// Motivos: el elegido en rojo oscuro con letras amarillas
for (var i = 0; i < 4; i++)
{
    var _bx = vx + 78, _by = vy + 75 + round(i * 23.5)
    var _sel = (motivo == i)
    draw_set_color(make_colour_rgb(222, 205, 180)); draw_rectangle(_bx, _by + 1, _bx + 225, _by + 20, false)
    draw_set_color(_sel ? oscuro : c_white);        draw_rectangle(_bx, _by, _bx + 225, _by + 18, false)
    draw_set_color(_sel ? make_colour_rgb(253, 203, 0) : oscuro)
    draw_text(_bx + 113, _by + 10, motivos[i])
    if (hover == i && !_sel)
    {
        anim += 0.3
        draw_sprite_ext(spr_nm_buttons_hover, anim, _bx, _by, 1, 1, 0, c_white, 1)
        draw_sprite_ext(spr_nm_buttons_hover, anim, _bx + 226, _by, 1, 1, 270, c_white, 1)
        draw_sprite_ext(spr_nm_buttons_hover, anim, _bx, _by + 19, 1, 1, 90, c_white, 1)
        draw_sprite_ext(spr_nm_buttons_hover, anim, _bx + 226, _by + 19, 1, 1, 180, c_white, 1)
    }
}
// Botón Reportar
var _rx = vx + 135, _ry = vy + 172
draw_sprite(spr_bt_parent, (req != -1) ? 1 : 0, _rx, _ry)
draw_set_color((req != -1) ? c_white : oscuro)
draw_text(_rx + 56, _ry + 11, txt_reportar)
if (hover == 4)
{
    anim += 0.3
    draw_sprite_ext(spr_nm_buttons_hover, anim, _rx, _ry, 1, 1, 0, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim, _rx + 112, _ry, 1, 1, 270, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim, _rx, _ry + 21, 1, 1, 90, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim, _rx + 112, _ry + 21, 1, 1, 180, c_white, 1)
}
draw_set_halign(fa_left); draw_set_valign(fa_top)
