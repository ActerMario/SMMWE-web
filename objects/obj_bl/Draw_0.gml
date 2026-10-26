var cargando = (instance_exists(obj_iname_control2) && obj_iname_control2.req != -1)
if (!cargando)
{
    draw_self()
    exit
}
// Mientras se inicia sesión: botón rojo oscuro con el indicador de carga girando (como en el original)
draw_set_color(make_color_rgb(89, 15, 16))
draw_rectangle(x, y, x + sprite_width - 1, y + sprite_height - 1, false)
draw_sprite_ext(spr_load_image, 1, x + sprite_width / 2, y + sprite_height / 2, 1, 1, -current_time * 0.36, c_white, 1)
draw_set_color(c_white)
