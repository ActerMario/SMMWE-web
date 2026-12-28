var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx, my = mouse_y - cy
var d = global.sf_estrellas
var _l = floor(global.vdx), _b = floor(global.vdy)   // lo que se ve de más a los lados y arriba y abajo
var t = current_time / 1000
anim += 0.25
draw_set_font(global.font_google)

// Fondo: color de la dificultad con la cuadrícula de cuadros (spr_DSM_grid); en la partida, montañas y nubes encima
vista_repetir(spr_DSM_bg, d, cx, cy, 1, true)
vista_repetir(spr_DSM_grid, 0, cx, cy, 1, true)
if (pantalla != "menu")
{
    // Montañas oscuras (spr_DSM_shadow a la mitad) y nubes
    vista_repetir([spr_DSM_shadow, spr_DSM_shadow_1, spr_DSM_shadow_2, spr_DSM_shadow][d], 0, cx, cy - _b, 0.5, false)
    for (var n = 0; n < array_length(nubes); n++)
        draw_sprite_ext(spr_DSM_cloud, min(d, 2), cx + nubes[n][0], cy - _b + nubes[n][1], 0.5, 0.5, 0, c_white, 1)
}

// Castillo de Peach (hasta el sexto nivel) y el camino con sus puntos (igual en las dos pantallas)
var _ps = (pantalla == "menu" && hay_partida(d)) ? sinfin_leer(d) : undefined
if (pantalla == "menu")
    camino(cx, cy, is_struct(_ps) ? _ps.nodo : 0, is_struct(_ps) ? _ps.temas : undefined, !is_struct(_ps) || _ps.superados < 6)
else if (saliendo)
    camino(cx, cy, 6, global.sf_temas, global.sf_superados <= 6)
else
    camino(cx, cy, global.sf_nodo, global.sf_temas, global.sf_superados < 6)

// Récord (píldora con la moneda azul)
var _ry = (pantalla == "menu") ? 53 - _b : 11 - _b
// (spr_DSM_record y spr_DSM_exit son semitransparentes: se ven del color del fondo)
draw_sprite_ext(spr_DSM_record, 0, cx + 280 + _l, cy + _ry, 0.5, 0.5, 0, c_white, 1)
draw_set_valign(fa_middle); draw_set_color(c_white)
draw_text(cx + 292 + _l, cy + _ry + 7.5, txt.record)
draw_text(cx + 341 + _l, cy + _ry + 7.5, string((pantalla == "mapa") ? max(record, global.sf_superados) : record))
// Los saltados solo salen si hay alguno
var _salt = (pantalla == "menu") ? (is_struct(_ps) ? _ps.saltados : 0) : global.sf_saltados
if (_salt > 0)
{
    draw_sprite_ext(spr_DSM_skiped, 0, cx + 280 + _l, cy + _ry + 25, 0.5, 0.5, 0, c_white, 1)
    draw_text(cx + 292 + _l, cy + _ry + 32.5, "Skiped")
    draw_text(cx + 341 + _l, cy + _ry + 32.5, string(_salt))
}
draw_set_valign(fa_top)

