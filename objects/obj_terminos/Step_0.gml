var vx = camera_get_view_x(view_get_camera(0)), vy = camera_get_view_y(view_get_camera(0))
var wx = vx + (camera_get_view_width(view_get_camera(0)) - ww) div 2
var wy = vy + (camera_get_view_height(view_get_camera(0)) - wh) div 2
// Botón de cerrar (esquina) y tecla Esc
cierre_hover = (mouse_x >= wx + ww - 20 && mouse_x < wx + ww - 5 && mouse_y >= wy + 3 && mouse_y < wy + 18)
if (keyboard_check_pressed(vk_escape) || (cierre_hover && mouse_check_button_pressed(mb_left)))
{
    snd3dw_play(snd_select_guardabot, 0, false)
    instance_destroy()
    exit
}
// Enlace "Código fuente" (arriba a la izquierda, en la cabecera)
codigo_hover = (mouse_x >= wx + 6 && mouse_x < wx + 6 + string_width(txt_codigo) && mouse_y >= wy + 4 && mouse_y < wy + 17)
if (codigo_hover && mouse_check_button_pressed(mb_left))
{
    snd3dw_play(snd_select_guardabot, 0, false)
    if IS_WEB
        web_open_url(CODIGO_FUENTE_URL)   // se abre al soltar el clic, para que no lo bloqueen como ventana emergente
    else
        url_open(CODIGO_FUENTE_URL)
}
// Desplazamiento: rueda, flechas o arrastrando la barra
scroll = lista_rueda("t", scroll, (mouse_wheel_down() - mouse_wheel_up()) * 24, 100000)
scroll += (keyboard_check(vk_down) - keyboard_check(vk_up)) * 2
var bx = wx + ww - 12, by = wy + 26, bh = wh - 32
if (mouse_check_button_pressed(mb_left) && mouse_x >= bx - 2 && mouse_x < bx + 8 && mouse_y >= by && mouse_y < by + bh)
    arrastrando = true
if (!mouse_check_button(mb_left))
    arrastrando = false
if (arrastrando && scroll_max > 0)
    scroll = (mouse_y - by) / bh * scroll_max
scroll = clamp(scroll, 0, scroll_max)
