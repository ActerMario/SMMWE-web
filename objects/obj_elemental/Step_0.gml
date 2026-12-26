// Mueve y hace disparar a los enemigos con elementales (scr_elementales). Va con la cámara para que no se
// desactive como lo que queda lejos
var _cam = view_get_camera(0)
x = camera_get_view_x(_cam) + camera_get_view_width(_cam) / 2
y = camera_get_view_y(_cam) + camera_get_view_height(_cam) / 2
if (!instance_exists(obj_mario) || instance_exists(obj_deadmario) || instance_exists(obj_mario_transform2)) exit
with (obj_enemyparent)
{
    if (elem_tiene())
        elem_paso()
}
