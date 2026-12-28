// Si ya estaban puestos se quitan antes, para no dejar botones invisibles repetidos
if (vk_saltos == 1)
    event_user(5)
vk_pausa = 0
s = (filter + 1)
// Los toques de los botones virtuales se miden en coordenadas de la interfaz (GUI), no en
// píxeles de la página: en la web la ventana cambia de tamaño pero la GUI no
// (384x216 ocupan siempre toda la GUI, también si se ve más: en la APK los toques llegan así, PickMe.java)
s = display_get_gui_width() / global.gw
var _sy = display_get_gui_height() / global.gh, _lx = vk_dx(), _ly = vk_dy()
vk_ancho = window_get_width()
vk_lados = vk_dx() * 1000 + vk_dy()
if (global.sm4j_style == 1)
{
	/*
	instance_create_depth(camera_get_view_x(view_get_camera(0))+320,camera_get_view_y(view_get_camera(0))+158,0,obj_sm4j_jump)
	/**/
    mobile_keys[4] = virtual_key_add(((320 + _lx) * s), ((158 + _ly) * _sy), (64 * s), (64 * _sy), global.saltar)
    mobile_keys[5] = virtual_key_add(((320 + _lx) * s), ((30 + _ly) * _sy), (64 * s), (64 * _sy), global.saltar_spin)
    mobile_keys[6] = virtual_key_add(((256 + _lx) * s), ((158 + _ly) * _sy), (64 * s), (64 * _sy), global.lanzar_agarrar)
    // La pausa no funciona ni en el editor ni en la pantalla de inicio
    if (room != rm_editor && room != rm_title)
    {
        // Abajo en el centro: arriba a la derecha lo tapaba el tiempo del marcador
        mobile_keys[7] = virtual_key_add(((176) * s), ((184 + _ly) * _sy), (32 * s), (32 * _sy), 13)
        vk_pausa = 1
    }
    mobile_keys[8] = virtual_key_add(((320 + _lx) * s), ((94 + _ly) * _sy), (64 * s), (64 * _sy), 17)
}
else
{
    mobile_keys[4] = virtual_key_add(((300 + _lx) * s), ((158 + _ly) * _sy), (32 * s), (32 * _sy), global.saltar)
    mobile_keys[5] = virtual_key_add(((340 + _lx) * s), ((176 + _ly) * _sy), (32 * s), (32 * _sy), global.saltar_spin)
    mobile_keys[6] = virtual_key_add(((337 + _lx) * s), ((35 + _ly) * _sy), (36 * s), (51 * _sy), global.lanzar_agarrar)
    // La pausa no funciona ni en el editor ni en la pantalla de inicio
    if (room != rm_editor && room != rm_title)
    {
        mobile_keys[7] = virtual_key_add(((184) * s), ((193 + _ly) * _sy), (16 * s), (16 * _sy), 13)
        vk_pausa = 1
    }
    mobile_keys[8] = virtual_key_add(((318 + _lx) * s), ((118 + _ly) * _sy), (32 * s), (32 * _sy), global.lanzar_agarrar)
}
vk_saltos = 1

