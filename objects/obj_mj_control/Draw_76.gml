// Antes de dibujar (en red): la cámara se pone como si jugaras solo (centrada en tu personaje, dentro
// del nivel) solo para dibujar. La lógica del nivel usa la misma cámara en todos los navegadores (si
// no, cada uno simularía cosas distintas); en Post-Draw vuelve a su sitio
var _c = view_get_camera(0)
vista_dib_x = camera_get_view_x(_c)
vista_dib_y = camera_get_view_y(_c)
if (!global.mp_red || split || instance_exists(obj_autoscroll) || !instance_exists(obj_fallow_view)) { vista_off_x = -1; exit }
// Con Ajustes abiertos se dibuja con la cámara de la partida: sus botones y el ratón van con ella (si no, los botones
// se quedaban en un sitio y los textos en otro)
if (instance_exists(obj_settings_panel))
{
	vista_x = vista_dib_x
	vista_y = vista_dib_y
	var _ta = camera_get_view_target(_c)
	if (real(_ta) >= 0) vista_obj = _ta
	camera_set_view_target(_c, noone)
	vista_cambiada = true
	exit
}
var _yo = mp_mi_mario()
// Muerto (esperando a reaparecer): la cámara se queda donde estaba, no se va con los demás
// (en la burbuja, con el jugador al que se acerca: así se la ve entrar por un lado)
var _bur = undefined
if (_yo == noone) for (var j = 0; j < array_length(global.mj_jug); j++) if (global.mj_jug[j].pad == MJ_RED_LOCAL) _bur = burb[j]
var _muerto = (_yo == noone && !is_struct(_bur))
if (_muerto && vista_off_x < 0) exit
var _px = 0, _py = 0
if (is_struct(_bur)) { _px = _bur.mx; _py = _bur.my }
else if (!_muerto) { _px = _yo.x; _py = _yo.y }
var _w = camera_get_view_width(_c), _h = camera_get_view_height(_c)
// Horizontal: centrada en ti; vertical: la regla del nivel desplazada hasta tu altura
var _tx = _muerto ? vista_off_x : clamp(_px - _w / 2, 0, max(0, room_width - _w))
var _ty = _muerto ? vista_off_y : clamp(vista_dib_y + (_py - obj_fallow_view.y), 0, max(0, room_height - _h))
if (vista_off_x < 0) { vista_off_x = _tx; vista_off_y = _ty }   // vista_off_* = dónde se dibuja
else
{
	vista_off_x += (_tx - vista_off_x) * 0.25
	vista_off_y += (_ty - vista_off_y) * 0.25
}
vista_x = vista_dib_x
vista_y = vista_dib_y
var _tg = camera_get_view_target(_c)
if (real(_tg) >= 0) vista_obj = _tg   // (si se quedó en noone, la cámara no volvería a moverse)
vista_dib_x = round(vista_off_x)
vista_dib_y = round(vista_off_y)
camera_set_view_target(_c, noone)
camera_set_view_pos(_c, vista_dib_x, vista_dib_y)
vista_cambiada = true
