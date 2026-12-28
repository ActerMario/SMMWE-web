// Al empezar a dibujar (ya con la cámara de dibujo puesta): cuánto relieve hay y dónde está el
// punto de fuga, para que el suelo (que se dibuja antes y después que este objeto) lo use igual
global.rel_a = 0
global.rel_juego = false
if (!variable_global_exists("e3dw_activo") || !global.e3dw_activo) exit
if (global.ligero > 0) exit   // móvil que no puede con él (ver obj_persistent)
var _editando = instance_exists(obj_levelmanager) && obj_levelmanager.editor == 1
// Al pasar a jugar o a editar, el relieve sale o se va (en algo menos de un segundo) cuando ya ha
// acabado el cambio de pantalla; si no, pasaba mientras tanto y no se veía
var _cambiando = false
with (obj_creator_jugar_editar) for (var i = 0; i < 12; i++) if (alarm[i] > 0) _cambiando = true
if (instance_exists(obj_mario_transform2)) _cambiando = true
var _rel0 = rel
if (room != rm_editor) rel = 1
else if (!_cambiando) rel = clamp(rel + (_editando ? -1 : 1) / 50, 0, 1)
if (rel != _rel0 && (_rel0 == 0 || _rel0 == 1)) global.rel_vez++   // empieza a salir o a irse: se miran los bordes una vez
var _c = view_get_camera(0)
global.rel_vx = camera_get_view_x(_c) + camera_get_view_width(_c) / 2
global.rel_vy = camera_get_view_y(_c) + RELIEVE_HORIZONTE
global.rel_a = rel * rel * (3 - 2 * rel)   // suavizado
global.rel_juego = !_editando
// En el editor, justo detrás del suelo (a 1, el de la salida a 10); jugando, detrás de todos los objetos del nivel (así
// los bloques, objetos y enemigos quedan delante) y delante de lo del fondo (260 en adelante)
depth = _editando ? 11 : 250
