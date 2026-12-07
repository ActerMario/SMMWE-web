// otros enemigos reinician estas variables al crearse
direct = tdir
hardness = 99
stomp = 1
if (global.bg_level == "underwater" || (global.modo_noche == 1 && global.bg_level == "sky") || (global.modo_noche == 1 && global.bg_level == "airship") || (instance_exists(obj_lava_water) && y > (obj_lava_water.y + 4) && ((global.bg_level == "forest" && global.modo_noche == 0) || global.bg_level == "beach")))
    swimming = 1
else
    swimming = 0
if (_canacc == 1)
{
    var _acc = (swimming == 1) ? 0.04 : 0.1
    var _max = (swimming == 1) ? (_maxspd / 1.2) : _maxspd
    _xspd = min((_xspd + _acc), _max)
    hspeed = (_xspd * direct)
}
