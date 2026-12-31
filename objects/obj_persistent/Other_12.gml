// Si ya estaban puestos se quitan antes, para no dejar botones invisibles repetidos
if (vk_movimientos == 1)
    event_user(4)
s = (filter + 1)
// Los toques de los botones virtuales se miden en coordenadas de la interfaz (GUI), no en
// píxeles de la página: en la web la ventana cambia de tamaño pero la GUI no
// (en la web los 384x216 ocupan siempre toda la GUI, también si se ve más; en PC y Android la GUI es lo que se ve)
s = display_get_gui_width() / global.gw
var _sy = display_get_gui_height() / global.gh, _px = 0
if (!IS_WEB)
{
    s = display_get_gui_width() / (global.gw + 2 * global.pant_dx)
    _sy = display_get_gui_height() / (global.gh + 2 * global.pant_dy)
    _px = global.pant_dx
}
vk_ancho = window_get_width()
vk_lados = vk_dx() * 1000 + vk_dy()
var _py = IS_WEB ? 0 : global.pant_dy, _z
var _tk = [global.arriba, global.abajo, global.izquierda, global.derecha]
for (var _i = 0; _i < 4; _i++)
{
    _z = tactil_tecla(_i)   // (sitio y tamaño elegidos: scr_ajustes2)
    mobile_keys[_i] = virtual_key_add((_z[0] + _px) * s, (_z[1] + _py) * _sy, _z[2] * s, _z[3] * _sy, _tk[_i])
}
vk_movimientos = 1

