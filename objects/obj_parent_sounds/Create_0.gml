event_inherited()
unlocked = 1
// Delante del velo oscuro del modo Sonidos (los nuevos no están en la tabla de profundidades y salían a 0)
depth = -7
laller = -7
// Pegado a un objeto, enemigo o al jugador (scr_pegados)
pega = noone
pega_j = false
pega_dx = 0
pega_dy = 0
pega_falta = 0
pega_mask = false
// El que cambia de tipo desde su ventana hereda el dueño del anterior
var _yo = id, _antes = noone
with (obj_parent_sounds) if (id != _yo && x == _yo.x && y == _yo.y && elem == 1) _antes = id
if (_antes != noone && _antes.pega != noone)
{
    pega = _antes.pega
    pega_j = _antes.pega_j
    pega_dx = _antes.pega_dx
    pega_dy = _antes.pega_dy
    elem = 1
    depth = -9
    laller = -9
}
