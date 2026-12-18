// Si ya estaban puestos se quitan antes, para no dejar botones invisibles repetidos
if (vk_saltos == 1)
    event_user(5)
vk_pausa = 0
s = (filter + 1)
// Los toques de los botones virtuales se miden en coordenadas de la interfaz (GUI), no en
// píxeles de la página: en la web la ventana cambia de tamaño pero la GUI no
if IS_WEB
{
    s = display_get_gui_width() / global.gw
    vk_ancho = window_get_width()
}
if (global.sm4j_style == 1)
{
	/*
	instance_create_depth(camera_get_view_x(view_get_camera(0))+320,camera_get_view_y(view_get_camera(0))+158,0,obj_sm4j_jump)
	/**/
    mobile_keys[4] = virtual_key_add((320 * s), (158 * s), (64 * s), (64 * s), global.saltar)
    mobile_keys[5] = virtual_key_add((320 * s), (30 * s), (64 * s), (64 * s), global.saltar_spin)
    mobile_keys[6] = virtual_key_add((256 * s), (158 * s), (64 * s), (64 * s), global.lanzar_agarrar)
    // La pausa no funciona ni en el editor ni en la pantalla de inicio
    if (room != rm_editor && room != rm_title)
    {
        // Abajo en el centro: arriba a la derecha lo tapaba el tiempo del marcador
        mobile_keys[7] = virtual_key_add((176 * s), (184 * s), (32 * s), (32 * s), 13)
        vk_pausa = 1
    }
    mobile_keys[8] = virtual_key_add((320 * s), (94 * s), (64 * s), (64 * s), 17)
}
else
{
    mobile_keys[4] = virtual_key_add((300 * s), (158 * s), (32 * s), (32 * s), global.saltar)
    mobile_keys[5] = virtual_key_add((340 * s), (176 * s), (32 * s), (32 * s), global.saltar_spin)
    mobile_keys[6] = virtual_key_add((337 * s), (35 * s), (36 * s), (51 * s), global.lanzar_agarrar)
    // La pausa no funciona ni en el editor ni en la pantalla de inicio
    if (room != rm_editor && room != rm_title)
    {
        mobile_keys[7] = virtual_key_add((184 * s), (193 * s), (16 * s), (16 * s), 13)
        vk_pausa = 1
    }
    mobile_keys[8] = virtual_key_add((318 * s), (118 * s), (32 * s), (32 * s), global.lanzar_agarrar)
}
vk_saltos = 1

