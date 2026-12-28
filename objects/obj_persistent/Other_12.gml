// Si ya estaban puestos se quitan antes, para no dejar botones invisibles repetidos
if (vk_movimientos == 1)
    event_user(4)
s = (filter + 1)
// Los toques de los botones virtuales se miden en coordenadas de la interfaz (GUI), no en
// píxeles de la página: en la web la ventana cambia de tamaño pero la GUI no
// (384x216 ocupan siempre toda la GUI, también si se ve más: en la APK los toques llegan así, PickMe.java)
s = display_get_gui_width() / global.gw
var _sy = display_get_gui_height() / global.gh, _lx = -vk_dx(), _ly = vk_dy()
vk_ancho = window_get_width()
vk_lados = vk_dx() * 1000 + vk_dy()
if (global.sm4j_style == 1)
{
    mobile_keys[0] = virtual_key_add(((32 + _lx) * s), ((80 + _ly) * _sy), (32 * s), (64 * _sy), global.arriba)
    mobile_keys[1] = virtual_key_add(((32 + _lx) * s), ((178 + _ly) * _sy), (32 * s), (64 * _sy), global.abajo)
    mobile_keys[2] = virtual_key_add(((-34 + _lx) * s), ((144 + _ly) * _sy), (64 * s), (32 * _sy), global.izquierda)
    mobile_keys[3] = virtual_key_add(((66 + _lx) * s), ((144 + _ly) * _sy), (64 * s), (32 * _sy), global.derecha)
}
else if (global.sm4j_style != 1)
{
    mobile_keys[0] = virtual_key_add(((34 + _lx) * s), ((102 + _ly) * _sy), (32 * s), (48 * _sy), global.arriba)
    mobile_keys[1] = virtual_key_add(((34 + _lx) * s), ((158 + _ly) * _sy), (32 * s), (48 * _sy), global.abajo)
    mobile_keys[2] = virtual_key_add(((-6 + _lx) * s), ((138 + _ly) * _sy), (48 * s), (32 * _sy), global.izquierda)
    mobile_keys[3] = virtual_key_add(((59 + _lx) * s), ((138 + _ly) * _sy), (48 * s), (32 * _sy), global.derecha)
}
vk_movimientos = 1

