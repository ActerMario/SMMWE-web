// Después de dibujar: la cámara vuelve a donde estaba para la lógica
if (!vista_cambiada) exit
vista_cambiada = false
var _c = view_get_camera(0)
camera_set_view_pos(_c, vista_x, vista_y)
camera_set_view_target(_c, vista_obj)
