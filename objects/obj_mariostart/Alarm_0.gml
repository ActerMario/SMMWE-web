visible = true
if (global.dsm == 0)
    var pos = 192
else
    pos = 176
var _e3dw = (global.apariencia == 3 && variable_global_exists("estilo_3dw") && global.estilo_3dw == 1)
if (global.apariencia == 3 && !_e3dw)
    var posyy = 124
else
    var posyy = 100
// En red solo sale tu personaje (se crea uno en todos los navegadores: así no cambia nada del nivel)
if (global.mj_activo && global.mp_red)
{
    for (var j = 0; j < array_length(global.mj_jug); j++) if (global.mj_jug[j].pad == MJ_RED_LOCAL) global.jugador = global.mj_jug[j].pj
    instance_create((camera_get_view_x(view_get_camera(0)) + pos), (camera_get_view_y(view_get_camera(0)) + posyy), obj_mariostart_m)
    global.jugador = global.mj_jug[0].pj
}
else
    instance_create((camera_get_view_x(view_get_camera(0)) + pos), (camera_get_view_y(view_get_camera(0)) + posyy), obj_mariostart_m)
// Multijugador local: en la presentación salen todos los jugadores, cada uno con su personaje
if (global.mj_activo && !global.mp_red && array_length(global.mj_jug) > 1)
{
    var _n = array_length(global.mj_jug), _sep = (global.apariencia == 3 && !_e3dw) ? 30 : 36
    var _x0 = camera_get_view_x(view_get_camera(0)) + pos - (_n - 1) * _sep / 2
    with (obj_mariostart_m) x = _x0
    for (var j = 1; j < _n; j++)
    {
        global.jugador = global.mj_jug[j].pj
        instance_create(_x0 + j * _sep, (camera_get_view_y(view_get_camera(0)) + posyy), obj_mariostart_m)
    }
    global.jugador = global.mj_jug[0].pj
}


