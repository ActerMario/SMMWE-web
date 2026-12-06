if instance_exists(obj_creator_jugar_editar)
    audio_pause_sound(obj_creator_jugar_editar.music_editor)
image_speed = 0
image_index = global.idioma
instance_create((camera_get_view_x(view_get_camera(0)) + 360), (camera_get_view_y(view_get_camera(0)) + 11), obj_button_close_menu)
// Como en SMM:WE 3.5.1: Crear un nivel, Desafío Super Mario, Niveles Mundiales y Guardabot
if (!instance_exists(obj_button_home))
{
    var _ys = [34, 69, 104, 139]
    for (var _i = 0; _i < 4; _i++)
    {
        with (instance_create((camera_get_view_x(view_get_camera(0)) + 212), (camera_get_view_y(view_get_camera(0)) + _ys[_i]), obj_button_home))
        {
            image_index = _i
            // En el Desafío Super Mario (dentro de Niveles Mundiales) se puede ir a Niveles Mundiales, pero no al Desafío
            var _dsm = instance_exists(obj_sinfin)
            if ((_i == 0 && room == rm_editor) || (_i == 3 && room == rm_guardabot) || (_i == 2 && room == rm_course_world && !_dsm) || (_i == 1 && _dsm))
            {
                sprite_index = spr_buttons_plays_press
                disabled = 1
            }
        }
    }
}
instance_create((camera_get_view_x(view_get_camera(0)) + 212), (camera_get_view_y(view_get_camera(0)) + 176), obj_profile)
with (instance_create((camera_get_view_x(view_get_camera(0)) + 307), (camera_get_view_y(view_get_camera(0)) + 187), obj_settings_button))
    image_index = 2
with (instance_create((camera_get_view_x(view_get_camera(0)) + 331), (camera_get_view_y(view_get_camera(0)) + 187), obj_settings_button))
    image_index = 1
with (instance_create((camera_get_view_x(view_get_camera(0)) + 355), (camera_get_view_y(view_get_camera(0)) + 187), obj_settings_button))
    image_index = 3

