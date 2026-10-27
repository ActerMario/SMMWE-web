var vx = camera_get_view_x(view_get_camera(0)), vy = camera_get_view_y(view_get_camera(0))
var vw = camera_get_view_width(view_get_camera(0)), vh = camera_get_view_height(view_get_camera(0))
var wx = vx + (vw - ww) div 2, wy = vy + (vh - wh) div 2
var oscuro = make_colour_rgb(89, 15, 16), amarillo = make_colour_rgb(253, 203, 0), crema = make_colour_rgb(250, 228, 192)
// Fondo oscurecido
draw_set_alpha(0.6); draw_set_color(c_black)
draw_rectangle(vx, vy, vx + vw, vy + vh, false)
draw_set_alpha(1)
// Marco oscuro con esquinas recortadas (estilo pixel), cuerpo crema y cabecera amarilla
draw_set_color(oscuro)
draw_rectangle(wx, wy - 2, wx + ww - 1, wy + wh + 1, false)
draw_rectangle(wx - 2, wy, wx + ww + 1, wy + wh - 1, false)
draw_rectangle(wx - 1, wy - 1, wx + ww, wy + wh, false)
draw_set_color(crema)
draw_rectangle(wx + 1, wy, wx + ww - 2, wy + wh - 1, false)
draw_rectangle(wx, wy + 1, wx + ww - 1, wy + wh - 2, false)
draw_set_color(amarillo)
draw_rectangle(wx + 1, wy, wx + ww - 2, wy + 20, false)
draw_rectangle(wx, wy + 1, wx + ww - 1, wy + 20, false)
draw_set_color(oscuro)
draw_rectangle(wx, wy + 21, wx + ww - 1, wy + 21, false)
draw_set_font(global.font_google)
draw_set_halign(fa_center); draw_set_valign(fa_middle)
draw_text(wx + ww / 2, wy + 10, titulo)
draw_set_halign(fa_left); draw_set_valign(fa_top)
// Cerrar
draw_sprite_ext(spr_button_close, 0, wx + ww - 20, wy + 3, 1, 1, 0, cierre_hover ? c_ltgray : c_white, 1)
// Texto en una superficie del tamaño del cuerpo, a 1x para que se vea pixelado como el resto del juego
var cw = ww - 26, ch = wh - 30
if (!surface_exists(superficie))
    superficie = surface_create(cw, ch)
surface_set_target(superficie)
draw_clear_alpha(c_black, 0)
draw_set_color(oscuro)
draw_text_ext(0, 2 - round(scroll), texto, 12, cw - 4)
surface_reset_target()
scroll_max = max(0, string_height_ext(texto, 12, cw - 4) + 6 - ch)
draw_surface(superficie, wx + 8, wy + 25)
// Barra de desplazamiento
var bx = wx + ww - 12, by = wy + 26, bh = wh - 32
draw_set_color(make_colour_rgb(230, 196, 150))
draw_rectangle(bx, by, bx + 5, by + bh, false)
var th = (scroll_max > 0) ? max(16, bh * ch / (ch + scroll_max)) : bh
var ty = by + ((scroll_max > 0) ? (bh - th) * scroll / scroll_max : 0)
draw_set_color(amarillo); draw_rectangle(bx, ty, bx + 5, ty + th, false)
draw_set_color(oscuro); draw_rectangle(bx, ty, bx + 5, ty + th, true)
draw_set_color(c_white)
