// Si ya estaban puestos se quitan antes, para no dejar botones invisibles repetidos
if (vk_movimientos == 1)
    event_user(4)
s = (filter + 1)
// En la web el juego se ajusta al navegador: los botones van a la escala real de la página
if IS_WEB
{
    s = window_get_width() / global.gw
    vk_ancho = window_get_width()
}
if (global.sm4j_style == 1)
{
    mobile_keys[0] = virtual_key_add((32 * s), (80 * s), (32 * s), (64 * s), global.arriba)
    mobile_keys[1] = virtual_key_add((32 * s), (178 * s), (32 * s), (64 * s), global.abajo)
    mobile_keys[2] = virtual_key_add((-34 * s), (144 * s), (64 * s), (32 * s), global.izquierda)
    mobile_keys[3] = virtual_key_add((66 * s), (144 * s), (64 * s), (32 * s), global.derecha)
}
else if (global.sm4j_style != 1)
{
    mobile_keys[0] = virtual_key_add((34 * s), (102 * s), (32 * s), (48 * s), global.arriba)
    mobile_keys[1] = virtual_key_add((34 * s), (158 * s), (32 * s), (48 * s), global.abajo)
    mobile_keys[2] = virtual_key_add((-6 * s), (138 * s), (48 * s), (32 * s), global.izquierda)
    mobile_keys[3] = virtual_key_add((59 * s), (138 * s), (48 * s), (32 * s), global.derecha)
}
vk_movimientos = 1

