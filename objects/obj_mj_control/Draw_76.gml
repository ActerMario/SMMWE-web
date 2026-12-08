// Antes de dibujar (en red): la cámara se mueve hasta tu personaje solo para dibujar. La lógica del
// nivel usa la misma cámara en todos los navegadores (si no, cada uno simularía cosas distintas)
var _c = view_get_camera(0)
vista_dib_x = camera_get_view_x(_c)
vista_dib_y = camera_get_view_y(_c)
if (!global.mp_red || split || instance_exists(obj_autoscroll) || !instance_exists(obj_fallow_view)) { vista_off_x = 0; vista_off_y = 0; exit }
var _yo = mp_mi_mario()
var _tx = 0, _ty = 0
if (_yo != noone) { _tx = _yo.x - obj_fallow_view.x; _ty = _yo.y - obj_fallow_view.y }
vista_off_x += (_tx - vista_off_x) * 0.25
vista_off_y += (_ty - vista_off_y) * 0.25
if (abs(vista_off_x) < 0.5 && abs(vista_off_y) < 0.5 && _tx == 0 && _ty == 0) exit
var _w = camera_get_view_width(_c), _h = camera_get_view_height(_c)
vista_x = vista_dib_x
vista_y = vista_dib_y
vista_obj = camera_get_view_target(_c)
vista_dib_x = round(clamp(vista_x + vista_off_x, 0, max(0, room_width - _w)))
vista_dib_y = round(clamp(vista_y + vista_off_y, 0, max(0, room_height - _h)))
camera_set_view_target(_c, noone)
camera_set_view_pos(_c, vista_dib_x, vista_dib_y)
vista_cambiada = true
