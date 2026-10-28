var vx = camera_get_view_x(view_get_camera(0)), vy = camera_get_view_y(view_get_camera(0))
var amarillo = make_colour_rgb(255, 206, 10), marino = make_colour_rgb(8, 42, 86), oscuro = make_colour_rgb(89, 15, 16)
if (fase == 0)
{
    // Mosaico que tapa la pantalla (azul y luego amarillo)
    for (var i = 0; i < 9; i++)
        for (var j = 0; j < 9; j++)
            draw_sprite(spr_superado_bg, min(t, 25), vx + i * 43, vy + j * 24)
    exit
}
if (fase == 1)
{
    draw_set_color(amarillo)
    draw_rectangle(vx, vy, vx + 384, vy + 216, false)
    draw_sprite(texto_spr, min(t * 0.5, sprite_get_number(texto_spr) - 1), vx + 192 - sprite_get_width(texto_spr) / 2, vy + 100)
    exit
}
// La franja amarilla se forma desde la pantalla entera (fase 2) y se queda (fase 3)
var _f = (fase == 2) ? t / 14 : 1
draw_set_color(marino)
draw_rectangle(vx, vy, vx + 384, vy + 216, false)
draw_set_color(amarillo)
draw_rectangle(vx, vy + 45 * _f, vx + 384, vy + 216 - 36 * _f, false)
if (fase == 2)
    exit
// Datos del nivel
draw_set_font(global.font_google)
draw_set_halign(fa_left); draw_set_valign(fa_middle)
draw_set_color(oscuro)
draw_text(vx + 18, vy + 66, nombre)
draw_sprite_ext(spr_pausaicons, 3, vx + 17, vy + 88, 1, 1, 0, oscuro, 1)
draw_text(vx + 29, vy + 88, etiqueta1)
draw_sprite_ext(spr_pausaicons, 3, vx + 17, vy + 101, 1, 1, 0, oscuro, 1)
draw_text(vx + 29, vy + 101, etiqueta2)
// Reloj y tiempo (mm:ss:mmm)
draw_circle_colour(vx + 21, vy + 120, 4, oscuro, oscuro, true)
draw_line_colour(vx + 21, vy + 120, vx + 21, vy + 117, oscuro, oscuro)
draw_line_colour(vx + 21, vy + 120, vx + 23, vy + 120, oscuro, oscuro)
var _mm = segundos div 60, _ss = segundos mod 60
draw_text(vx + 29, vy + 120, string_replace_all(string_format(_mm, 2, 0), " ", "0") + ":" + string_replace_all(string_format(_ss, 2, 0), " ", "0") + ":000")
// Votos (solo Niveles Mundiales); bloqueados sin sesión o si el nivel es tuyo
if (global.nm_play != 0)
{
    var _sesion = online_logged_in() && string_lower(string(global.author)) != string_lower(global.online_user)
    var _txt = [scr_language(79), scr_language(78)]
    for (var v = 0; v < 2; v++)
    {
        var _voto = (v == 0) ? -1 : 1
        var _bx = vx + 279 + v * 62, _by = vy + 109
        var _elegido = (global.nm_voto == _voto)
        var _sc = (voto_hover == _voto) ? 1.06 : 1
        var _fondo = !_sesion ? 3 : (_elegido ? ((v == 1) ? 1 : 2) : 0)
        draw_sprite_ext(spr_nm_likes_bg, _fondo, _bx, _by, _sc, _sc, 0, c_white, 1)
        var _cor = !_sesion ? 2 : (_elegido ? 1 : 0)
        draw_sprite_ext((v == 1) ? spr_nm_likes_heart : spr_nm_likes_brokenheart, _cor, _bx, _by - 7, _sc, _sc, 0, c_white, 1)
        draw_set_halign(fa_center)
        draw_set_color(!_sesion ? make_colour_rgb(110, 119, 126) : (_elegido ? c_white : oscuro))
        draw_text(_bx, _by + 10, _txt[v])
    }
}
draw_set_halign(fa_left); draw_set_valign(fa_top)
