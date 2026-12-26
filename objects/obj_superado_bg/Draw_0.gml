var vx = camera_get_view_x(view_get_camera(0)), vy = camera_get_view_y(view_get_camera(0))
var amarillo = make_colour_rgb(255, 206, 10), marino = make_colour_rgb(8, 42, 86), oscuro = make_colour_rgb(89, 15, 16)
// Como en el original: spr_superado_bg (43x24) es la pantalla en pequeño ampliada 9 veces
if (fase == 0)
{
    draw_sprite_ext(spr_superado_bg, min(t * 0.5, 25), vista_x(), vista_y(), 9 * vista_w() / 384, 9 * vista_h() / 216, 0, c_white, 1)
    exit
}
if (fase == 1)
{
    draw_sprite_ext(spr_superado_bg, 25, vista_x(), vista_y(), 9 * vista_w() / 384, 9 * vista_h() / 216, 0, c_white, 1)
    draw_sprite(texto_spr, min(t * 0.5, 20.5), vx + 85, vy + 104)
    exit
}
draw_sprite_ext(spr_superado_bg2, (fase == 2) ? min(t * 0.5, 12) : 12, vista_x(), vista_y(), 9 * vista_w() / 384, 9 * vista_h() / 216, 0, c_white, 1)
if (fase == 2)
    exit
// Datos del nivel (mismas posiciones que el original)
draw_set_font(global.font_google)
draw_set_halign(fa_left); draw_set_valign(fa_top)
draw_set_color(oscuro)
draw_text(vx + 18, vy + 58, nombre)
draw_sprite(spr_nm_icons, 3, vx + 16, vy + 84)
draw_sprite(spr_nm_icons, 3, vx + 16, vy + 97)
draw_text(vx + 29, vy + 80, etiqueta1)
draw_text(vx + 29, vy + 93, etiqueta2)
draw_sprite(spr_nm_icons, 4, vx + 16, vy + 116)
var _mm = milis div 60000, _ss = (milis div 1000) mod 60, _ms = milis mod 1000
draw_text(vx + 29, vy + 112, string_add_zeros(_mm, 2) + ":" + string_add_zeros(_ss, 2) + ":" + string_add_zeros(_ms, 3))
// "1st Clear!" parpadeando (rojo, blanco, naranja) si eres el primero en superarlo
if (primero)
{
    var _f = (current_time div 100) mod 3
    draw_sprite(_f == 0 ? spr_1stclear_0 : (_f == 1 ? spr_1stclear_1 : spr_1stclear_2), 0, vx + 78, vy + 114)
}
draw_set_valign(fa_middle)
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
