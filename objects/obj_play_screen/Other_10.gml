// Como en SMM:WE 3.5.1: Desafío Super Mario, Niveles Mundiales y Guardabot
if (!instance_exists(obj_button_home))
{
    var _ys = [108, 141, 174]
    for (var _i = 0; _i < 3; _i++)
    {
        with (instance_create((camera_get_view_x(view_get_camera(0)) + 112), (camera_get_view_y(view_get_camera(0)) + _ys[_i]), obj_button_home))
        {
            image_index = _i + 1
            depth = -25
        }
    }
}
