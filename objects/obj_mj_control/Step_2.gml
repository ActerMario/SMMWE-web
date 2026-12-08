// Pantalla dividida (después de que todos se muevan)
if (!global.mj_activo) exit
if (instance_exists(obj_menu_pausa) || instance_exists(obj_mariostart)) exit
if (instance_exists(obj_player_goal_parent) || instance_number(obj_mario) < 2)
{
	if (split) mj_split_quitar()
	if (!split) exit
}
var _x1 = 1000000, _x2 = -1000000, _y1 = 1000000, _y2 = -1000000
with (obj_mario) { _x1 = min(_x1, x); _x2 = max(_x2, x); _y1 = min(_y1, y); _y2 = max(_y2, y) }
var _w = _x2 - _x1, _h = _y2 - _y1
// Se divide cuando ya no caben bien en una pantalla y se junta cuando vuelven a estar cerca
if (!split && (_w > 300 || _h > 170)) mj_split_poner()
else if (split && _w < 200 && _h < 110) mj_split_quitar()
if (split) mj_split_mover(false)
