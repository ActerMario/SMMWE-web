var vx = camera_get_view_x(view_get_camera(0)), vy = camera_get_view_y(view_get_camera(0))
if (orienta)
{
    zona_orienta_dibujar(vx, vy)
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    exit
}
var oscuro = make_colour_rgb(89, 15, 16)
// Fondo oscurecido y ventana blanca con cabecera amarilla
draw_set_alpha(0.5); draw_set_color(c_black)
draw_rectangle(vx - global.vdx, vy - global.vdy, vx + 384 + global.vdx, vy + 216 + global.vdy, false)
draw_set_alpha(1)
draw_set_color(c_white);                       draw_rectangle(vx + 54, vy + 52, vx + 329, vy + 163, false)
draw_set_color(make_colour_rgb(249, 195, 0)); draw_rectangle(vx + 54, vy + 52, vx + 329, vy + 61, false)
// Cerrar
draw_set_color((hover == -1) ? make_colour_rgb(60, 60, 60) : c_black)
draw_rectangle(vx + 310, vy + 57, vx + 324, vy + 71, false)
draw_set_color(c_white)
for (var k = 0; k < 7; k++)
{
    draw_rectangle(vx + 313 + k, vy + 60 + k, vx + 314 + k, vy + 61 + k, false)
    draw_rectangle(vx + 320 - k, vy + 60 + k, vx + 321 - k, vy + 61 + k, false)
}
draw_set_font(global.font_google)
draw_set_halign(fa_center); draw_set_valign(fa_middle)
draw_set_color(oscuro)
draw_text_ext(vx + 192, vy + 102, texto, 12, 270)
// Botón Sí
draw_sprite(spr_bt_parent, 0, vx + 136, vy + 132)
draw_set_color(oscuro)
draw_text(vx + 192, vy + 143, txt_si)
if (hover == 1)
{
    anim += 0.3
    draw_sprite_ext(spr_nm_buttons_hover, anim, vx + 136, vy + 132, 1, 1, 0, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim, vx + 248, vy + 132, 1, 1, 270, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim, vx + 136, vy + 153, 1, 1, 90, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim, vx + 248, vy + 153, 1, 1, 180, c_white, 1)
}
draw_set_halign(fa_left); draw_set_valign(fa_top)
