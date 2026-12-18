// Editor -> juego: el bloque de verdad (tipo 0 Coinbase, 1 Keybase, -1 base vacía)
var _tipo = -1
var _spr = spr_base_vacia
if (object_index == obj_coinbase_res)
{
    _tipo = 0
    _spr = spr_coinbase
    global.base_hud = 1
}
else if (object_index == obj_keybase_res)
{
    _tipo = 1
    _spr = spr_keybase
}
with (instance_create(x, y, obj_base))
{
    tipo = _tipo
    cantidad = max(0, other.progresivo)
    sprite_index = _spr
}
