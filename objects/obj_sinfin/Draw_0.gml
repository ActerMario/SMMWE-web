var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx, my = mouse_y - cy
var d = global.sf_estrellas
var t = current_time / 1000
anim += 0.25
draw_set_font(global.font_google)
var col_camino = [make_colour_rgb(140, 200, 190), make_colour_rgb(150, 215, 125), make_colour_rgb(210, 185, 160), make_colour_rgb(150, 155, 205)][d]

// Fondo: color de la dificultad con la cuadrícula de cuadros (spr_DSM_grid); en la partida, montañas y nubes encima
draw_sprite(spr_DSM_bg, d, cx, cy)
draw_sprite(spr_DSM_grid, 0, cx, cy)
if (pantalla != "menu")
{
    // Montañas oscuras (spr_DSM_shadow a la mitad) y nubes
    draw_sprite_ext([spr_DSM_shadow, spr_DSM_shadow_1, spr_DSM_shadow_2, spr_DSM_shadow][d], 0, cx, cy, 0.5, 0.5, 0, c_white, 1)
    for (var n = 0; n < array_length(nubes); n++)
        draw_sprite_ext(spr_DSM_cloud, min(d, 2), cx + nubes[n][0], cy + nubes[n][1], 0.5, 0.5, 0, c_white, 1)
}

// Castillo de Peach y el camino con sus puntos (igual en las dos pantallas)
draw_sprite_ext(spr_DSM_castle_peach, anim * 0.3, cx + 27, cy + 86, 0.5, 0.5, 0, c_white, 1)
draw_set_color(col_camino)
draw_rectangle(cx + 45, cy + 129, cx + 47, cy + camino_y - 2, false)
draw_rectangle(cx + 47, cy + camino_y - 1, cx + 384, cy + camino_y + 1, false)
draw_rectangle(cx + 46, cy + camino_y - 2, cx + 48, cy + camino_y, false)
for (var k = 0; k < 6; k++)
    draw_circle(cx + nodos_x[k], cy + camino_y, 2.5, false)

// Récord (píldora con la moneda azul)
var _ry = (pantalla == "menu") ? 53 : 11
// (spr_DSM_record y spr_DSM_exit son semitransparentes: se ven del color del fondo)
draw_sprite_ext(spr_DSM_record, 0, cx + 281, cy + _ry, 0.5, 0.5, 0, c_white, 1)
draw_set_valign(fa_middle); draw_set_color(c_white)
draw_text(cx + 292, cy + _ry + 9, txt.record)
draw_text(cx + 340, cy + _ry + 9, string(record))
draw_set_valign(fa_top)

