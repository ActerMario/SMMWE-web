// Estilo 3D World: el suelo tiene relieve (ver relieve_3dw_pieza). Detrás de cada pieza se dibuja
// varias veces, más oscura, hacia el punto de fuga: así se ve el grosor del bloque.
// Solo jugando: en el editor, al darle a jugar el relieve sale poco a poco, y al darle a editar
// se va igual (con las piezas del editor, que es lo que queda)
if (!variable_global_exists("e3dw_activo") || !global.e3dw_activo) exit
var _editando = instance_exists(obj_levelmanager) && obj_levelmanager.editor == 1
if (room == rm_editor) rel = clamp(rel + (_editando ? -1 : 1) / 20, 0, 1)
else rel = 1
if (rel <= 0) exit
depth = _editando ? 2 : 6   // justo detrás del suelo (el del editor está a 1, el del juego a 5)
var _c = view_get_camera(0)
var _cw = camera_get_view_width(_c), _ch = camera_get_view_height(_c)
var _x1 = camera_get_view_x(_c) - 32, _y1 = camera_get_view_y(_c) - 32
var _x2 = _x1 + _cw + 64, _y2 = _y1 + _ch + 64
var _vx = camera_get_view_x(_c) + _cw / 2, _vy = camera_get_view_y(_c) + RELIEVE_HORIZONTE
var _a = rel * rel * (3 - 2 * rel)   // suavizado
if (_editando)
	with (obj_ground) relieve_3dw_pieza(_x1, _y1, _x2, _y2, _vx, _vy, _a)
else
{
	with (obj_modelsolid) relieve_3dw_pieza(_x1, _y1, _x2, _y2, _vx, _vy, _a)
	with (obj_modelbgo) relieve_3dw_pieza(_x1, _y1, _x2, _y2, _vx, _vy, _a)
}
