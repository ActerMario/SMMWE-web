/// @description Contrarrelojes Ninji, como en SMM2 (medidas de su pantalla)
var cx = vista_x() + global.vdx, cy = vista_y() + global.vdy, _l = floor(global.vdx), _b = floor(global.vdy), t = current_time / 1000
var _os = make_colour_rgb(0, 24, 59), _am = make_colour_rgb(255, 206, 0), _ro = make_colour_rgb(89, 15, 16), _cr = make_colour_rgb(255, 253, 237)
zonas = []
draw_set_font(global.font_google); draw_set_alpha(1); draw_set_halign(fa_left); draw_set_valign(fa_top)
// Fondo azul con el dibujo de los ninjis
draw_set_colour(make_colour_rgb(28, 110, 176)); px_caja(vista_x(), vista_y(), vista_w(), vista_h())
with (obj_online_mundo) mosaico(spr_nj_patron, cx, cy, 64, 64, 0.10, 0.5)   // el mismo movimiento que los demás menús
var _n = array_length(eventos), _sube = round(194 * (1 - sm_curva(entra, 0, 15))), _q = max(0, quedan - (current_time - t_quedan) / 1000)
for (var _i = 0; _i < _n; _i++)
{
    var _y = round(lis_y(_i) - scroll) + _sube, _k = lis_k(_i), _e = eventos[_i], _alto = 51 + round(108 * _k)
    if (_y > 218 + _b || _y + _alto < 20) continue
    var _x0 = cx + 71, _y0 = cy + _y, _h = (hover == "e" + string(_i))
    draw_set_colour(make_colour_rgb(20, 78, 130)); px_roundrect(_x0, _y0 + 2, _x0 + 251, _y0 + _alto + 1, 6, 6, false)
    draw_set_colour(_cr); px_roundrect(_x0, _y0, _x0 + 251, _y0 + _alto - 1, 6, 6, false)
    draw_set_colour(c_white)
    draw_sprite(spr_carteles_small, clamp(_e.style, 0, 5), _x0 + 3, _y0 + 1)
    draw_set_colour(_ro)
    var _nm = _e.name
    while (string_width(_nm) > 214 && string_length(_nm) > 1) _nm = string_copy(_nm, 1, string_length(_nm) - 1)
    draw_text(_x0 + 32, _y0 + 1, _nm)
    draw_set_colour(c_white)
    online_tema_dibujar(_e, _x0 + 3, _y0 + 14)
    // Hasta cuándo, sobre la imagen
    draw_set_alpha(0.75); draw_set_colour(make_colour_rgb(40, 40, 50)); px_caja(_x0 + 3, _y0 + 40, 74, 12); draw_set_alpha(1)
    draw_set_colour(_e.live ? _am : c_white)
    draw_set_valign(fa_middle); texto_cabe(_x0 + 6, _y0 + 46 + texto_dy(), _e.live ? txt.semana : txt.fin, 68); draw_set_valign(fa_top)
    // Franja del récord
    draw_set_colour(make_colour_rgb(228, 229, 222)); px_caja(_x0 + 81, _y0 + 15, 80, 15)
    draw_set_colour(make_colour_rgb(213, 214, 207)); px_caja(_x0 + 153, _y0 + 15, 94, 15)
    for (var _j = 0; _j < 15; _j++) px_caja(_x0 + 153 - floor((14 - _j) * 0.8), _y0 + 15 + _j, 12, 1)
    draw_sprite_ext(spr_nj_menu, 1, _x0 + 88, _y0 + 22.5, 0.17, 0.17, 0, _ro, 1)
    draw_set_colour(_ro)
    texto_en_caja(_x0 + 96, _y0 + 17, txt.personal, 10, 58, 12)
    draw_set_halign(fa_center)
    draw_set_valign(fa_middle); draw_text(_x0 + 200, _y0 + 22.5 + texto_dy(), (_e.mine > 0) ? online_tiempo(_e.mine) : "-:--,---"); draw_set_valign(fa_top)
    draw_set_halign(fa_left)
    draw_set_colour(c_white); draw_sprite(spr_nm_icons, 1, _x0 + 82, _y0 + 34)
    draw_set_colour(_ro); draw_set_valign(fa_middle); draw_text(_x0 + 98, _y0 + 38.5 + texto_dy(), string(_e.runners)); draw_set_valign(fa_top)
    if (_e.mine > 0) draw_sprite_ext(spr_nj_menu, 0, _x0 + 238, _y0 + 40, 0.24, 0.24, 0, make_colour_rgb(226, 40, 40), 1)
    if (!sellos && _y + 51 > 46) zona("e" + string(_i), 71, max(46, _y), 252, 51 - max(0, 46 - _y))
    if (_h) esquinas(_x0, _y0, 251, _alto - 1)
    if (_i != sel || ab_t < 5) continue
    // Lo de dentro (aparece cuando ya se ha abierto)
    draw_set_alpha((ab_t - 5) / 5)
    draw_set_colour(make_colour_rgb(253, 247, 205)); px_roundrect(_x0 + 4, _y0 + 55, _x0 + 247, _y0 + 124, 4, 4, false)
    draw_set_colour(_ro)
    if (!ver_top)
    {
        draw_text(_x0 + 9, _y0 + 57, txt.por + _e.author)
        texto_en_caja(_x0 + 9, _y0 + 71, (_e.description != "") ? _e.description : txt.sin_desc, 12, 232, 50)
    }
    else if (array_length(top) == 0) texto_en_caja(_x0 + 9, _y0 + 60, (req_top == -1) ? txt.nadie : "...", 12, 232, 50)
    else
    {
        for (var _j = 0; _j < min(10, array_length(top)); _j++)
        {
            var _tx = _x0 + 9 + 120 * (_j div 5), _ty = _y0 + 57 + (_j mod 5) * 11
            draw_set_colour((_j == 0) ? make_colour_rgb(214, 130, 0) : _ro)
            var _tn = string(_j + 1) + ". " + top[_j].name
            while (string_width(_tn) > 68 && string_length(_tn) > 4) _tn = string_copy(_tn, 1, string_length(_tn) - 1)
            draw_text(_tx, _ty, _tn)
            draw_set_halign(fa_right); draw_text(_tx + 112, _ty, online_tiempo(top[_j].ms)); draw_set_halign(fa_left)
        }
        if (pos > 10) { draw_set_colour(_ro); draw_text(_x0 + 9, _y0 + 113, txt.tuyo + ": " + string(pos)) }
    }
    var _ho = (hover == "otros"), _hj = (hover == "jugar"), _by = _y0 + 131
    draw_sprite_ext(spr_nm_button_play, _hj ? 1 : 0, _x0 + 164, _by, 1, 1, 0, c_white, draw_get_alpha())
    draw_set_colour(make_colour_rgb(200, 180, 120)); px_roundrect(_x0 + 74, _by + 1, _x0 + 157, _by + 21, 4, 4, false)
    draw_set_colour(_ho ? _ro : make_colour_rgb(250, 197, 0)); px_roundrect(_x0 + 74, _by, _x0 + 157, _by + 20, 4, 4, false)
    draw_set_halign(fa_center); draw_set_valign(fa_middle)
    draw_set_colour(_ho ? _am : _ro); draw_text(_x0 + 116, _by + 10.5 + texto_dy(), ver_top ? txt.descr : txt.otros)
    draw_set_colour(_hj ? _am : _ro); draw_text(_x0 + 216, _by + 10.5 + texto_dy(), txt.jugar)
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    draw_set_alpha(1)
    if (ab_t >= 10 && !sellos && _y + 131 > 46)
    {
        zona("otros", 145, _y + 131, 84, 21); zona("jugar", 235, _y + 131, 81, 22)
        if (_ho) esquinas(_x0 + 74, _by, 84, 21)
        if (_hj) esquinas(_x0 + 164, _by, 81, 21)
    }
}
if (_n == 0 && !cargando && mensaje != "") { draw_set_colour(c_white); draw_set_halign(fa_center); draw_text_ext(cx + 192, cy + 110, mensaje, 12, 240); draw_set_halign(fa_left) }
// Barra de la derecha
if (lis_max() > 0)
{
    var _tot = lis_max() + 162 + _b, _al = max(14, 149 * (162 + _b) / _tot)
    draw_set_colour(make_colour_rgb(51, 133, 194)); px_caja(cx + 369 + _l, cy + 57, 4, 149)
    draw_set_colour(make_colour_rgb(82, 78, 98)); px_caja(cx + 369 + _l, cy + round(57 + (149 - _al) * clamp(scroll / lis_max(), 0, 1)), 4, round(_al))
}
// Cabecera: título, estrellas y ninji; debajo, la cinta con lo que queda
draw_set_alpha(0.25); draw_set_colour(c_black); px_caja(vista_x(), cy - _b + 47, vista_w(), 2); draw_set_alpha(1)
// La cabecera, la misma de todos los menús de Niveles Mundiales
vista_cabecera(cx, cy - _b)
draw_sprite_ext(spr_nm_robot, 0, cx + 198, cy - _b + (global.hd ? 10.5 : 13) + sin(t * 2.5) * 2, 1, 1, 360 - ((t * (global.hd ? 60 : 80)) mod 360), c_white, 1)
draw_sprite(spr_nm_profile, 0, cx + 4 - _l, cy - _b + 5)
with (obj_online_mundo) dibujar_icono(cx + 2 - _l, cy - _b + 3)
draw_sprite_ext(spr_nj_corre, floor(t * 9) mod 4, cx + 42 - _l, cy - _b + 14, 0.15, 0.15, 0, c_white, 1)
draw_set_valign(fa_middle)
draw_set_colour(c_white); draw_text(cx + 54 - _l, cy - _b + (global.hd ? 13 : 16), txt.titulo)
draw_set_colour(make_colour_rgb(37, 143, 208)); px_caja(vista_x(), cy - _b + 28, vista_w(), 19)
draw_set_colour(c_white)
var _hay = (_n > 0 && eventos[0].live)
if (_hay)
{
    draw_sprite_ext(spr_nj_corre, floor(t * 9) mod 4, cx + 146, cy - _b + 38, 0.17, 0.17, 0, c_white, 1)
    draw_text(cx + 158, cy - _b + 37.5 + texto_dy(), txt.marcha)
    draw_set_halign(fa_right)
    draw_text(cx + 372 + _l, cy - _b + 37.5 + texto_dy(), (_q >= 86400) ? txt.dias + string(floor(_q / 86400)) : ((_q >= 3600) ? txt.horas + string(floor(_q / 3600)) : txt.minutos + string(floor(_q / 60))))
    draw_set_halign(fa_left)
}
else if (!cargando) { draw_set_halign(fa_center); draw_text(cx + 192, cy - _b + 37.5 + texto_dy(), txt.ninguno); draw_set_halign(fa_left) }
draw_set_valign(fa_top)
draw_set_colour(c_white)
// Columna de la izquierda, en los sitios de los demás menús: tarjeta de sellos (donde el identificador), recargar y volver
draw_set_colour((hover == "sellos") ? make_colour_rgb(120, 190, 240) : make_colour_rgb(88, 167, 225)); px_roundrect(cx - _l - 5, cy + 96, cx - _l + 28, cy + 129, 4, 4, false)
draw_sprite_ext(spr_nj_menu, 0, cx + 14 - _l, cy + 113, 0.36, 0.36, 0, c_white, 1)
zona("sellos", -_l, 96, 29, 34)
draw_set_colour(c_white)
if (!sellos)
{
    draw_sprite(spr_nm_refresh, (hover == "recargar") ? 1 : 0, cx - _l, cy + 136); zona("recargar", -_l, 136, 29, 34)
    draw_sprite(global.hd ? spr_nm_volver : spr_back_button_white, 0, cx + 5 - _l, cy + 185 + _b); zona("volver", 5 - _l, 185 + _b, 23, 23)
    draw_sprite(spr_menu, 0, cx + 361 + _l, cy + 4 - _b); zona("menu", 361 + _l, 4 - _b, 21, 22)
    zona("perfil", 4 - _l, 5 - _b, 20, 20)
    if (hover == "volver") esquinas(cx + 5 - _l, cy + 185 + _b, 23, 23)
    if (hover == "menu") esquinas(cx + 361 + _l, cy + 4 - _b, 21, 22)
    if (hover == "perfil") esquinas(cx + 4 - _l, cy + 5 - _b, 20, 20)
    if (flecha > 0)
    {
        var _fy = cy + 206 + _b - 20 * flecha / 5, _hf = (hover == "subir")
        draw_set_alpha(flecha / 5); draw_set_colour(_hf ? _ro : c_white); px_roundrect(cx + 340 + _l, _fy, cx + 360 + _l, _fy + 19, 5, 5, false); draw_set_alpha(1)
        draw_sprite_ext(spr_com_iconos, 0, cx + 350.5 + _l, _fy + 10, 0.26, 0.26, 0, _hf ? _am : _ro, flecha / 5)
        if (flecha == 5) zona("subir", 340 + _l, 186 + _b, 21, 20)
        if (_hf) esquinas(cx + 340 + _l, _fy, 20, 19)
    }
}
else
{
    // Tarjeta de sellos: uno por cada contrarreloj superada
    draw_set_alpha(0.5); draw_set_colour(c_black); px_caja(vista_x(), vista_y(), vista_w(), vista_h()); draw_set_alpha(1)
    draw_set_colour(_cr); px_roundrect(cx + 42, cy + 42, cx + 341, cy + 173, 10, 10, false)
    draw_set_colour(make_colour_rgb(37, 143, 208)); px_roundrect(cx + 48, cy + 48, cx + 335, cy + 167, 8, 8, true)
    var _hs = 0
    for (var _i = 0; _i < 20; _i++)
    {
        var _sx = cx + 72 + (_i mod 10) * 26.6, _sy = cy + 98 + (_i div 10) * 38, _si = (_i < _n && eventos[_i].mine > 0)
        draw_set_colour(make_colour_rgb(228, 229, 222)); px_circulo(_sx, _sy, 11, false)
        if (_si) { _hs++; draw_set_colour(make_colour_rgb(226, 40, 40)); px_circulo(_sx, _sy, 11, false); draw_sprite_ext(spr_nj_menu, 0, _sx, _sy, 0.32, 0.32, 0, c_white, 1) }
    }
    draw_set_colour(_ro); draw_set_halign(fa_center)
    draw_text_transformed(cx + 192, cy + 56, txt.tarjeta + "  " + string(_hs) + " / 20", 1.2, 1.2, 0)
    draw_set_halign(fa_left)
    zonas = []
    zona("sellos", -_l, -_b, 384 + 2 * _l, 216 + 2 * _b)
}
if (cargando)
{
    for (var _i = 0; _i < 8; _i++)
    {
        draw_set_alpha(((_i + floor(t * 10)) mod 8) / 8 + 0.12); draw_set_colour(c_white)
        px_elipse(cx + 192 + 8 * dcos(-_i * 45) - 2, cy + 120 + 8 * dsin(-_i * 45) - 2, cx + 192 + 8 * dcos(-_i * 45) + 2, cy + 120 + 8 * dsin(-_i * 45) + 2, false)
    }
    draw_set_alpha(1)
}
draw_set_colour(c_white)
