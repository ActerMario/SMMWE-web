// Si ya estaban puestos se quitan antes, para no dejar botones invisibles repetidos
if (vk_saltos == 1)
    event_user(5)
vk_pausa = 0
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
var _tk = [global.saltar, global.saltar_spin, global.lanzar_agarrar, 13, (global.sm4j_style == 1) ? 17 : global.lanzar_agarrar]
// La pausa no funciona ni en el editor ni en la pantalla de inicio
vk_pausa = (room != rm_editor && room != rm_title) ? 1 : 0
for (var _i = 4; _i < 9; _i++)
{
    if (_i == 7 && vk_pausa == 0) continue
    _z = tactil_tecla(_i)   // (sitio y tamaño elegidos: scr_ajustes2)
    mobile_keys[_i] = virtual_key_add((_z[0] + _px) * s, (_z[1] + _py) * _sy, _z[2] * s, _z[3] * _sy, _tk[_i - 4])
}
vk_saltos = 1

