var _x = camera_get_view_x(view_get_camera(0)), _y = camera_get_view_y(view_get_camera(0))
// Fondo; en pantallas más anchas o altas se repite a los lados (en espejo) y sigue el color de arriba y abajo
var _na = ceil(global.vdx / 384)
for (var i = -_na; i <= _na; i++)
{
    var _ex = (i mod 2 == 0) ? 1 : -1, _px = (i mod 2 == 0) ? _x + 384 * i : _x + 384 * (i + 1)
    draw_sprite_ext(bg_anniversary_world, 0, _px, _y, _ex, 1, 0, c_white, 1)
    if (global.vdy > 0)
    {
        draw_sprite_part_ext(bg_anniversary_world, 0, 0, 0, 384, 1, _px, _y - global.vdy, _ex, global.vdy, c_white, 1)
        draw_sprite_part_ext(bg_anniversary_world, 0, 0, 215, 384, 1, _px, _y + 216, _ex, global.vdy, c_white, 1)
    }
}
for (var i = 0; i < 6; i++) draw_sprite(spr_anniversary_muncher, (t * 0.1) mod 2, _x + bichos[i][0], _y + bichos[i][1])
// Vidas, arriba a la izquierda
var _vx = _x - global.vdx, _vy = _y - global.vdy
draw_sprite(spr_mario_small_idle, 0, _vx + 22, _vy - 1)
draw_sprite_ext(spr_dsm_x, 0, _vx + 32, _vy + 19, 0.5, 0.5, 0, c_white, 1)
draw_set_halign(fa_left); draw_set_valign(fa_top)
draw_set_color(c_white); draw_set_alpha(1)
draw_set_font(global.numbers_lives)
draw_text_transformed(_vx + 43, _vy + 16, string(global.aniv_vidas), 0.5, 0.5, 0)
// Por qué nivel vas (solo con una partida a medias)
if (aniv_empezado())
{
    draw_sprite_ext(spr_DSM_level_icon, 0, _vx + 15, _vy + 38, 0.5, 0.5, 0, c_white, 1)
    draw_text_transformed(_vx + 35, _vy + 38.5, string(global.aniv_nivel + 1) + "/6", 0.5, 0.5, 0)
}
draw_set_font(global.font_google)
draw_set_halign(fa_center)
draw_text_transformed(_x + 192, _y + 77, "SUPER ANNIVERSARY WORLD 2026", 2, 2, 0)
// De quién es: esta web solo lo trae
draw_set_color(make_colour_rgb(255, 205, 0))
draw_text_transformed(_x + 192, _y + 141, tr("Este mundo no es nuestro:", "This world isn't ours:", "Este mundo não é nosso:", "Questo mondo non è nostro:", "这个世界不是我们做的："), 1, 1, 0)
draw_text_transformed(_x + 192, _y + 152, tr("es del SMM:WE original, de Sicraft", "it's from the original SMM:WE, by Sicraft", "é do SMM:WE original, do Sicraft", "è dello SMM:WE originale, di Sicraft", "它来自 Sicraft 的原版 SMM:WE"), 1, 1, 0)
draw_set_color(c_white)
draw_set_halign(fa_left)
if (saludo) draw_sprite_ext(spr_anniversary_mariostart, 0, _x + 176, _y + 112, 1, 1, 0, c_white, 1)
else draw_sprite(spr_anniversary_mario, (t * 0.2) mod 3, _x + 176, _y + 112)
