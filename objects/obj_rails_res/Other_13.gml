// Al jugar: la casilla de raíl de la partida, con su barrera y la dirección de arranque
with (instance_create(x, y, obj_rails))
{
    compuerta = other.direct_t
    arranque = other.rotacion
}
