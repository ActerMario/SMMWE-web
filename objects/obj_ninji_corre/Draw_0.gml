if (room != rm_guardabot_play) exit
var _t = (global.ms + global.ms_check) / NJ_MS, _i = floor(_t), _f = _t - _i, _zo = variable_global_exists("zona") ? global.zona : 0
var _vx = vista_x() - 24, _vy = vista_y() - 32, _vw = vista_w() + 48, _vh = vista_h() + 64
for (var _k = array_length(global.nj_fantasmas) - 1; _k >= 0; _k--)
{
    var _g = global.nj_fantasmas[_k], _r = _g.r, _n = array_length(_r)
    if (_n < 2) continue
    var _a = _r[min(_i, _n - 1)], _b = _r[min(_i + 1, _n - 1)]
    if (_a[2] != _zo) continue
    var _lejos = (_b[2] != _a[2] || abs(_b[0] - _a[0]) > 64 || abs(_b[1] - _a[1]) > 64)
    var _x = _lejos ? _a[0] : lerp(_a[0], _b[0], _f), _y = _lejos ? _a[1] : lerp(_a[1], _b[1], _f)
    if (_x < _vx || _y < _vy || _x > _vx + _vw || _y > _vy + _vh) continue
    if (_b[0] != _a[0]) _g.lado = (_b[0] > _a[0]) ? 1 : -1
    var _fr = (_b[0] != _a[0] || _b[1] != _a[1]) ? 3 + (floor(anim * 2 + _k) mod 2) : floor(anim + _k) mod 3
    // El tuyo, azulado; el mejor, dorado
    var _c = _g.yo ? make_colour_rgb(120, 190, 255) : ((_k == 0) ? make_colour_rgb(255, 220, 90) : c_white)
    draw_sprite_ext(spr_mw_ninji, _fr, _x, _y, _g.lado, 1, 0, _c, 0.75)
}
