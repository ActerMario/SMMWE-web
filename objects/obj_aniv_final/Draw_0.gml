var _vx = vista_x(), _vy = vista_y(), _vw = vista_w(), _vh = vista_h()
var _aw = sprite_get_width(bg_airship), _ah = sprite_get_height(bg_airship)
draw_set_alpha(1)
// Cielo que se mueve (bg_airship en y -210 y a -0.5 por paso, como en la sala del original)
if (_vy < -210) draw_sprite_part_ext(bg_airship, 0, 0, 0, 1, 1, _vx, _vy, _vw, -210 - _vy + 1, c_white, 1)
for (var _x = floor((_vx + nubes) / _aw) * _aw - nubes; _x < _vx + _vw; _x += _aw) draw_sprite(bg_airship, 0, _x, -210)
// Pilares y suelo
for (var _x = floor(_vx / 64) * 64; _x < _vx + _vw; _x += 64) draw_sprite(bg_victory_pilar, 0, _x, 48)
for (var _x = floor(_vx / 32) * 32; _x < _vx + _vw; _x += 32)
{
    draw_sprite(bg_victory_ground, 0, _x, 176)
    if (_vy + _vh > 224) draw_sprite_part_ext(bg_victory_ground, 0, 0, 47, 32, 1, _x, 224, 1, _vy + _vh - 224, c_white, 1)
}
draw_sprite(spr_princess, beso, 416, 144)
if (px_m < 384) skin_dibujar(s_walk, (t * 0.15) mod sprite_get_number(s_walk), px_m, 144, 1, 1, 0, c_white, 1)
else skin_dibujar(s_idle, 0, px_m, 144, 1, 1, 0, c_white, 1)
if (negro <= 0) exit
draw_set_alpha(negro)
draw_set_color(c_black)
draw_rectangle(_vx - 1, _vy - 1, _vx + _vw + 1, _vy + _vh + 1, false)
draw_set_alpha(1)
if (secreto > 0)
{
    draw_sprite_ext(spr_bg_badending, 0, _vx + _vw / 2 - 192, _vy + _vh / 2 - 108, 0.5, 0.5, 0, c_white, min(1, secreto))
    exit
}
draw_set_font(global.font_google)
draw_set_halign(fa_center); draw_set_valign(fa_top)
var _cx = _vx + _vw / 2, _y = _vy + _vh - sube, _dor = make_colour_rgb(223, 197, 140)
for (var i = 0; i < array_length(linea); i++)
{
    var _l = linea[i]
    draw_set_color(_l[1] ? _dor : c_white)
    if (_y > _vy - 24 && _y < _vy + _vh) draw_text_transformed(_cx, _y, _l[0], _l[2], _l[2], 0)
    _y += _l[3]
}
draw_set_halign(fa_left)
draw_set_color(c_white)
