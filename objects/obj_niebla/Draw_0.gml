if (global.bg_level != "mountain" || global.modo_noche == 1 || global.apariencia >= 3) exit
var _cam = view_get_camera(0)
var _cx = camera_get_view_x(_cam) - 110, _cy = camera_get_view_y(_cam) - 110
var _an = sprite_get_width(spr_niebla_montana), _al = sprite_get_height(spr_niebla_montana)
var _a = (global.apariencia == 0) ? 0.24 : 0.16
var _x0 = floor((_cx + pasa) / _an) * _an - pasa, _y0 = floor(_cy / _al) * _al
for (var _y = _y0; _y < _cy + camera_get_view_height(_cam) + 220; _y += _al)
    for (var _x = _x0; _x < _cx + camera_get_view_width(_cam) + 220; _x += _an)
        draw_sprite_ext(spr_niebla_montana, 0, suave(_x), _y, 1, 1, 0, c_white, _a)
