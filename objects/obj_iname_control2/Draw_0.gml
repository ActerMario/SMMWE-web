if sprite_exists(back)
{
    gpu_set_blendenable(0)
    draw_sprite_ext(back, 0, camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), 0.5, 0.5, 0, c_white, 1)
    gpu_set_blendenable(1)
}
draw_sprite_ext(spr_expand_bg, 1, camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), (camera_get_view_width(view_get_camera(0)) / 16), (camera_get_view_height(view_get_camera(0)) / 16), 0, c_white, 1)
draw_sprite_ext(sprite_index, 0, camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), 1, 1, 0, c_white, 1)
draw_set_font(global.font_google)
draw_set_color(c_white)
draw_set_halign(fa_center)
draw_text((x + 80), (y + 23), modo_registro ? string_upper(txt_titulo_registro) : txt_titulo)
// Guardar contraseña (en modo crear cuenta ese hueco lo ocupa el tercer recuadro)
draw_set_halign(fa_left)
draw_set_valign(fa_middle)
if (!modo_registro)
{
    // El sprite tiene 4 px de margen: la casilla visible queda alineada con los recuadros
    draw_sprite(spr_login_password_check, guardar_clave ? 1 : 0, x + 10, y + 141)
    draw_text(x + 28, y + 147, txt_guardar)
}
// Mensaje de error / estado
if (mensaje != "")
{
    draw_set_halign(fa_center)
    draw_set_color(make_color_rgb(255, 90, 90))
    draw_text(x + 80, modo_registro ? y + 70 : y + 84, mensaje)
}
// Enlaces ("Crear una cuenta" <-> "Iniciar sesión")
var txt_enlace = modo_registro ? txt_iniciar : txt_crear
var hover_crear = (mouse_x >= x + 14 && mouse_x < x + 14 + string_width(txt_enlace) && mouse_y >= y + 170 && mouse_y < y + 184)
var hover_term = (mouse_x >= x + 146 - string_width(txt_terminos) && mouse_x < x + 146 && mouse_y >= y + 170 && mouse_y < y + 184)
draw_set_halign(fa_left)
draw_set_color(c_color); draw_set_alpha(hover_crear ? 0.6 : 1)
draw_text(x + 14, y + 177, txt_enlace)
draw_set_halign(fa_right); draw_set_alpha(hover_term ? 0.6 : 1)
draw_text(x + 146, y + 177, txt_terminos)
draw_set_alpha(1)
// Mando de la tele: lo dibujado a mano también se puede elegir (casilla y enlaces)
tv_zonas = [[x + 14, y + 170, x + 14 + string_width(txt_enlace), y + 184], [x + 146 - string_width(txt_terminos), y + 170, x + 146, y + 184]]
if (!modo_registro) array_push(tv_zonas, [x + 12, y + 143, x + 28 + string_width(txt_guardar), y + 155])
draw_set_color(c_white)
draw_set_halign(fa_left)
draw_set_valign(fa_top)
