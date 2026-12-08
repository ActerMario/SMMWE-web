// Rayas negras entre las vistas de la pantalla dividida
if (!split) exit
var _gw = display_get_gui_width(), _gh = display_get_gui_height()
draw_set_colour(c_black)
draw_rectangle(_gw / 2 - 1, 0, _gw / 2 + 1, _gh, false)
if (array_length(global.mj_jug) > 2) draw_rectangle(0, _gh / 2 - 1, _gw, _gh / 2 + 1, false)
draw_set_colour(c_white)
