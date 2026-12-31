// Pantalla dividida (después de que todos se muevan)
if (!global.mj_activo) exit
// Animación de muerte de los que reaparecen (se dibuja en Draw)
if (!instance_exists(obj_menu_pausa))
for (var i = array_length(burb_pop) - 1; i >= 0; i--)
{
	burb_pop[i].t++
	if (burb_pop[i].t > 14) array_delete(burb_pop, i, 1)
}
if (!instance_exists(obj_menu_pausa))
for (var i = array_length(muertes) - 1; i >= 0; i--)
{
	var _d = muertes[i]
	_d.t++
	if (_d.t == _d.espera) { _d.vy = _d.nsmbu ? -3.225 : -3.5; _d.vel = _d.nsmbu ? 0.5 : 0.15 }
	if (_d.t > _d.espera) { _d.vy = min(_d.vy + (_d.nsmbu ? 0.15 : 0.2), 4); _d.y += _d.vy }
	_d.img += _d.vel
	if (_d.nsmbu && _d.img >= sprite_get_number(_d.s)) _d.img = sprite_get_number(_d.s) - 1
	if (_d.y > room_height + 48 || _d.t > 240) array_delete(muertes, i, 1)
}
if (instance_exists(obj_menu_pausa) || instance_exists(obj_mariostart)) exit
mj_contactos()   // choques y rebotes entre jugadores
if (instance_exists(obj_player_goal_parent) && global.mp_red) { est_suma("co_clears"); mp_fin_nivel() }
// En red, durante la cuenta atrás nadie pasa de la barrera de salida
if (global.mp_red && global.mp_cuenta >= 0 && web_mp_frame() < global.mp_cuenta + MP_CUENTA)
	with (obj_mario)
	{
		// Borde derecho de lo que se ve (el sprite de salto es más ancho que la máscara)
		var _xo = sprite_get_xoffset(sprite_index)
		var _e1 = x + (sprite_get_bbox_left(sprite_index) - _xo) * image_xscale
		var _e2 = x + (sprite_get_bbox_right(sprite_index) + 1 - _xo) * image_xscale
		// Techo de la barrera: no se puede saltar por encima
		var _arr = y + (sprite_get_bbox_top(sprite_index) - sprite_get_yoffset(sprite_index)) * abs(image_yscale)
		var _top = min(bbox_top, _arr)
		if (_top < global.mp_techo + 2) { y += global.mp_techo + 2 - _top; if (vspeed < 0) vspeed = 0 }
		var _der = max(bbox_right, _e1, _e2)
		if (_der > global.mp_barrera)
		{
			x -= _der - global.mp_barrera
			if (hspeed > 0) hspeed = 0
		}
	}
// En red no se divide: cada uno ve a su personaje y a los demás con un indicador en el borde
if (global.mp_red)
{
	if (split) mj_split_quitar()
	exit
}
if (instance_exists(obj_player_goal_parent) || instance_number(obj_mario) < 2)
{
	if (split) mj_split_quitar()
	if (!split) exit
}
var _x1 = 1000000, _x2 = -1000000, _y1 = 1000000, _y2 = -1000000
with (obj_mario) { _x1 = min(_x1, x); _x2 = max(_x2, x); _y1 = min(_y1, y); _y2 = max(_y2, y) }
var _w = _x2 - _x1, _h = _y2 - _y1
// Se divide en cuanto alguno se sale de la pantalla y se junta cuando vuelven a caber todos
if (!split)
{
	var _cam = view_get_camera(0)
	var _cx = camera_get_view_x(_cam), _cy = camera_get_view_y(_cam)
	var _cw = camera_get_view_width(_cam), _ch = camera_get_view_height(_cam)
	var _fuera = false
	with (obj_mario) if (visible && (x < _cx - 8 || x > _cx + _cw + 8 || y < _cy - 8 || y > _cy + _ch + 24)) _fuera = true
	if (_fuera) mj_split_poner()
}
else if (_w < 384 - 128 && _h < 216 - 96) mj_split_quitar()
if (split) mj_split_mover(false)
