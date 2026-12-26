// Al llegar jugando desde la otra zona, tapa negra hasta que se abre la cortina
depth = (global.zona_carga > 0 || zona_t > 0) ? -5000 : -10
if (depth == -5000)
{
    var _c = view_get_camera(0)
    draw_rectangle_colour(vista_x() - 2, vista_y() - 2, vista_x() + vista_w() + 2, vista_y() + vista_h() + 2, c_black, c_black, c_black, c_black, false)
    exit
}
// Se coloca con la cámara con la que se dibuja: en el paso todavía no ha terminado de moverse y el botón temblaba
var _ax = x, _ay = y
carro_colocar()
carro_dibujar()
x = _ax
y = _ay
