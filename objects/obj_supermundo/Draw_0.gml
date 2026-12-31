/// @description Pantallas de los Supermundos
var cx = vista_x() + global.vdx, cy = vista_y() + global.vdy
var _l = floor(global.vdx), _b = floor(global.vdy), t = current_time / 1000
zonas = []
if (!en_capa && modo == "lista" && !visto) exit   // (mientras llega, lo dibuja obj_sm_paso)
draw_set_font(global.font_google)
draw_set_alpha(1)
draw_set_halign(fa_left); draw_set_valign(fa_top)
draw_set_colour(c_white)
var _nm = "", _tam
switch (modo)
{
case "lista":
    if (!en_capa && (lista_t < 15 || mezcla_t >= 22))   // los planetas llegan desde lejos (InContents) o se van hacia ti (OutContents)
    {
        var _s0 = sm_capa(1, function() { if (primera) sin_ficha = true; else lista_fondo(); lista_dentro(); sin_ficha = false })
        lista_fondo()
        var _k1 = (mezcla_t >= 22) ? 1 + 0.7 * power(clamp((mezcla_t - 22) / 23, 0, 1), 2) : (primera ? 1 : lerp(0.75, 1, 1 - sqr(1 - lista_t / 15)))
        if (primera) { var _l0 = lista, _s1 = sel; lista = []; sel = -1; cargando = true; var _m0 = mensaje; mensaje = ""; lista_dentro(); lista = _l0; sel = _s1; cargando = false; mensaje = _m0; zonas = [] }
        sm_capa_pinta(_s0, _k1, (mezcla_t >= 22) ? clamp((45 - mezcla_t) / 5, 0, 1) : clamp(lista_t / 7, 0, 1), 0)
    }
    else { if (!en_capa) lista_fondo(); lista_dentro() }
    if (en_capa) break
    lista_marco(0)
    break

case "robot":
    // Cielo con nubes que pasan (una pantalla cada 10 segundos)
    draw_rectangle_colour(cx - _l - 1, cy - _b - 1, cx + 385 + _l, cy + 217 + _b, make_colour_rgb(46, 107, 246), make_colour_rgb(46, 107, 246), make_colour_rgb(130, 251, 247), make_colour_rgb(130, 251, 247), false)
    var _nx = (t * 60) mod 600
    for (var _i = -1; _i < 3; _i++) draw_sprite(spr_mb_nubes, 0, cx - _l + _i * 600 - _nx, cy)
    var _fr = floor(t * 60)
    // Cohetes: suben y bajan cada 5 fotogramas; el fuego, cada 10
    var _coh = [31, 352.8], _bo = ((_fr div 5) mod 2) * 0.9
    for (var _i = 0; _i < 2; _i++)
    {
        for (var _k = 0; _k < 3; _k++)
        {
            var _on = (((_fr + (_k == 1 ? 3 : 0)) div 10) mod 2)
            draw_sprite_ext(spr_mb_fuego, _k, cx + _coh[_i], cy + 167 + _bo, 1 + 0.08 * _on, 1 + 0.2 * _on, 0, c_white, 1)
        }
        draw_sprite(spr_mb_cohete, 0, cx + _coh[_i], cy + 122 + _bo)
    }
    // Llaves que dan vueltas a los lados de la cabeza
    var _or = [0, 2, 3, 1], _ol = [0, 1, 3, 2], _ba = ((_fr div 10) mod 2) * 0.6
    draw_sprite(spr_mb_orejas, _or[(_fr div 10) mod 4], cx + 80, cy + 18 + _ba)
    draw_sprite_ext(spr_mb_orejas, _ol[(_fr div 10) mod 4], cx + 304, cy + 18 + _ba, -1, 1, 0, c_white, 1)
    draw_sprite(spr_mb_fondo, 0, cx, cy)
    draw_sprite(spr_mb_cabeza, 0, cx + 192, cy + 18.2 + _ba)
    // Ojos: dos latidos cada 100 fotogramas
    var _o = _fr mod 100, _eo = 1
    if (_o >= 24 && _o < 28) _eo = 1 + 0.3 * sin(pi * (_o - 24) / 4)
    else if (_o >= 28 && _o < 36) _eo = 1 + 0.18 * sin(pi * (_o - 28) / 8)
    draw_sprite_ext(spr_mb_ojo, 0, cx + 102, cy + 18 + _ba, _eo, _eo, 0, c_white, 1)
    draw_sprite_ext(spr_mb_ojo, 0, cx + 282, cy + 18 + _ba, _eo, _eo, 0, c_white, 1)
    draw_set_halign(fa_center); draw_set_valign(fa_middle)
    draw_set_colour(make_colour_rgb(150, 238, 90)); draw_text(cx + 192, cy + 16.4 + _ba, (ro_hueco >= 0) ? txt.mundo + " " + string(ro_hueco + 1) : ((ro_modo == "") ? txt.elige_mundo : ((ro_boca > 0 && ro_modo == "guardar") ? txt.guardando : txt.ranura)))
    draw_set_colour(c_white); draw_text(cx + 192, cy + 39.4, txt.tus_mundos)
    // Al guardar o cargar, la boca (la pantalla) se cierra y se abre
    var _ap = (ro_boca > 0) ? clamp(abs(ro_boca - 20) / 12, 0, 1) : 1
    for (var _i = 0; _i < 6; _i++)
    {
        var _hx = 57 + (_i mod 2) * 136.8, _hy = 131.7 + (56.2 + (_i div 2) * 49 - 131.7) * _ap, _hu = global.sm_guardado.huecos[_i]
        draw_sprite_ext(spr_mb_casilla, 0, cx + _hx, cy + _hy, 1, _ap, 0, c_white, 1)
        if (_ap < 1) continue
        draw_set_colour(make_colour_rgb(50, 50, 67)); draw_text(cx + _hx + 9.6, cy + _hy + 20.2, string(_i + 1))
        if (is_struct(_hu))
        {
            sm_dibuja(_hu.w[0], cx + _hx + 20, cy + _hy + 2, 71.5 / 336, [0, 0], undefined)
            draw_set_colour(make_colour_rgb(50, 50, 67))
            draw_sprite_ext(spr_mw_iconos, 1, cx + _hx + 101, cy + _hy + 14, 0.17, 0.17, 0, make_colour_rgb(50, 50, 67), 1)
            draw_text(cx + _hx + 115, cy + _hy + 12.2, string(array_length(_hu.w)))
            draw_sprite_ext(spr_mw_iconos, 2, cx + _hx + 101, cy + _hy + 31, 0.17, 0.17, 0, make_colour_rgb(50, 50, 67), 1)
            draw_text(cx + _hx + 115, cy + _hy + 29.2, string(sm_cuenta(_hu)))
        }
        if (ro_hueco < 0)
        {
            zona("h" + string(_i), _hx, _hy, 133, 45)
            if (hover == "h" + string(_i)) esquinas(cx + _hx, cy + _hy, 133, 45)
        }
    }
    cartel_publicados(cx + 196, cy + 202, txt.publicados, (global.sm_guardado.pub != "") ? "1/1" : "0/1", (current_time - ro_t) / 1000 * 60)
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    if (ro_hueco >= 0)
    {
        draw_set_alpha(0.6); draw_set_colour(c_black); draw_rectangle(cx - _l - 1, cy + 30, cx + 385 + _l, cy + 217 + _b, false); draw_set_alpha(1)
        zona("nada", -500, -500, 2000, 2000)
        draw_set_colour(make_colour_rgb(186, 186, 198)); px_roundrect(cx + 72, cy + 48, cx + 312, cy + 190, 6, 6, false)
        var _hu = global.sm_guardado.huecos[ro_hueco]
        draw_sprite(spr_button_close, 0, cx + 294, cy + 52)
        zona("cerrar", 292, 50, 18, 18)
        if (is_struct(_hu))
        {
            sm_dibuja(_hu.w[0], cx + 108, cy + 56, 0.5, [0, 0], undefined)
            boton("jugar", 80, 160, 40, 22, txt.jugar, col_ama, col_osc)
            boton("cargar", 124, 160, 42, 22, txt.cargar, c_white, col_osc)
            boton("guardar", 170, 160, 44, 22, txt.guardar, c_white, col_osc)
            boton("publicar", 218, 160, 46, 22, txt.publicar, c_white, col_osc)
            boton("borrar", 268, 160, 38, 22, txt.borrar, make_colour_rgb(224, 80, 70), c_white)
        }
        else
        {
            draw_set_colour(make_colour_rgb(50, 50, 67)); draw_set_halign(fa_center); draw_text(cx + 192, cy + 100, txt.vacia); draw_set_halign(fa_left)
            boton("guardar", 157, 160, 70, 22, txt.guardar, col_ama, col_osc)
        }
    }
    break

case "editor":
    editor_dibuja()
    break

case "titulo":
    var _w = global.sm_dat.w[0]
    draw_rectangle_colour(cx - _l - 1, cy - _b - 1, cx + 385 + _l, cy + 217 + _b, make_colour_rgb(16, 18, 74), make_colour_rgb(16, 18, 74), make_colour_rgb(62, 24, 110), make_colour_rgb(62, 24, 110), false)
    for (var _i = 0; _i < 60; _i++) { draw_set_alpha(0.45 + 0.45 * sin(t * 2 + _i)); draw_point(cx + estrellas[_i][0], cy + estrellas[_i][1]) }
    draw_set_alpha(1)
    draw_sprite_ext(spr_mw_planeta, _w.t, cx + 192, cy + 100 + sin(t) * 2, 0.9, 0.9, 0, c_white, 1)
    titulo(cx + 192, cy + 40, global.sm_autor, 0.36)
    draw_set_valign(fa_middle); draw_set_colour(c_white)
    draw_sprite_ext(spr_mw_iconos, 1, cx + 128, cy + 160, 0.2, 0.2, 0, c_white, 1); draw_text(cx + 137, cy + 160, string(array_length(global.sm_dat.w)))
    draw_sprite_ext(spr_mw_iconos, 2, cx + 168, cy + 160, 0.2, 0.2, 0, c_white, 1); draw_text(cx + 177, cy + 160, string(sm_cuenta(global.sm_dat)))
    draw_sprite_ext(sprite_j(), 0, cx + 208, cy + 173, 0.7, 0.7, 0, c_white, 1); draw_text(cx + 218, cy + 160, "x" + string(global.sm_dat.vidas))
    if (global.sm_origen == "net")
    {
        draw_sprite_ext(spr_mw_iconos, 0, cx + 250, cy + 160, 0.2, 0.2, 0, sm_gusta ? c_white : make_colour_rgb(140, 140, 160), 1); draw_text(cx + 259, cy + 160, string(sm_likes))
        zona("gusta", 241, 151, 34, 18)
        if (hover == "gusta") esquinas(cx + 241, cy + 151, 34, 18)
    }
    draw_set_valign(fa_top)
    if (is_struct(sm_leer_partida(global.sm_cod, global.sm_dat)) && global.sm_origen != "editor") { boton("continuar", 98, 176, 90, 24, txt.continuar, col_ama, col_osc); boton("nueva", 196, 176, 90, 24, txt.nueva, col_ama, col_osc) }
    else boton("nueva", 147, 176, 90, 24, txt.jugar, col_ama, col_osc)
    break

case "mapa":
    if (current_time - pase_t < 417) { editor_dibuja(); zonas = []; break }   // creciendo desde el editor
    var _p = global.sm_prog, _w = global.sm_dat.w[_p.w]
    mapa_pinta(cx, cy, _l, _b)
    var _c = _w.c[_p.pos], _px = cx + MX + (jx + 0.5) * 40, _py = cy + MY + (jy + 0.5) * 40, _an = (array_length(cola) > 0)
    if (muestra <= 0 && !_an && tubo_t < 0 && salto_t < 0 && espera_jugar <= 0 && !cargando)
    {
        var _et = ""
        if (sm_nivel(_c)) { if (is_struct(_w.n[_p.pos])) _et = txt.jugar }
        else if (_c == "P") _et = txt.entrar
        else if (string_pos(_c, "KLM") > 0 && !est.hecho[_p.pos]) _et = txt.jugar   // (en SMM2 también pone «Jugar»)
        if (_et != "")
        {
            bocadillo(_px, _py - jug_alza(), _et, "usa")
            if (sm_nivel(_c) && is_struct(_w.n[_p.pos]))
            {
                draw_set_alpha(0.6); draw_set_colour(c_black); px_roundrect(cx + 72, cy + 194 + _b, cx + 312, cy + 211 + _b, 5, 5, false); draw_set_alpha(1)
                draw_set_colour(c_white); draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_text(cx + 192, cy + 202.5 + _b + texto_dy(), _w.n[_p.pos].n); draw_set_halign(fa_left); draw_set_valign(fa_top)
            }
        }
    }
    if (global.sm_origen == "editor")   // la claqueta de volver a crear
    {
        var _jx = cx + 4 - _l, _jy = cy + 186 + _b
        claqueta(_jx, _jy, (map_jt > 0) ? current_time - map_jt : 99999)
        zona("salir", 4 - _l, 181 + _b, 42, 34)
        if (hover == "salir") esquinas(_jx, _jy, 41, 28)
    }
    else boton("salir", 8 - _l, 192 + _b, 46, 18, txt.salir, c_white, col_osc)
    if (muestra > 0)
    {
        draw_set_alpha(min(1, muestra / 20)); draw_set_colour(c_black); draw_rectangle(cx - _l - 1, cy - _b - 1, cx + 385 + _l, cy + 217 + _b, false)
        draw_set_colour(c_white); draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_text_transformed(cx + 192, cy + 92, txt.mundo + " " + string(_p.w + 1), 2, 2, 0)
        draw_sprite_ext(sprite_j(), 0, cx + 180, cy + 126, 1, 1, 0, c_white, draw_get_alpha()); draw_text(cx + 204, cy + 120, "x " + string(_p.vidas))
        draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_alpha(1)
    }
    break

case "casa":
    mapa_pinta(cx, cy, _l, _b)
    if (is_struct(mg.s))
    {
        if (mg_n == 1 && mg.golpe > 0 && (mg.inf mod 8) != 0)   // cada hinchón lo mueve un poco
        {
            lym_cambia(mg.s, "N_Balloon_00", 3, 1 + 0.05 * sin(pi * mg.golpe / 6))
            lym_cambia(mg.s, "N_Balloon_00", 4, 1 - 0.05 * sin(pi * mg.golpe / 6))
        }
        else if (mg_n == 1) { variable_struct_remove(mg.s.ov, "N_Balloon_00:3"); variable_struct_remove(mg.s.ov, "N_Balloon_00:4") }
        lym_dibuja(mg.s, cx + 192, cy + 108, 0.3, 1, "")
        lym_guia(mg.s, cx + 192, cy + 108, 0.3)
    }
    break

case "fin":
    draw_rectangle_colour(cx - _l - 1, cy - _b - 1, cx + 385 + _l, cy + 217 + _b, make_colour_rgb(70, 170, 250), make_colour_rgb(70, 170, 250), make_colour_rgb(200, 240, 255), make_colour_rgb(200, 240, 255), false)
    draw_set_colour(make_colour_rgb(88, 190, 70)); draw_rectangle(cx - _l - 1, cy + 176, cx + 385 + _l, cy + 217 + _b, false)
    var _fz = floor(t * 3)
    draw_sprite_ext(spr_mw_fin_peach, _fz mod 3, cx + 222, cy + 184, 0.4, 0.4, 0, c_white, 1)
    draw_sprite_ext(spr_mw_fin_pj, global.jugador * 2 + (_fz mod 2), cx + 164, cy + 184, 0.45, 0.45, 0, c_white, 1)
    titulo(cx + 192, cy + 44, global.sm_autor, 0.36)
    draw_set_halign(fa_center); draw_set_colour(col_osc); draw_text_transformed(cx + 192, cy + 66, txt.completado, 1.5, 1.5, 0); draw_set_halign(fa_left)
    break
}
// Volver y menú (en las pantallas de Niveles Mundiales)
if (en_capa) exit
if (modo == "lista" || modo == "titulo")
{
    draw_sprite(spr_nm_volver, 0, cx + 4 - _l, cy + 190 + _b)
    zona("volver", 4 - _l, 190 + _b, 23, 23)
    if (hover == "volver") esquinas(cx + 4 - _l, cy + 190 + _b, 23, 23)
}
if ((modo == "lista" || modo == "robot") && ed_elige < 0 && (ro_hueco < 0 || modo != "robot"))
{
    draw_sprite(spr_menu, 0, cx + 360 + _l, cy + 4 - _b)
    zona("menu", 360 + _l, 4 - _b, 21, 22)
    if (hover == "menu") esquinas(cx + 360 + _l, cy + 4 - _b, 21, 22)
}
if (_nm != "")   // nombre de lo que hay bajo el ratón
{
    var _an2 = string_width(_nm) + 10
    draw_set_alpha(0.75); draw_set_colour(c_black); px_roundrect(cx + 192 - _an2 / 2, cy + 199 + _b, cx + 192 + _an2 / 2, cy + 213 + _b, 4, 4, false); draw_set_alpha(1)
    draw_set_colour(c_white); draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_text(cx + 192, cy + 206 + _b, _nm)
}
if (cargando)
{
    // Bola de carga
    for (var _i = 0; _i < 8; _i++)
    {
        draw_set_alpha(((_i + floor(t * 10)) mod 8) / 8 + 0.12); draw_set_colour(make_colour_rgb(230, 40, 40))
        px_elipse(cx + 364 + _l + 8 * dcos(-_i * 45) - 2, cy + 170 + 8 * dsin(-_i * 45) - 2, cx + 364 + _l + 8 * dcos(-_i * 45) + 2, cy + 170 + 8 * dsin(-_i * 45) + 2, false)
    }
    draw_set_alpha(1)
}
draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white); draw_set_alpha(1)
