// Niebla de las montañas (de día): tiras que pasan flotando por delante del nivel. Va con la cámara
var _cam = view_get_camera(0)
x = camera_get_view_x(_cam) + camera_get_view_width(_cam) / 2
y = camera_get_view_y(_cam) + camera_get_view_height(_cam) / 2
if (!instance_exists(obj_deadmario))
    pasa += 0.25