// ================= PESTAÑAS DE DIFICULTAD =================
if (pantalla == "menu")
{
    // Mario saludando en el punto por el que va la partida guardada
    if (is_struct(_ps))
    {
        var _mx = cx + mapa_x(nodos_x[_ps.nodo])
        draw_sprite_ext(spr_DSM_level_active, 0, _mx, cy + camino_y, 0.5, 0.5, 0, c_white, 1)
        draw_sprite_ext(spr_SMB_mario_mega_victory, 0, _mx, cy + 134, 0.7, 0.7, 0, c_white, 1)
    }
    // Ondas de abajo y botones
    for (var fx = -8 * ceil(global.vdx / 8); fx < 384 + global.vdx; fx += 8)
        draw_sprite_ext(spr_DSM_footer, d, cx + fx, cy + 187 + _b, 0.5, 0.5, 0, c_white, 1)
    draw_sprite(global.hd ? spr_nm_volver : spr_back_button_white, 0, cx + 4 - _l, cy + 190 + _b)
    draw_set_halign(fa_center); draw_set_valign(fa_middle)
    var _bot = hay_partida(d) ? ["continuar", "nueva"] : ["nueva"]
    for (var b = 0; b < array_length(_bot); b++)
    {
        var _bx = (_bot[b] == "nueva") ? 285 + _l : 197 + _l
        var _hb = (hover == _bot[b])
        draw_sprite_ext(spr_DSM_button, _hb ? 1 : 0, cx + _bx, cy + 195 + _b, 0.5, 0.5, 0, c_white, 1)
        draw_set_color(_hb ? make_colour_rgb(253, 203, 0) : col_oscuro)
        draw_text(cx + _bx + 45, cy + 201 + _b, (_bot[b] == "nueva") ? txt.nueva : txt.continuar)
        if (_hb) esquinas(cx + _bx, cy + 195 + _b, 87, 16)
    }
    // Cabecera como en Niveles Mundiales
    vista_cabecera(cx, cy - _b)
    draw_sprite_ext(spr_nm_robot, 0, cx + 197, cy - _b + 10, 1, 1, -8, c_white, 1)   // en Sin Fin el robot no se mueve
    draw_sprite(spr_nm_profile, 0, cx + 4 - _l, cy - _b + 5)
    draw_sprite(spr_nm_player, clamp(global.jugador, 0, 3), cx + 4 - _l, cy - _b + 5)
    draw_sprite(spr_nm_mode_icon, 1, cx + 34 - _l, cy - _b + 9)
    draw_set_halign(fa_left); draw_set_color(c_white)
    draw_text(cx + 54 - _l, cy - _b + 15, txt.titulo)
    draw_sprite(spr_menu, 0, cx + 360 + global.vdx, cy - _b + 4)
    if (hover == "menu") esquinas(cx + 360 + global.vdx, cy - _b + 4, 21, 22)
    // Franja de pestañas (Fácil, Normal, Difícil, Experto)
    vista_repetir(spr_DSM_banner, d, cx, cy - _b + 27, 1, false)
    draw_sprite_stretched(spr_nm_shadow, 0, cx - _l, cy - _b + 48, 384 + 2 * _l, 8)   // sombra de la franja
    draw_set_halign(fa_center)
    for (var i = 0; i < 4; i++)
    {
        var _sel = (i == d), _hov = (hover == "d" + string(i))
        var _pe = pest(i)
        // Como obj_DSM_tabs del 3.5.1: la seleccionada usa spr_DSM_buttons_hover; al pasar el ratón
        // por una que no lo está, se vuelve más transparente (se oscurece con la franja) y salen las esquinas
        pest_dibujar(_sel ? spr_DSM_buttons_hover : spr_DSM_buttons, d, cx + _pe[0], cy - _b + 29, _pe[1], (_hov && !_sel) ? 0.8 : 1)
        draw_set_color((d == 0) ? make_colour_rgb(0, 151, 132) : c_white)
        draw_text(cx + _pe[0] + _pe[1] div 2 + 2, cy - _b + 35.5, txt.dificultad[i])
        if (_hov) esquinas(cx + _pe[0], cy - _b + 29, _pe[1], 16)
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    exit
}

// ================= MAPA (partida en marcha) =================
// El punto que deja Mario encoge; el suyo es azul hasta que sale el amarillo
if (viejo > 0)
    draw_sprite_ext(spr_DSM_level_active, 0, cx + mapa_x(mario_x), cy + camino_y, viejo * 0.5, viejo * 0.5, 0, c_white, 1)
if (!saliendo)
{
    var _nx = cx + mapa_x(nodos_x[global.sf_nodo])
    if (punto_fase == 0) draw_sprite_ext(spr_DSM_level, 0, _nx, cy + camino_y, 0.5, 0.5, 0, c_white, 1)
    else draw_sprite_ext(spr_DSM_level_active, 0, _nx, cy + camino_y, punto * 0.5, punto * 0.5, 0, c_white, 1)
}
// El Mario de la 3.6.0: andando, quieto de lado y saludando después de darle a "Jugar"
var _spr = andando ? spr_SMB_mario_mega_walk : ((cargando || espera_jugar > 0) ? spr_SMB_mario_mega_victory : spr_SMB_mario_mega_idle)
draw_sprite_ext(_spr, andando ? anim * 0.6 : 0, cx + mapa_x(mario_x), cy + 134, 0.7, 0.7, 0, c_white, 1)
// Bocadillo "Jugar"
if (listo && !cargando && espera_jugar < 0)
{
    var _hj = (hover == "jugar")
    draw_sprite_ext(spr_DSM_play, 0, cx + mapa_x(mario_x), cy + 131, 0.5, 0.5, 0, _hj ? make_colour_rgb(255, 210, 210) : c_white, 1)
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_color(c_white)
    draw_text(cx + mapa_x(mario_x), cy + 118.5, txt.jugar)
    draw_set_halign(fa_left); draw_set_valign(fa_top)
}
// Arriba: vidas y niveles superados
draw_sprite_ext(spr_SMB_mario_mega_idle, 0, cx + 21 - _l, cy + 13 - _b, 0.5, 0.5, 0, c_white, 1)
draw_sprite_ext(spr_dsm_x, 0, cx + 29 - _l, cy + 17 - _b, 0.5, 0.5, 0, c_white, 1)
draw_set_font(global.numbers_lives); draw_set_color(c_white)
draw_text_transformed(cx + 41 - _l, cy + 14 - _b, string_add_zeros(global.lives, 2), 0.5, 0.5, 0)
draw_sprite_ext(spr_DSM_level_icon, 0, cx + 76 - _l, cy + 13 - _b, 0.5, 0.5, 0, c_white, 1)
draw_text_transformed(cx + 94 - _l, cy + 14 - _b, string(global.sf_superados), 0.5, 0.5, 0)
draw_set_font(global.font_google)
// Salir
var _hs = (hover == "salir")
draw_sprite_ext(spr_DSM_exit, 0, cx + 11 - _l, cy + 192 + _b, 0.5, 0.5, 0, c_white, _hs ? 1 : 0.85)
draw_set_valign(fa_middle); draw_set_color(col_oscuro)
draw_text(cx + 27 - _l, cy + 200 + _b, txt.salir)
draw_set_valign(fa_top)
// Buscando nivel: círculo de puntos girando abajo a la derecha
if (cargando || espera_jugar > 0)
{
    draw_sprite_ext(spr_load_image, 0, cx + 366 + _l, cy + 199 + _b, 1, 1, -current_time * 0.48, c_white, 1)
}
if (mensaje != "")
{
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_color(c_white)
    draw_text(cx + 192, cy + 100, mensaje)
    draw_set_halign(fa_left); draw_set_valign(fa_top)
}
