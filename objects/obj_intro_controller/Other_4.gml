// Intro según el día: domingo, lunes y martes el caparazón; miércoles y jueves los Goombas;
// viernes la de la llave y la puerta (obj_intro_viernes); sábado el Thwomp
switch current_weekday
{
    case 0:
        instance_create((camera_get_view_x(view_get_camera(0)) -32 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 128), obj_shell_intro)
        break
    case 1:
        instance_create((camera_get_view_x(view_get_camera(0)) -32 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 128), obj_shell_intro)
        break
    case 2:
        instance_create((camera_get_view_x(view_get_camera(0)) -32 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 128), obj_shell_intro)
        break
    case 3:
        with instance_create((camera_get_view_x(view_get_camera(0)) + 400 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 144), obj_goomba_intro)
            goomba = 1
        instance_create((camera_get_view_x(view_get_camera(0)) + 434 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 144), obj_goomba_intro)
        instance_create((camera_get_view_x(view_get_camera(0)) + 468 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 144), obj_goomba_intro)
        break
    case 4:
        with instance_create((camera_get_view_x(view_get_camera(0)) + 400 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 144), obj_goomba_intro)
            goomba = 1
        instance_create((camera_get_view_x(view_get_camera(0)) + 434 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 144), obj_goomba_intro)
        instance_create((camera_get_view_x(view_get_camera(0)) + 468 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 144), obj_goomba_intro)
        break
    case 5:
        with (obj_mario_intro)
            instance_destroy()
        instance_create_depth(0, 0, depth - 1, obj_intro_viernes)
        break
    case 6:
        instance_create((camera_get_view_x(view_get_camera(0)) + 194.5), (camera_get_view_y(view_get_camera(0)) - 20 - global.vdy), obj_thwomp_intro)
        break
}