// ================= PESTAÑAS DE DIFICULTAD =================
if (pantalla == "menu")
{
    // Mario en el punto de la partida guardada
    if (hay_partida(d))
    {
        draw_sprite_ext(spr_DSM_level_active, 0, cx + nodos_x[0], cy + camino_y, 0.5, 0.5, 0, c_white, 1)
        draw_sprite(spr_SMB_mario_small_idle, 0, cx + nodos_x[0], cy + camino_y - 30)
    }
    // Ondas de abajo y botones
    for (var fx = 0; fx < 384; fx += 16)
        draw_sprite(spr_DSM_footer, d, cx + fx, cy + 188)
    draw_sprite(spr_back_button_white, 0, cx + 4, cy + 190)
    draw_set_halign(fa_center); draw_set_valign(fa_middle)
    var _bot = hay_partida(d) ? ["continuar", "nueva"] : ["nueva"]
    for (var b = 0; b < array_length(_bot); b++)
    {
        var _bx = (_bot[b] == "nueva") ? 285 : 197
        var _hb = (hover == _bot[b])
        draw_sprite_ext(spr_DSM_button, _hb ? 1 : 0, cx + _bx, cy + 195, 0.5, 0.5, 0, c_white, 1)
        draw_set_color(_hb ? make_colour_rgb(253, 203, 0) : col_oscuro)
        draw_text(cx + _bx + 43, cy + 203, (_bot[b] == "nueva") ? txt.nueva : txt.continuar)
        if (_hb) esquinas(cx + _bx, cy + 195, 87, 16)
    }
    // Cabecera como en Niveles Mundiales
    draw_sprite(spr_nm_bg, 0, cx, cy)
    draw_sprite_ext(spr_nm_robot, 0, cx + 197, cy + 10, 1, 1, -8, c_white, 1)   // en Sin Fin el robot no se mueve
    draw_sprite(spr_nm_profile, 0, cx + 4, cy + 5)
    draw_sprite(spr_nm_player, clamp(global.jugador, 0, 3), cx + 4, cy + 5)
    draw_sprite(spr_nm_mode_icon, 1, cx + 35, cy + 8)
    draw_set_halign(fa_left); draw_set_color(c_white)
    draw_text(cx + 54, cy + 16, txt.titulo)
    draw_sprite(spr_menu, 0, cx + 361, cy + 4)
    if (hover == "menu") esquinas(cx + 361, cy + 4, 21, 22)
    // Franja de pestañas (Fácil, Normal, Difícil, Experto)
    draw_sprite(spr_DSM_banner, d, cx, cy + 27)
    draw_set_halign(fa_center)
    for (var i = 0; i < 4; i++)
    {
        var _sel = (i == d), _hov = (hover == "d" + string(i))
        // Como obj_DSM_tabs del 3.5.1: la seleccionada usa spr_DSM_buttons_hover; al pasar el ratón
        // por una que no lo está, se vuelve más transparente (se oscurece con la franja) y salen las esquinas
        draw_sprite_ext(_sel ? spr_DSM_buttons_hover : spr_DSM_buttons, d, cx + 13 + i * 91, cy + 29, 1, 1, 0, c_white, (_hov && !_sel) ? 0.8 : 1)
        draw_set_color((d == 0) ? (_sel ? make_colour_rgb(30, 150, 130) : make_colour_rgb(40, 160, 140)) : c_white)
        draw_text(cx + 13 + i * 91 + 44, cy + 37, txt.dificultad[i])
        if (_hov) esquinas(cx + 13 + i * 91, cy + 29, 89, 16)
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    exit
}

// ================= MAPA (partida en marcha) =================
// Punto al que va Mario (azul) o el suyo (amarillo)
if (andando > 0 || entrando)
    draw_sprite_ext(spr_DSM_level, 0, cx + nodos_x[global.sf_nodo], cy + camino_y, 0.5, 0.5, 0, c_white, 1)
else
    draw_sprite_ext(spr_DSM_level_active, 0, cx + mario_x, cy + camino_y, 0.5, 0.5, 0, c_white, 1)
// Siempre el Mario de SMB, sea cual sea el estilo del último nivel: andando, quieto de lado,
// y de frente saludando (spr_DSM_mario_go de la 3.3.3) solo después de darle a "Jugar"
var _anda = (andando > 0 || entrando)
var _spr = _anda ? spr_SMB_mario_small_walk : ((cargando || espera_jugar > 0) ? spr_DSM_mario_go : spr_SMB_mario_small_idle)
draw_sprite(_spr, _anda ? anim : 0, cx + mario_x, cy + camino_y - 30)
// Bocadillo "Jugar"
if (listo && !cargando && espera_jugar < 0)
{
    var _hj = (hover == "jugar")
    draw_sprite_ext(spr_DSM_play, 0, cx + mario_x, cy + camino_y - 26, 0.5, 0.5, 0, _hj ? make_colour_rgb(255, 210, 210) : c_white, 1)
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_color(c_white)
    draw_text(cx + mario_x, cy + camino_y - 37, txt.jugar)
    draw_set_halign(fa_left); draw_set_valign(fa_top)
}
// Arriba: vidas y niveles superados
// Mario de cuerpo entero (sprite quieto del estilo, pequeño) y la "x"
draw_sprite(spr_SMB_mario_small_idle, 0, cx + 21, cy - 3)
draw_sprite_ext(spr_dsm_x, 0, cx + 29, cy + 17, 0.5, 0.5, 0, c_white, 1)
draw_set_font(global.numbers_lives); draw_set_color(c_white)
draw_text_transformed(cx + 41, cy + 14, string_add_zeros(global.lives, 2), 0.5, 0.5, 0)
draw_set_color(c_white); draw_circle(cx + 83, cy + 20, 7, false)
draw_set_color(make_colour_rgb(95, 185, 235)); draw_circle(cx + 83, cy + 20, 5, false)
draw_set_color(c_white)
draw_text_transformed(cx + 94, cy + 14, string(global.sf_superados), 0.5, 0.5, 0)
draw_set_font(global.font_google)
// Salir
var _hs = (hover == "salir")
draw_sprite_ext(spr_DSM_exit, 0, cx + 11, cy + 192, 0.5, 0.5, 0, c_white, _hs ? 1 : 0.85)
draw_set_valign(fa_middle); draw_set_color(col_oscuro)
draw_text(cx + 27, cy + 200, txt.salir)
draw_set_valign(fa_top)
// Buscando nivel: círculo de puntos girando abajo a la derecha
if (cargando || espera_jugar > 0)
{
    draw_set_color(c_white)
    for (var p = 0; p < 8; p++)
    {
        var _a = p * 45 - current_time * 0.3
        draw_set_alpha(0.35 + 0.65 * (p / 7))
        draw_rectangle(cx + 358 + lengthdir_x(7, _a) - 1, cy + 201 + lengthdir_y(7, _a) - 1, cx + 358 + lengthdir_x(7, _a) + 1, cy + 201 + lengthdir_y(7, _a) + 1, false)
    }
    draw_set_alpha(1)
}
if (mensaje != "")
{
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_color(c_white)
    draw_text(cx + 192, cy + 100, mensaje)
    draw_set_halign(fa_left); draw_set_valign(fa_top)
}
