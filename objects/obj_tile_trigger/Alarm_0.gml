// Las esquinas de rampa dependen del suelo dos casillas más arriba o más abajo: el autoajuste de
// alrededor (3x3) no llega, así que se reajustan aquí las de dos filas más abajo y más arriba
var _tx = x, _ty = y
with (obj_ground) if ((y == _ty + 32 || y == _ty - 32) && x >= _tx - 16 && x <= _tx + 16) event_user(5)
instance_destroy()
