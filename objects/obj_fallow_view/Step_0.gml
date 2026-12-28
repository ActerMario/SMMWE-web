// Multijugador: punto medio entre los jugadores (lo sigue la cámara)
if (global.mj_activo && instance_exists(global.mj_lider))
{
    var _x1 = 1000000, _x2 = -1000000, _y1 = 1000000, _y2 = -1000000
    with (obj_mario) if (visible) { _x1 = min(_x1, x); _x2 = max(_x2, x); _y1 = min(_y1, y); _y2 = max(_y2, y) }
    if (_x2 < _x1) { x = global.mj_lider.x; y = global.mj_lider.y }
    else { x = (_x1 + _x2) / 2; y = (_y1 + _y2) / 2 }
    state = variable_instance_exists(global.mj_lider, "state") ? global.mj_lider.state : 0
    if (state < 2 || !variable_instance_exists(id, "yview")) yview = y + 32   // en el suelo: a esa altura se queda la cámara
    exit
}
if instance_exists(obj_mario)
{
    x = obj_mario.x
    y = obj_mario.y
}

