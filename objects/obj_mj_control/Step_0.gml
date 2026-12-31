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
	inicio_x = _p1.x
	inicio_y = _p1.y
	for (var j = 1; j < _n; j++)
	{
		if (mj_fuera(j)) continue
		var _m = mj_crear_jugador(j, _p1.x - 12 * j, _p1.y)
		_m.image_xscale = _p1.image_xscale
	}
	with (_p1) mj_cargar()
	// En red, si el jugador 1 ya se fue de la partida su Mario no sale
	if (mj_fuera(0) && instance_number(obj_mario) > 1) with (_p1) instance_destroy()
	mj_reponer_iniciar()
}
if (!instance_exists(obj_player_goal_parent)) mj_reponer_paso()

// Líder: el que va más a la derecha (lo sigue la cámara)
var _lider = noone, _mx = -100000
with (obj_mario) if (x > _mx) { _mx = x; _lider = id }
global.mj_lider = _lider
if (_lider == noone)
{
	// Nadie vivo y nada que vaya a reiniciar el nivel (p. ej. se murieron todos a la vez): se reinicia
	// como al morir jugando solo; si no, la partida se quedaba colgada sin nadie
	if (!instance_exists(obj_deadmario) && !instance_exists(obj_mario_transform2) && !instance_exists(obj_player_goal_parent) && !instance_exists(obj_player_warp))
	{
		sin_nadie++
		if (sin_nadie > 30) { sin_nadie = 0; instance_create(inicio_x, inicio_y, obj_deadmario) }
	}
	exit
}
sin_nadie = 0
if (!instance_exists(obj_fallow_view)) with (instance_create_depth(_lider.x, _lider.y, 0, obj_fallow_view)) { state = 0; yview = y + 32 }

// En la meta se quedan solo los que ya están (los demás no reaparecen)
if (instance_exists(obj_player_goal_parent)) exit

for (var j = 0; j < _n; j++)
{
	var _yo = noone
	with (obj_mario) if (variable_instance_exists(id, "mj_j") && mj_j == j) _yo = id
	// dentro de una tubería no está muerto
	with (obj_player_warp) if (variable_instance_exists(id, "mj_j") && mj_j == j) _yo = id
	if (mj_fuera(j) || _yo != noone) burb[j] = undefined
	if (is_struct(burb[j])) mj_burbuja_paso(j)
	else if (_yo == noone && !mj_fuera(j))
	{
		// Muerto (o sin crear): reaparece encima del líder al cabo de un rato
		if (resp_t[j] == 0) resp_t[j] = current_time + 3000
		if (current_time >= resp_t[j] && !instance_exists(obj_deadmario) && !instance_exists(obj_mario_transform2))
		{
			resp_t[j] = 0
			if (mj_burbuja_usa())
			{
				mj_burbuja_nueva(j, _lider)
				continue
			}
			muerto_en[j] = undefined
			// Competitivo: se vuelve al inicio del nivel, como jugando solo
			var _m = mj_crear_jugador(j, inicio_x - 12 * j, inicio_y)
			_m.vspeed = 0
			instance_create(_m.x, _m.y, obj_smoke)
			with (_lider) mj_cargar()
		}
	}
}
