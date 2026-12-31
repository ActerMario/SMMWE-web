vdy_menu = floor(global.vdy)   // la X, arriba del todo; el perfil y los ajustes, abajo del todo
vdx_menu = global.vdx   // pegado al borde derecho de lo que se ve
if instance_exists(obj_creator_jugar_editar)
    snd3dw_pause(obj_creator_jugar_editar.music_editor)
image_speed = 0
image_index = global.idioma
instance_create((camera_get_view_x(view_get_camera(0)) + 360 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 11 - vdy_menu), obj_button_close_menu)
// Como en SMM:WE 3.5.1: Crear un nivel, Desafío Super Mario, Niveles Mundiales y Guardabot
if (!instance_exists(obj_button_home))
{
    // (como en SMM2: a la derecha de Crear un nivel, el Guardabot; debajo, Crear un mundo y el Mundobot)
    var _ys = [34, 104, 139, 34, 69, 69], _xs = [212, 212, 212, 344, 212, 344]
    var _sm = instance_exists(obj_supermundo) ? obj_supermundo.modo : (instance_exists(obj_nj_menu) ? "ninji" : "")
    for (var _i = 0; _i < 6; _i++)
    {
        with (instance_create((camera_get_view_x(view_get_camera(0)) + _xs[_i] + global.vdx), (camera_get_view_y(view_get_camera(0)) + _ys[_i]), obj_button_home))
        {
            cual = _i
            image_index = _i
            if (_i == 0 || _i == 4) { sprite_index = spr_bh_ancho; image_index = (_i == 4) ? 1 : 0 }
            if (_i == 3 || _i == 5) { sprite_index = spr_bh_robot; image_index = (_i == 5) ? 1 : 0 }
            // Desde Mario Sin Fin y el Modo Historia (los dos dentro de Niveles Mundiales) se puede ir a Niveles Mundiales
            var _his = instance_exists(obj_historia), _dsm = (_his || instance_exists(obj_sinfin))
            if ((_i == 0 && room == rm_editor) || (_i == 3 && room == rm_guardabot) || (_i == 2 && room == rm_course_world && !_dsm && _sm == "" && !global.apk_red) || (_i == 1 && _his) || (_i == 4 && _sm == "editor") || (_i == 5 && _sm == "robot"))
            {
                bh_pulsa()
                disabled = 1
            }
        }
    }
}
instance_create((camera_get_view_x(view_get_camera(0)) + 212 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 176 + vdy_menu), obj_profile)
with (instance_create((camera_get_view_x(view_get_camera(0)) + 307 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 187 + vdy_menu), obj_settings_button))
    image_index = 2
with (instance_create((camera_get_view_x(view_get_camera(0)) + 331 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 187 + vdy_menu), obj_settings_button))
    image_index = 1
with (instance_create((camera_get_view_x(view_get_camera(0)) + 355 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 187 + vdy_menu), obj_settings_button))
    image_index = 3
// Sale de la derecha empujando toda la pantalla, como en la 5.0.0 (scr_menu en scr_ajustes2)
men_des = 183     // lo que le falta por salir (el menú mide 183)
men_px = 0
cerrando = 0
menu_mover(183)
