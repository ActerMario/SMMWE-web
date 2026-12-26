/// @description Portada de Super Anniversary World 2026 (rm_anniversary_world de la 3.6.0)
global.aniv_activo = 0
global.dsm = 0
saludo = 0   // al pulsar, Mario saluda
t = 0
bichos = [[40, 136], [64, 104], [80, 144], [312, 144], [320, 96], [336, 120]]
instance_create(camera_get_view_x(view_get_camera(0)) + 360, camera_get_view_y(view_get_camera(0)) + 6, obj_menu_editor_ext)
instance_create(16, 176, obj_button_back)
with (instance_create(280, 179, obj_aniv_boton)) { posx = 280; tipo = 0; text = scr_language(159) }
if (aniv_empezado())
    with (instance_create(187, 179, obj_aniv_boton)) { posx = 187; tipo = 1; text = scr_language(152) }
snd3dw_play(snd_anniversary, 99, true)
