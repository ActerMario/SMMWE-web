if (!global.mj_activo) exit
if (instance_exists(obj_mariostart) || instance_exists(obj_menu_pausa)) exit
var _n = array_length(global.mj_jug)

// Al empezar: el Mario que crea el nivel es el jugador 1 y los demás salen a su lado
if (pend_inicio)
{
	if (instance_number(obj_mario) < 1) exit
	pend_inicio = false
	var _p1 = instance_find(obj_mario, 0)
	_p1.mj_j = 0
	mj_guardar_en(_p1)
	_p1.mj_jugador = global.mj_jug[0].pj
	global.mj_dueno = _p1
	for (var j = 1; j < _n; j++)
	{
		var _m = mj_crear_jugador(j, _p1.x - 12 * j, _p1.y)
		_m.image_xscale = _p1.image_xscale
	}
	with (_p1) mj_cargar()
}

// Líder: el que va más a la derecha (lo sigue la cámara)
var _lider = noone, _mx = -100000
with (obj_mario) if (x > _mx) { _mx = x; _lider = id }
global.mj_lider = _lider
if (_lider == noone) exit

// En la meta se quedan solo los que ya están (los demás no reaparecen)
if (instance_exists(obj_player_goal_parent)) exit

var _cx = camera_get_view_x(view_get_camera(0)), _cy = camera_get_view_y(view_get_camera(0))
var _cw = camera_get_view_width(view_get_camera(0)), _ch = camera_get_view_height(view_get_camera(0))
for (var j = 0; j < _n; j++)
{
	var _yo = noone
	with (obj_mario) if (variable_instance_exists(id, "mj_j") && mj_j == j) _yo = id
	if (_yo == noone)
	{
		// Muerto (o sin crear): reaparece encima del líder al cabo de un rato
		if (resp_t[j] == 0) resp_t[j] = current_time + 3000
		if (current_time >= resp_t[j] && !instance_exists(obj_deadmario) && !instance_exists(obj_mario_transform2))
		{
			resp_t[j] = 0
			var _m = mj_crear_jugador(j, _lider.x, _lider.y - 24)
			_m.vspeed = 0
			instance_create(_m.x, _m.y, obj_smoke)
			with (_lider) mj_cargar()
		}
	}
	else if (!split && _yo != _lider && _yo.visible)
	{
		// Si se queda muy atrás (fuera de la pantalla), va con el líder
		if (_yo.x < _cx - 32 || _yo.x > _cx + _cw + 32 || _yo.y < _cy - 96)
		{
			_yo.x = _lider.x
			_yo.y = _lider.y
			_yo.hspeed = 0
			_yo.vspeed = 0
		}
	}
}
