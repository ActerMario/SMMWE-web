if (ready == 1)
{
    gravity = 0.3
    if (vspeed > 6)
        vspeed = 6
    image_angle -= 10
    if ((bbox_top - 16) > room_height + global.vdy)
    {
        with (obj_intro_controller)
            ready = 1
        instance_destroy()
    }
}
// Intro de los Goombas: cuando se llevan a Mario fuera de la pantalla por la izquierda, cae el logo
if (ready == 0 && hspeed < 0 && bbox_right < camera_get_view_x(view_get_camera(0)) - global.vdx)
{
    with (obj_intro_controller)
        ready = 1
    instance_destroy()
}
// Intro de los Goombas: Mario va subido encima de ellos. Mientras pasan por debajo, sube hasta quedar sobre sus cabezas
if (ready == 0 && y > ystart - 22 && instance_exists(obj_goomba_intro))
{
    var _g = instance_nearest(x, y, obj_goomba_intro)
    if (abs(_g.x - x) < 24)
        y -= 1
}
