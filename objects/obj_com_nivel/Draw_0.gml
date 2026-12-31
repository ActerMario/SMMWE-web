// Si la respuesta se ha perdido (la pausa apaga este objeto) o ha fallado, se vuelve a pedir
if (req_n < 3 && current_time - req_t > 5000 && (!is_struct(global.com_nivel) || global.com_nivel.code != global.level_id || global.com_nivel.t < 0))
{
    req_n++
    req_t = current_time
    req = online_request("GET", "/api/levels/" + string(global.level_id) + "/comments?in=1", undefined)
}
if (com_ver_leer() == 0 || !is_struct(global.com_nivel) || global.com_nivel.code != global.level_id) exit
var _l = global.com_nivel.lista, _x0 = vista_x() - 60, _y0 = vista_y() - 70, _x1 = _x0 + vista_w() + 120, _y1 = _y0 + vista_h() + 140
var _mx = -9999, _my = -9999
if (instance_exists(obj_mario)) { _mx = obj_mario.x; _my = obj_mario.y }
// Solo se abre el que está más cerca
var _cerca = -1, _d = 34
for (var i = 0; i < array_length(_l); i++)
{
    var _c = _l[i]
    if (_c.zone != global.zona) continue
    var _dd = point_distance(_mx, _my, _c.x, _c.y)
    if (_dd < _d) { _d = _dd; _cerca = i }
}
for (var i = 0; i < array_length(_l); i++)
{
    var _c = _l[i]
    _c.ab = clamp(_c.ab + ((i == _cerca) ? 0.125 : -0.125), 0, 1)
    if (_c.zone != global.zona || _c.x < _x0 || _c.x > _x1 || _c.y < _y0 || _c.y > _y1 || _c.ab > 0) continue
    draw_sprite_ext(spr_com_iconos, 12, _c.x, vuelta_y(_c.y) - 8, 0.16, 0.16, 0, _c.mine ? make_colour_rgb(255, 224, 90) : c_white, 0.85)
}
for (var i = 0; i < array_length(_l); i++)
{
    var _c = _l[i]
    if (_c.ab <= 0 || _c.zone != global.zona) continue
    var _cy = vuelta_y(_c.y)
    // Encima de su sitio; si no cabe, debajo
    var _k = 0.5 + 0.5 * _c.ab, _w = 104 * _k, _h = 62 * _k
    var _abajo = (_cy - 84 < vista_y()), _bx = clamp(_c.x - _w / 2, vista_x() + 2, vista_x() + vista_w() - _w - 2), _by = _abajo ? _cy + 14 : _cy - 22 - _h
    draw_set_alpha(_c.ab)
    draw_set_colour(_c.mine ? make_colour_rgb(255, 224, 90) : c_white)
    px_roundrect(round(_bx), round(_by), round(_bx + _w), round(_by + _h), 6, 6, false)
    for (var k = 0; k < 6; k++) px_caja(round(_c.x) - 6 + k, _abajo ? round(_by) - 1 - k : round(_by + _h) + 1 + k, 12 - 2 * k, 1)
    com_contenido(_c, _bx + 4 * _k, _by + 4 * _k, _k)
    com_cara(_c.emotion, _bx + 4, _by + 4, _k)
    draw_set_alpha(1)
}
draw_set_colour(c_white)
