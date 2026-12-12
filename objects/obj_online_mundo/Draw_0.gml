var cx = camera_get_view_x(view_get_camera(0))
var cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx, my = mouse_y - cy
var t = current_time / 1000
draw_set_font(global.font_google)
draw_set_halign(fa_left); draw_set_valign(fa_top)

// El Desafío de Mario Sin Fin (obj_sinfin) dibuja su propia pantalla
if (pantalla == "sinfin")
    exit

// ================= MENÚ DE NIVELES MUNDIALES =================
if (pantalla == "hub")
{
    // Degradado azul noche → azul verdoso, con dos ondas más claras y estrellas (como el original)
    var c_arriba = make_colour_rgb(0, 25, 58), c_abajo = make_colour_rgb(16, 92, 128)
    draw_rectangle_colour(cx, cy, cx + 384, cy + 216, c_arriba, c_arriba, c_abajo, c_abajo, false)
    var ondas = [[70, 28, 0.010, 0.0, 0.18], [150, 22, 0.014, 2.0, 0.14]]
    for (var o = 0; o < 2; o++)
    {
        draw_set_alpha(ondas[o][4]); draw_set_colour(make_colour_rgb(70, 150, 190))
        draw_primitive_begin(pr_trianglestrip)
        for (var wx = 0; wx <= 384; wx += 8)
        {
            // Las ondas avanzan hacia la izquierda con el tiempo
            draw_vertex(cx + wx, cy + ondas[o][0] + sin((wx + t * 25 * (o + 1)) * ondas[o][2] + ondas[o][3]) * ondas[o][1])
            draw_vertex(cx + wx, cy + 216)
        }
        draw_primitive_end()
    }
    draw_set_alpha(1)
    for (var s = 0; s < 36; s++)
    {
        // Estrellas desplazándose hacia la izquierda (las lejanas más despacio)
        var vel = ((s mod 3) + 1) * 6
        var sx = ((s * 97 + 13 - t * vel) mod 384 + 384) mod 384, sy = (s * 61 + 7) mod 210
        draw_set_colour(((s mod 3) == 0) ? make_colour_rgb(255, 230, 120) : make_colour_rgb(90, 150, 200))
        draw_rectangle(cx + sx, cy + sy, cx + sx + ((s mod 5) == 0), cy + sy + ((s mod 5) == 0), false)
    }
    draw_sprite(spr_nm_planet_3, 0, cx + 110, cy + 27)
    draw_sprite(spr_nm_planet_2, 0, cx + 275, cy + 71)
    draw_sprite(spr_nm_planet_1, 0, cx + 14, cy + 106)
    draw_sprite_ext(spr_nm_robot, 0, cx + 288, cy + 24 + sin(t * 2.5) * 3, 1, 1, 360 - ((t * 80) mod 360), c_white, 1)   // gira sin parar hacia la izquierda
    draw_sprite(spr_menu, 0, cx + 361, cy + 4)
    if (dentro(mx, my, 361, 4, 21, 22) && !popup_id && !instance_exists(obj_edit_menu)) esquinas(cx + 361, cy + 4, 21, 22)

    var bx = [54, 191, 54, 191], by = [49, 49, 148, 148]   // medidas sobre 3.5.1
    var lab = [txt.explorar, txt.clasificaciones, mj.titulo, txt.sinfin]
    for (var i = 0; i < 4; i++)
    {
        var col = c_white
        var hov = (dentro(mx, my, bx[i], by[i], 128, 38) && !instance_exists(obj_edit_menu))
        draw_sprite_ext(spr_nm_buttons_big, i, cx + bx[i], cy + by[i], 0.5, 0.5, 0, col, 1)
        if (hov) esquinas(cx + bx[i], cy + by[i], 128, 38)
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_set_color(c_white)
        draw_text(cx + bx[i] + 64, cy + by[i] + 28, lab[i])
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    draw_sprite(spr_nm_title, clamp(global.idioma, 0, 5), cx + 118, cy + 108)
    draw_set_color(c_white)
    exit
}

// ================= MULTIJUGADOR LOCAL: SALA =================
if (pantalla == "mj_local")
{
    var _nj = mj_jugadores()
    mj_cabecera(cx, cy, mx, my, mj.local_b, true, mj_cabezas())
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
    draw_text(cx + 192, cy + 37, (_nj == 0) ? ((obj_persistent.modo_android == 1) ? mj_txt.conecta_pan : mj_txt.conecta) : mj_txt.elige)
    for (var k = 0; k < 4; k++)
    {
        var _s = mj_slots[k], _on = (_s.pad >= 0), _pj = _s.pj
        var x0 = cx + 7 + k * 94, y0 = cy + 48
        // Tarjeta: arriba blanca, abajo del color del personaje (gris si no hay mando)
        draw_set_colour(_on ? mj_cols[_pj] : make_colour_rgb(175, 175, 175))
        mj_caja(x0, y0, x0 + 87, y0 + 131, 2)
        draw_set_colour(c_white)
        mj_caja(x0, y0, x0 + 87, y0 + 90, 2)
        draw_set_colour(_on ? mj_cols[_pj] : make_colour_rgb(175, 175, 175))
        mj_px(x0, y0 + 88, x0 + 87, y0 + 92)
        if (_on)
        {
            // Cara grande difuminada en la parte de color y nombre del personaje
            draw_sprite_ext(spr_nm_player, _pj, x0 + 2, y0 + 91, 2, 2, 0, mj_cols_osc[_pj], 0.35)
            draw_set_halign(fa_right); draw_set_valign(fa_bottom); draw_set_colour(mj_cols_osc[_pj])
            draw_text(x0 + 85, y0 + 128, mj_nombres_pj[_pj])
            // Con qué juega: teclado o mando
            draw_set_halign(fa_center); draw_set_valign(fa_top); draw_set_colour(make_colour_rgb(150, 150, 150))
            draw_text(x0 + 44, y0 + 2, (_s.pad == MJ_TECLADO) ? ((obj_persistent.modo_android == 1) ? mj_txt.pantalla : mj_txt.teclado) : mj_txt.mando)
            // El personaje elegido, grande, con flechas a los lados para cambiarlo
            var _big = [spr_SMB_mario_big_idle, spr_SMB_luigi_big_idle, spr_SMB_toad_big_idle, spr_SMB_toadette_big_idle][_pj]
            draw_sprite_ext(_big, 0, x0 + 44, y0 + 18, 2, 2, 0, c_white, 1)
            draw_set_colour(make_colour_rgb(190, 190, 190))
            for (var r = 0; r < 4; r++)
            {
                mj_px(x0 + 7 + r, y0 + 48 - r, x0 + 7 + r, y0 + 48 + r)
                mj_px(x0 + 80 - r, y0 + 48 - r, x0 + 80 - r, y0 + 48 + r)
            }
        }
        else
        {
            draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(make_colour_rgb(140, 140, 140))
            // "Esperando mando o teclado" mientras nadie use el teclado; puntos animados . .. ...
            var _tec_libre = true
            for (var q = 0; q < 4; q++) if (mj_slots[q].pad == MJ_TECLADO) _tec_libre = false
            // "o teclado" solo en el hueco al que iría el teclado (el primero libre)
            var _primero = -1
            for (var q = 3; q >= 0; q--) if (mj_slots[q].pad < 0) _primero = q
            if (_primero != k) _tec_libre = false
            var _txt = _tec_libre ? ((obj_persistent.modo_android == 1) ? mj_txt.esperando_pan : mj_txt.esperando_tec) : mj_txt.esperando
            // Se reparte en líneas contando ya los tres puntos, y los puntos se van mostrando sin
            // mover el texto: la última línea se alinea como si siempre tuviera "..."
            var _pal = string_split(_txt, " "), _lin = [], _act = ""
            for (var q = 0; q < array_length(_pal); q++)
            {
                var _prueba = (_act == "") ? _pal[q] : _act + " " + _pal[q]
                var _fin = (q == array_length(_pal) - 1) ? "..." : ""
                if (_act != "" && string_width(_prueba + _fin) > 80) { array_push(_lin, _act); _act = _pal[q] }
                else _act = _prueba
            }
            array_push(_lin, _act)
            var _nl = array_length(_lin), _y1 = y0 + 43 - (_nl - 1) * 6
            for (var q = 0; q < _nl - 1; q++) draw_text(x0 + 44, _y1 + q * 12, _lin[q])
            var _ult = _lin[_nl - 1], _lx = x0 + 44 - string_width(_ult + "...") div 2
            draw_set_halign(fa_left)
            draw_text(_lx, _y1 + (_nl - 1) * 12, _ult + string_copy("...", 1, 1 + (current_time div 400) mod 3))
        }
        // Etiqueta blanca con el número de jugador
        draw_set_colour(c_white)
        mj_caja(x0 + 4, y0 + 94, x0 + 83, y0 + 105, 2)
        if (_on) draw_sprite_ext(spr_nm_player, _pj, x0 + 6, y0 + 95, 0.5, 0.5, 0, c_white, 1)
        draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(col_oscuro)
        draw_text(x0 + 46, y0 + 98, mj_txt.jugador + " " + string(k + 1))
    }
    draw_sprite(spr_back_button_white, 0, cx + 5, cy + 186)
    if (_nj >= 2)
    {
        var _hs = dentro(mx, my, mj_start_x, mj_start_y, 44, 16) && !instance_exists(obj_edit_menu)
        mj_boton_jugar(cx + mj_start_x, cy + mj_start_y, _hs)
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
    exit
}

// ================= MULTIJUGADOR LOCAL: ELEGIR NIVEL =================
if (pantalla == "mj_niveles")
{
    // Fondo naranja con los dibujitos de Clasificaciones, moviéndose en diagonal como allí
    draw_set_colour(mj_naranja)
    draw_rectangle(cx, cy, cx + 384, cy + 216, false)
    var dlx = 32 - ((current_time / 35) mod 32), dly = 48 - ((current_time / 35) mod 48)
    for (var bxx = -32; bxx < 416; bxx += 32)
        for (var byy = -48; byy < 264; byy += 48)
            draw_sprite_ext(bg_leaderboards, 0, cx + bxx + dlx, cy + byy + dly, 1, 1, 0, c_white, 0.5)
    // Lista de niveles (por debajo de la cabecera y las pestañas)
    var _lista = mj_lista()
    if (array_length(mj_hov_n) != array_length(_lista)) mj_hov_n = array_create(array_length(_lista), 0)
    for (var i = 0; i < array_length(_lista); i++)
    {
        var x0 = cx + card_x, y0 = cy + 56 + i * card_paso - mj_scroll
        var _hc = dentro(mx, my, card_x, y0 - cy, 252, 51) && my > 50 && my < 186 && !instance_exists(obj_edit_menu)
        mj_hov_n[i] = lerp(mj_hov_n[i], _hc ? 1 : 0, 0.25)
        if (y0 > cy + 190 || y0 + 51 < cy + 50) continue
        // Sombra y tarjeta (se ensancha al pasar el ratón, como en Explorar)
        draw_set_alpha(0.25); draw_set_colour(c_black)
        draw_roundrect_ext(x0 + 2, y0 + 3, x0 + 254, y0 + 53, 6, 6, false)
        draw_set_alpha(1)
        draw_sprite_ext(spr_nm_card, 0, x0 + 126, y0, 1 + 0.03 * mj_hov_n[i], 1, 0, c_white, 1)
        draw_set_valign(fa_middle); draw_set_colour(col_oscuro)
        if (mj_tab == 0)
        {
            var n = _lista[i]
            draw_sprite(spr_carteles_small, clamp(n.style, 0, 4), x0 + 2, y0 + 1)
            draw_text(x0 + 31, y0 + 6, recortar(n.name, 190))
            draw_sprite(spr_nm_card_image, online_theme_imagen(n.theme), x0 + 2, y0 + 13)
            draw_sprite(spr_nm_icons, 0, x0 + 81, y0 + 18)
            draw_text(x0 + 95, y0 + 21, string(variable_struct_exists(n, "likes") ? n.likes : 0))
            draw_sprite(spr_nm_icons, 1, x0 + 117, y0 + 18)
            draw_text(x0 + 131, y0 + 21, string(n.plays))
            draw_sprite(spr_nm_icons, 3, x0 + 83, y0 + 37)
            draw_text(x0 + 95, y0 + 39, nombre_etiqueta(n.tag1))
            draw_set_halign(fa_right)
            draw_text(x0 + 245, y0 + 39, n.author)
            draw_set_halign(fa_left)
        }
        else
        {
            // Nivel del Guardabot: nombre arriba, imagen genérica y etiqueta "Guardabot"
            var _nom = _lista[i]
            if (string_pos(".swe", _nom) == string_length(_nom) - 3) _nom = string_copy(_nom, 1, string_length(_nom) - 4)
            draw_text(x0 + 6, y0 + 6, recortar(_nom, 236))
            draw_sprite(spr_nm_card_image, 0, x0 + 2, y0 + 13)
            draw_set_colour(make_colour_rgb(88, 86, 132))
            mj_caja(x0 + 81, y0 + 16, x0 + 81 + string_width(mj_txt.guardabot) + 9, y0 + 27, 2)
            draw_set_colour(c_white)
            draw_text(x0 + 86, y0 + 22, mj_txt.guardabot)
            draw_set_colour(col_oscuro)
            draw_text(x0 + 81, y0 + 39, mj_txt.nivel_guardado)
        }
        draw_set_valign(fa_top)
        if (_hc) esquinas(x0 - 4, y0, 260, 51)
    }
    var _tot = array_length(_lista) * card_paso
    if (_tot > 132) barra(cx, cy, mj_scroll / max(1, _tot - 132), make_colour_rgb(255, 190, 90), make_colour_rgb(150, 60, 10))
    var _av = (mj_tab == 0) ? (mj_cargando ? txt.cargando : ((mj_msg != "") ? mj_msg : ((array_length(mj_mundo) == 0) ? txt.vacio : ""))) : ((array_length(mj_locales) == 0) ? mj_txt.sin_locales : "")
    if (mj_tab == 0 && mj_cargando)
        draw_sprite_ext(spr_load_image, 1, cx + 193, cy + 110, 1, 1, -current_time * 0.36, c_white, 1)
    if (_av != "")
    {
        draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
        draw_text(cx + 193, cy + (mj_cargando ? 129 : 112), _av)
    }

    // Jugadores a la izquierda: su color, su cabeza y J1..J4
    var _fy = 0
    for (var k = 0; k < 4; k++)
    {
        if (mj_slots[k].pad < 0) continue
        var _pj = mj_slots[k].pj, _jy = cy + 58 + _fy * 28
        draw_set_colour(mj_cols_osc[_pj])
        mj_caja(cx + 5, _jy + 1, cx + 57, _jy + 24, 2)
        draw_set_colour(mj_cols[_pj])
        mj_caja(cx + 4, _jy, cx + 56, _jy + 22, 2)
        draw_sprite(spr_nm_player, _pj, cx + 6, _jy + 1)
        draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
        draw_text(cx + 41, _jy + 9, "J" + string(k + 1))
        _fy++
    }

    // Barra de abajo semitransparente: se ven las tarjetas que pasan por detrás
    draw_set_colour(mj_marron)
    draw_set_alpha(0.6)
    draw_rectangle(cx, cy + 188, cx + 384, cy + 216, false)
    draw_set_alpha(1)
    draw_sprite(spr_back_button_white, 0, cx + 5, cy + 190)
    // Buscador
    draw_sprite(spr_sid_inputs, 0, cx + 34, cy + 193)
    draw_set_halign(fa_left); draw_set_valign(fa_middle)
    var _cur = (foco == "mj_busca" && (current_time div 500) mod 2 == 0) ? "|" : ""
    if (mj_busca == "" && foco != "mj_busca")
    {
        draw_set_colour(make_colour_rgb(150, 150, 150))
        draw_text(cx + 38, cy + 201, mj_txt.buscar)
    }
    else
    {
        draw_set_colour(c_black)
        draw_text(cx + 38, cy + 201, recortar(mj_busca, 132) + _cur)
    }
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
    draw_text(cx + 282, cy + 201, (obj_persistent.modo_android == 1) ? mj_txt.ayuda_nivel_pan : mj_txt.ayuda_nivel)

    // Cabecera y pestañas encima de la lista: franja marrón con la pestaña elegida unida al fondo
    mj_cabecera(cx, cy, mx, my, mj_txt.niveles_t, false, mj_cabezas())
    draw_set_colour(mj_marron)
    draw_rectangle(cx, cy + 28, cx + 384, cy + 49, false)
    var _tl = [mj_txt.mundiales, mj_txt.guardabot]
    for (var t = 0; t < 2; t++)
    {
        var _tx = cx + 72 + t * 124, _act = (mj_tab == t)
        var _ht = (!_act && dentro(mx, my, 72 + t * 124, 31, 118, 18) && !instance_exists(obj_edit_menu))
        draw_set_colour(_act ? mj_naranja : (_ht ? make_colour_rgb(150, 70, 30) : make_colour_rgb(120, 50, 22)))
        mj_px(_tx + 2, cy + 31, _tx + 115, cy + 31)
        mj_px(_tx + 1, cy + 32, _tx + 116, cy + 32)
        mj_px(_tx, cy + 33, _tx + 117, cy + (_act ? 50 : 48))
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_set_colour(_act ? c_white : make_colour_rgb(235, 190, 150))
        draw_text(_tx + 59, cy + 38, _tl[t])
    }
    if (current_time < mj_aviso_t)
    {
        draw_set_alpha(0.85); draw_set_colour(c_black)
        draw_roundrect_ext(cx + 132, cy + 160, cx + 252, cy + 180, 6, 6, false)
        draw_set_alpha(1); draw_set_colour(c_white)
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_text(cx + 192, cy + 170, txt.pronto)
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
    exit
}

// ================= MULTIJUGADOR EN RED =================
if (pantalla == "red_buscar")
{
    mj_cabecera(cx, cy, mx, my, rt.buscar_t)
    var _l = is_array(global.mp_lista) ? global.mp_lista : []
    var _pts = string_copy("...", 1, 1 + (current_time div 400) mod 3)
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
    if (web_mp_estado() != 2) draw_text(cx + 124, cy + 110, rt.conectando + _pts)
    else if (array_length(_l) == 0) draw_text(cx + 124, cy + 110, rt.sin_salas)
    for (var i = 0; i < min(6, array_length(_l)); i++)
    {
        var _e = _l[i], x0 = cx + 14, y0 = cy + 50 + i * 23
        draw_set_colour(c_white)
        mj_caja(x0, y0, x0 + 220, y0 + 20, 2)
        draw_set_valign(fa_middle); draw_set_halign(fa_left); draw_set_colour(col_oscuro)
        draw_text(x0 + 6, y0 + 10, _e.codigo)
        draw_text(x0 + 44, y0 + 10, recortar(_e.host, 84))
        draw_set_colour(mj_naranja)
        draw_text(x0 + 134, y0 + 10, red_modo_txt(_e.modo))
        draw_set_halign(fa_right); draw_set_colour(col_oscuro)
        draw_text(x0 + 215, y0 + 10, string(_e.n) + "/" + string(_e.max))
        if (dentro(mx, my, 14, 50 + i * 23, 220, 20) && !instance_exists(obj_edit_menu)) esquinas(x0, y0, 220, 20)
    }
    // Unirse por código
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
    draw_text(cx + 307, cy + 80, rt.codigo)
    draw_sprite(spr_sid_inputs, 0, cx + 234, cy + 92)
    draw_set_halign(fa_left)
    var _cur = (foco == "red_codigo" && (current_time div 500) mod 2 == 0) ? "|" : ""
    if (red_codigo == "" && foco != "red_codigo") { draw_set_colour(make_colour_rgb(150, 150, 150)); draw_text(cx + 238, cy + 100, "ABCD") }
    else { draw_set_colour(c_black); draw_text(cx + 238, cy + 100, red_codigo + _cur) }
    draw_sprite(spr_bt_parent, 0, cx + 251, cy + 118)
    draw_set_halign(fa_center); draw_set_colour(col_oscuro)
    draw_text(cx + 307, cy + 129, rt.unirse)
    if (dentro(mx, my, 251, 118, 112, 22) && !instance_exists(obj_edit_menu)) esquinas(cx + 251, cy + 118, 112, 22)
    draw_sprite(spr_back_button_white, 0, cx + 5, cy + 185)
    draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
    exit
}
// Partida rápida: buscando jugadores (fondo naranja, círculo que gira con el personaje corriendo)
if (pantalla == "red_busca")
{
    var _s = global.mp_sala
    var _pts = string_copy("...", 1, 1 + (current_time div 400) mod 3)
    mj_cabecera(cx, cy, mx, my, mj.red_titulo)
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
    var _n = 0
    if (!is_undefined(_s)) for (var k = 0; k < array_length(_s.jugadores); k++) if (is_struct(_s.jugadores[k])) _n++
    if (red_cargando || (!is_undefined(_s) && _s.estado != "espera"))
        texto_puntos(cx + 192, cy + 62, rt.encontrados)
    else
    {
        draw_text(cx + 192, cy + 52, (red_busca_modo == "comp") ? rt.busca_comp : rt.busca_coop)
        texto_puntos(cx + 192, cy + 68, rt.espera)
    }
    // Círculo: un arco de 3/4 que gira; el personaje corre en la punta
    var _ox = cx + 192, _oy = cy + 125, _r = 18, _a0 = -(current_time * 0.3) mod 360
    draw_set_colour(c_white)
    for (var a = 0; a < 270; a += 10)
    {
        var _a1 = _a0 + a, _a2 = _a0 + a + 10
        draw_line_width(_ox + lengthdir_x(_r, _a1), _oy + lengthdir_y(_r, _a1), _ox + lengthdir_x(_r, _a2), _oy + lengthdir_y(_r, _a2), 2)
    }
    var _pj = clamp(global.jugador, 0, 3)
    var _spr = [spr_SMB_mario_small_walk, spr_SMB_luigi_small_walk, spr_SMB_toad_small_walk, spr_SMB_toadette_small_walk][_pj]
    // Corre por encima del aro en la punta que va delante (el sprite tiene el origen arriba y mide 32)
    var _ap = _a0, _px = _ox + lengthdir_x(_r + 1, _ap), _py = _oy + lengthdir_y(_r + 1, _ap)
    draw_sprite_ext(_spr, (current_time div 80) mod max(1, sprite_get_number(_spr)), _px + lengthdir_x(29, _ap), _py + lengthdir_y(29, _ap), 1, 1, _ap - 90, c_white, 1)
    // Sala llena: cuenta atrás de 5 segundos dentro del aro
    if (red_cuenta_t > 0 && !red_cargando)
    {
        draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
        draw_text_transformed(_ox, _oy, string(max(1, 5 - (current_time - red_cuenta_t) div 1000)), 2, 2, 0)
    }
    // Con 2 o 3 jugadores, 5 segundos sin cambios: botón "Jugar" encima de 2/4
    if (!red_cargando && !is_undefined(_s) && _s.estado == "espera" && _n >= 2 && _n < 4 && current_time >= red_busca_t + 5000)
        mj_boton_jugar(cx + RED_JUGAR_X, cy + RED_JUGAR_Y, dentro(mx, my, RED_JUGAR_X, RED_JUGAR_Y, 44, 16) && !instance_exists(obj_edit_menu))
    draw_set_halign(fa_center); draw_set_valign(fa_middle)
    // Calidad de la conexión: barras de señal y aviso si va lenta
    var _ping = web_mp_ping()
    var _barras = (_ping <= 0) ? 4 : ((_ping < 90) ? 4 : ((_ping < 160) ? 3 : ((_ping < 260) ? 2 : 1)))
    for (var b = 0; b < 4; b++)
    {
        draw_set_alpha((b < _barras) ? 1 : 0.35)
        draw_set_colour(c_white)
        draw_rectangle(cx + 318 + b * 4, cy + 207 - (b + 1) * 3, cx + 320 + b * 4, cy + 207, false)
    }
    draw_set_alpha(1)
    if (_barras <= 2)
    {
        draw_set_alpha(0.25); draw_set_colour(c_black)
        draw_roundrect_ext(cx + 112, cy + 180, cx + 312, cy + 208, 6, 6, false)
        draw_triangle(cx + 312, cy + 199, cx + 312, cy + 206, cx + 317, cy + 207, false)
        draw_set_alpha(1); draw_set_colour(c_white)
        draw_text_transformed(cx + 212, cy + 194, rt.lenta, 0.6, 0.6, 0)
    }
    // Jugadores en la sala
    draw_set_colour(make_colour_rgb(40, 22, 0))
    draw_roundrect_ext(cx + 338, cy + 189, cx + 380, cy + 209, 6, 6, false)
    draw_set_colour(c_white)
    draw_text(cx + 359, cy + 199, string(max(1, _n)) + "/4")
    draw_sprite(spr_back_button_white, 0, cx + 5, cy + 185)
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    exit
}
// Multijugador en red: presentación de los jugadores que participan (5 s, con el diseño del local)
if (pantalla == "red_presenta")
{
    mj_cabecera(cx, cy, mx, my, mj.red_titulo)
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
    draw_text(cx + 192, cy + 37, is_struct(sel) ? sel.name : "")
    var _yo = (!is_undefined(global.mp_sala) && variable_struct_exists(global.mp_sala, "yo")) ? global.mp_sala.yo : -1
    for (var k = 0; k < 4; k++)
    {
        var _j = (k < array_length(red_presenta_jug)) ? red_presenta_jug[k] : undefined
        var _on = is_struct(_j), _pj = _on ? clamp(_j.pj, 0, 3) : 0
        var x0 = cx + 7 + k * 94, y0 = cy + 48
        draw_set_colour(_on ? mj_cols[_pj] : make_colour_rgb(175, 175, 175))
        mj_caja(x0, y0, x0 + 87, y0 + 131, 2)
        draw_set_colour(c_white)
        mj_caja(x0, y0, x0 + 87, y0 + 90, 2)
        draw_set_colour(_on ? mj_cols[_pj] : make_colour_rgb(175, 175, 175))
        mj_px(x0, y0 + 88, x0 + 87, y0 + 92)
        if (_on) draw_sprite_ext(spr_nm_player, _pj, x0 + 2, y0 + 91, 2, 2, 0, mj_cols_osc[_pj], 0.35)
        draw_set_colour(c_white)
        mj_caja(x0 + 4, y0 + 94, x0 + 83, y0 + 105, 2)
        if (!_on) continue
        draw_set_halign(fa_right); draw_set_valign(fa_bottom); draw_set_colour(mj_cols_osc[_pj])
        draw_text(x0 + 85, y0 + 128, mj_nombres_pj[_pj])
        if (k == _yo)
        {
            draw_set_halign(fa_center); draw_set_valign(fa_top); draw_set_colour(make_colour_rgb(150, 150, 150))
            draw_text(x0 + 44, y0 + 2, rt.tu)
        }
        // El personaje corriendo
        var _corre = [spr_SMB_mario_big_walk, spr_SMB_luigi_big_walk, spr_SMB_toad_big_walk, spr_SMB_toadette_big_walk][_pj]
        draw_sprite_ext(_corre, (current_time div 60) mod max(1, sprite_get_number(_corre)), x0 + 44, y0 + 18, 2, 2, 0, c_white, 1)
        draw_sprite_ext(spr_nm_player, _pj, x0 + 6, y0 + 95, 0.5, 0.5, 0, c_white, 1)
        draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(col_oscuro)
        draw_text(x0 + 46, y0 + 98, string_copy(_j.nombre, 1, 12))
    }
    // Si el nivel tarda más que la presentación
    if (current_time >= red_presenta_t + RED_PRESENTA_MS)
    {
        draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
        texto_puntos(cx + 192, cy + 196, rt.encontrados)
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
    exit
}
if (pantalla == "red_sala")
{
    var _s = global.mp_sala
    var _pts = string_copy("...", 1, 1 + (current_time div 400) mod 3)
    mj_cabecera(cx, cy, mx, my, is_undefined(_s) ? mj.red_titulo : rt.sala + " " + _s.codigo)
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
    if (is_undefined(_s))
    {
        texto_puntos(cx + 192, cy + 110, (web_mp_estado() == 2) ? rt.buscando : rt.conectando)
        draw_sprite(spr_back_button_white, 0, cx + 5, cy + 185)
        draw_set_halign(fa_left); draw_set_valign(fa_top)
        exit
    }
    draw_text(cx + 192, cy + 37, (_s.publica ? rt.publica : rt.privada) + "  -  " + red_modo_txt(_s.modo) + "  -  " + rt.cambiar)
    for (var k = 0; k < 4; k++)
    {
        var _j = (k < array_length(_s.jugadores)) ? _s.jugadores[k] : undefined
        var _on = is_struct(_j), _pj = _on ? clamp(_j.pj, 0, 3) : 0
        var x0 = cx + 7 + k * 94, y0 = cy + 48
        draw_set_colour(_on ? mj_cols[_pj] : make_colour_rgb(175, 175, 175))
        mj_caja(x0, y0, x0 + 87, y0 + 131, 2)
        draw_set_colour(c_white)
        mj_caja(x0, y0, x0 + 87, y0 + 90, 2)
        draw_set_colour(_on ? mj_cols[_pj] : make_colour_rgb(175, 175, 175))
        mj_px(x0, y0 + 88, x0 + 87, y0 + 92)
        if (_on)
        {
            draw_sprite_ext(spr_nm_player, _pj, x0 + 2, y0 + 91, 2, 2, 0, mj_cols_osc[_pj], 0.35)
            draw_set_halign(fa_right); draw_set_valign(fa_bottom); draw_set_colour(mj_cols_osc[_pj])
            draw_text(x0 + 85, y0 + 128, mj_nombres_pj[_pj])
            draw_set_halign(fa_center); draw_set_valign(fa_top); draw_set_colour(make_colour_rgb(150, 150, 150))
            var _et = (k == _s.host) ? rt.anfitrion : ""
            if (k == _s.yo) _et = (_et == "") ? rt.tu : _et + " - " + rt.tu
            draw_text(x0 + 44, y0 + 2, _et)
            var _big = [spr_SMB_mario_big_idle, spr_SMB_luigi_big_idle, spr_SMB_toad_big_idle, spr_SMB_toadette_big_idle][_pj]
            draw_sprite_ext(_big, 0, x0 + 44, y0 + 18, 2, 2, 0, c_white, 1)
            // En tu tarjeta, flechas a los lados para cambiar de personaje (como en el local)
            if (k == _s.yo)
            {
                draw_set_colour(make_colour_rgb(190, 190, 190))
                for (var r = 0; r < 4; r++)
                {
                    mj_px(x0 + 7 + r, y0 + 48 - r, x0 + 7 + r, y0 + 48 + r)
                    mj_px(x0 + 80 - r, y0 + 48 - r, x0 + 80 - r, y0 + 48 + r)
                }
            }
        }
        else
        {
            draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(make_colour_rgb(140, 140, 140))
            // En dos renglones (la primera palabra arriba) y los puntos sin mover el texto
            var _sp = string_pos(" ", rt.esperando)
            var _l1 = (_sp > 0) ? string_copy(rt.esperando, 1, _sp - 1) : rt.esperando
            var _l2 = (_sp > 0) ? string_delete(rt.esperando, 1, _sp) : ""
            draw_text(x0 + 44, y0 + 43, _l1)
            draw_set_halign(fa_left)
            draw_text(x0 + 44 - string_width(_l2 + "...") div 2, y0 + 55, _l2 + _pts)
            draw_set_halign(fa_center)
        }
        // Etiqueta blanca con el nombre del jugador
        draw_set_colour(c_white)
        mj_caja(x0 + 4, y0 + 94, x0 + 83, y0 + 105, 2)
        if (_on) draw_sprite_ext(spr_nm_player, _pj, x0 + 6, y0 + 95, 0.5, 0.5, 0, c_white, 1)
        draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(col_oscuro)
        draw_text(x0 + 46, y0 + 98, _on ? recortar(_j.nombre, 62) : mj_txt.jugador + " " + string(k + 1))
    }
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
    if (red_cargando) texto_puntos(cx + 204, cy + 199, rt.cargando)
    else if (_s.host == _s.yo)
    {
        // El botón de modo dice el siguiente: cooperativo -> competitivo -> editor
        var _bs = [[34, "publica", _s.publica ? rt.privada : rt.publica], [150, "modo", red_modo_txt((_s.modo == "coop") ? "comp" : ((_s.modo == "comp") ? "edit" : "coop"))], [266, "elegir", (_s.modo == "edit") ? rt.editar : rt.elegir]]
        for (var i = 0; i < 3; i++)
        {
            draw_sprite(spr_bt_parent, 0, cx + _bs[i][0], cy + 186)
            draw_set_colour(col_oscuro)
            draw_text(cx + _bs[i][0] + 56, cy + 196, _bs[i][2])
            if (dentro(mx, my, _bs[i][0], 186, 112, 22) && !instance_exists(obj_edit_menu)) esquinas(cx + _bs[i][0], cy + 186, 112, 22)
        }
    }
    else texto_puntos(cx + 204, cy + 199, (_s.modo == "edit") ? rt.esperando_ed : rt.esperando_host)
    draw_sprite(spr_back_button_white, 0, cx + 5, cy + 185)
    draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
    exit
}

// ================= MULTIJUGADOR =================
if (pantalla == "multi" || pantalla == "red")
{
    var _red = (pantalla == "red")
    mj_cabecera(cx, cy, mx, my, _red ? mj.red_titulo : mj.titulo)
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
    draw_text(cx + 120, cy + 43, _red ? mj.mundial : mj.local_t)
    draw_text(cx + 264, cy + 43, _red ? mj.amigos : mj.red_t)
    if (!_red)
    {
        // Local: un ordenador con los cuatro jugadores delante
        mj_monitor(cx + 120, cy + 62, 50, 32)
        draw_set_colour(mj_marron)
        draw_rectangle(cx + 78, cy + 128, cx + 162, cy + 129, false)
        mj_pj(2, cx + 90, cy + 128, "idle", 1)
        mj_pj(0, cx + 108, cy + 128, "jump", 1)
        mj_pj(1, cx + 132, cy + 128, "idle", -1)
        mj_pj(3, cx + 150, cy + 128, "idle", -1)
        // En red: una consola que conecta con otras tres
        mj_wifi(cx + 264, cy + 65, 14, mj_marron)
        mj_consola(cx + 264, cy + 68, 32, 16)
        var _sx = [228, 264, 300]
        for (var i = 0; i < 3; i++)
        {
            mj_puntos(cx + 264, cy + 86, cx + _sx[i], cy + 122)
            mj_consola(cx + _sx[i], cy + 122, 26, 13)
        }
    }
    else
    {
        // Cooperativo: los cuatro juntos alrededor de la meta
        mj_bandera(cx + 115, cy + 89)
        mj_pj(2, cx + 90, cy + 82, "jump", 1)
        mj_pj(0, cx + 105, cy + 78, "jump", 1)
        mj_pj(1, cx + 134, cy + 78, "jump", -1)
        mj_pj(3, cx + 149, cy + 82, "jump", -1)
        // Competitivo: carrera hacia la meta
        mj_bandera(cx + 151, cy + 158)
        mj_pj(3, cx + 82, cy + 157, "walk", 1)
        draw_sprite_ext(spr_SMB_shell, 0, cx + 98, cy + 145, 0.75, 0.75, 0, c_white, 1)
        mj_pj(2, cx + 108, cy + 137, "jump", 1)
        mj_pj(1, cx + 122, cy + 157, "walk", 1)
        mj_pj(0, cx + 135, cy + 157, "walk", 1)
        // Con amigos: una consola que reparte a otras tres
        mj_wifi(cx + 264, cy + 64, 12, mj_marron)
        mj_consola(cx + 264, cy + 67, 26, 13)
        var _sx = [232, 264, 296]
        for (var i = 0; i < 3; i++)
        {
            mj_puntos(cx + 264, cy + 80, cx + _sx[i], cy + 139)
            mj_consola(cx + _sx[i], cy + 139, 23, 11)
        }
    }
    // Botones amarillos
    var _bs = mj_botones()
    for (var i = 0; i < array_length(_bs); i++)
    {
        var _b = _bs[i]
        draw_sprite(spr_bt_parent, 0, cx + _b[0], cy + _b[1])
        var _tx = cx + _b[0] + 56
        if (_b[2] == "coop" || _b[2] == "comp")
        {
            // Icono a la izquierda del texto, como en la referencia
            var _ix = cx + _b[0] + 13, _iy = cy + _b[1] + 11
            draw_set_colour(mj_marron)
            if (_b[2] == "coop")
            {
                // Flor de cuatro pétalos con el centro claro
                for (var p = 0; p < 4; p++)
                    draw_circle(_ix + lengthdir_x(3.4, 45 + p * 90), _iy + lengthdir_y(3.4, 45 + p * 90), 2.3, false)
                draw_set_colour(make_colour_rgb(235, 120, 40))
                draw_circle(_ix, _iy, 1.4, false)
            }
            else
                for (var p = 0; p < 3; p++)
                {
                    var _fx = _ix - 6 + p * 4
                    draw_primitive_begin(pr_trianglestrip)
                    draw_vertex(_fx, _iy - 5); draw_vertex(_fx + 3, _iy - 5)
                    draw_vertex(_fx + 4, _iy); draw_vertex(_fx + 7, _iy)
                    draw_primitive_end()
                    draw_primitive_begin(pr_trianglestrip)
                    draw_vertex(_fx + 4, _iy); draw_vertex(_fx + 7, _iy)
                    draw_vertex(_fx, _iy + 5); draw_vertex(_fx + 3, _iy + 5)
                    draw_primitive_end()
                }
            _tx += 7
        }
        draw_set_colour(col_oscuro)
        draw_text(_tx, cy + _b[1] + 11, _b[3])
        if (dentro(mx, my, _b[0], _b[1], 112, 22) && !instance_exists(obj_edit_menu)) esquinas(cx + _b[0], cy + _b[1], 112, 22)
    }
    draw_sprite(spr_back_button_white, 0, cx + 5, cy + 185)
    // Aviso de que todavía no funciona
    if (current_time < mj_aviso_t)
    {
        draw_set_alpha(0.85); draw_set_colour(c_black)
        draw_roundrect_ext(cx + 132, cy + 190, cx + 252, cy + 210, 6, 6, false)
        draw_set_alpha(1); draw_set_colour(c_white)
        draw_text(cx + 192, cy + 200, txt.pronto)
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
    exit
}

// ================= CLASIFICACIONES =================
if (pantalla == "clasif")
{
    var c_lila = make_colour_rgb(111, 82, 167)
    draw_set_color(c_lila)
    draw_rectangle(cx, cy, cx + 384, cy + 216, false)
    var dlx = 32 - ((current_time / 35) mod 32), dly = 48 - ((current_time / 35) mod 48)
    for (var bxx = -32; bxx < 416; bxx += 32)
        for (var byy = -48; byy < 264; byy += 48)
            draw_sprite(bg_leaderboards, 0, cx + bxx + dlx, cy + byy + dly)
    // Tarjetas: puesto, nombre y récord; al pasar el ratón se ensanchan un poco (como en Explorar)
    for (var i = 0; i < array_length(clasif); i++)
    {
        var y0 = cy + 60 + i * 30 - clasif_scroll
        if (array_length(clasif_hov) <= i) clasif_hov[i] = 0
        var hov_c = (dentro(mx, my, 57, y0 - cy, 270, 26) && my > 48 && !instance_exists(obj_edit_menu))
        clasif_hov[i] = lerp(clasif_hov[i], hov_c ? 1 : 0, 0.25)   // la tarjeta se ensancha con animación
        if (y0 + 26 < cy + 48 || y0 > cy + 216) continue
        var e = clasif[i]
        // Con el ratón encima la tarjeta se ensancha (~5 px, animada); el número salta de golpe a su sitio
        var _xs = 1 + 0.0185 * clasif_hov[i]
        var _xs_num = 1 + 0.0185 * (hov_c ? 1 : 0)
        draw_sprite_ext(spr_lb_card, (i < 3) ? 0 : 1, cx + 192, y0, 0.5 * _xs, 0.5, 0, c_white, 1)
        draw_set_valign(fa_middle)
        draw_set_halign(fa_center); draw_set_color(c_white)
        // Misma fuente que los números de las vidas (spr_numbers_lives), a la mitad, centrada en el círculo
        draw_set_font(global.numbers_lives)
        draw_text_transformed(cx + 192 + (72 - 192) * _xs_num, y0 + 13, string(i + 1), 0.5, 0.5, 0)
        draw_set_font(global.font_google)
        draw_set_halign(fa_left); draw_set_color(col_oscuro)
        draw_text(cx + 98, y0 + 7, recortar(e.name, 170))
        draw_set_halign(fa_right)
        draw_text(cx + 321, y0 + 7, txt.record)
        draw_set_halign(fa_left)
        draw_text(cx + 302, y0 + 20, string(e.record))
        draw_set_valign(fa_top)
    }
    var _maxc = max(0, array_length(clasif) * 30 - 150)
    barra(cx, cy, (_maxc > 0) ? clasif_scroll / _maxc : 0, make_colour_rgb(92, 66, 145), make_colour_rgb(78, 74, 110))
    // Cargando / sin resultados (con cuenta atrás y Reintentar, como en Explorar)
    if (cargando)
        draw_sprite_ext(spr_load_image, 1, cx + 192, cy + 108, 1, 1, -current_time * 0.36, c_white, 1)
    var aviso_c = cargando ? txt.cargando : ((mensaje != "") ? mensaje : ((array_length(clasif) == 0) ? txt.vacio : ""))
    if (aviso_c != "")
    {
        draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_color(c_white)
        draw_text(cx + 192, cy + (cargando ? 127 : 110), aviso_c)
        draw_set_halign(fa_left); draw_set_valign(fa_top)
    }
    if (!cargando && array_length(clasif) == 0)
    {
        var _esp = reintentar_t - current_time
        draw_sprite(spr_bt_parent, (_esp > 0) ? 1 : 0, cx + 136, cy + 126)
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_set_color((_esp > 0) ? c_white : col_oscuro)
        draw_text(cx + 192, cy + 137, (_esp > 0) ? string(ceil(_esp / 1000)) + "s" : txt.reintentar)
        draw_set_halign(fa_left); draw_set_valign(fa_top)
        if (_esp <= 0 && dentro(mx, my, 136, 126, 112, 22)) esquinas(cx + 136, cy + 126, 112, 22)
    }
    // Cabecera
    draw_sprite(spr_nm_bg, 0, cx, cy)
    draw_sprite_ext(spr_nm_robot, 0, cx + 198, cy + 13 + sin(t * 2.5) * 2, 1, 1, 360 - ((t * 80) mod 360), c_white, 1)   // gira sin parar hacia la izquierda
    draw_sprite(spr_nm_profile, 0, cx + 4, cy + 5)
    draw_sprite(spr_nm_player, clamp(global.jugador, 0, 3), cx + 4, cy + 5)
    draw_sprite(spr_nm_mode_icon, 2, cx + 35, cy + 8)
    draw_set_color(c_white); draw_set_valign(fa_middle)
    draw_text(cx + 54, cy + 16, txt.clasificaciones)
    draw_set_valign(fa_top)
    draw_sprite(spr_menu, 0, cx + 361, cy + 4)
    if (dentro(mx, my, 361, 4, 21, 22) && !instance_exists(obj_edit_menu)) esquinas(cx + 361, cy + 4, 21, 22)
    // Pestañas
    var nombres_c = [txt.prometedores, txt.sinfin]
    for (var p = 0; p < 2; p++)
    {
        var act_c = (clasif_tab == p)
        var hov_t = (!act_c && dentro(mx, my, p * 193, 30, 191, 18) && !instance_exists(obj_edit_menu))
        draw_sprite_ext(spr_lb_tabs, act_c ? 1 : 0, cx + p * 193, cy + 30, 0.5, 0.5, 0, hov_t ? make_colour_rgb(225, 215, 240) : c_white, 1)
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_set_color(act_c ? c_white : make_colour_rgb(111, 82, 167))
        draw_text(cx + p * 193 + 96, cy + 39, nombres_c[p])
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    // Columna izquierda: dificultad (solo Sin Fin) y volver
    if (clasif_tab == 1)
    {
        draw_sprite_ext(spr_lb_difficulty, dificultad, cx, cy + 93, 0.5, 0.5, 0, c_white, 1)
        if (dentro(mx, my, 0, 93, 29, 35) && !instance_exists(obj_edit_menu)) esquinas(cx, cy + 93, 29, 35)
    }
    draw_sprite(spr_back_button_white, 0, cx + 5, cy + 185)
    draw_set_color(c_white)
    exit
}

// ================= EXPLORADOR =================
// Fondo: verde azulado + robots en mosaico (fondo de rm_niveles_mundiales)
draw_set_color(col_teal)
draw_rectangle(cx, cy, cx + 384, cy + 216, false)
// Mosaico desplazándose de abajo a la derecha hacia arriba a la izquierda
var desp_x = 50 - ((current_time / 35) mod 50), desp_y = 40 - ((current_time / 35) mod 40)
for (var bxx = -50; bxx < 434; bxx += 50)
    for (var byy = -40; byy < 256; byy += 40)
        draw_sprite(bg_nivelesmundiales, 0, cx + bxx + desp_x, cy + byy + desp_y)

// --- Tarjetas de la lista ---
if (pantalla == "lista")
{
    for (var i = 0; i < array_length(niveles); i++)
    {
        var n = niveles[i]
        var x0 = cx + card_x, y0 = cy + card_y0 + i * card_paso - scroll
        if (y0 > cy + 216 || y0 + 51 < cy + 40) continue
        var hov_card = (dentro(mx, my, card_x, card_y0 + i * card_paso - scroll, 252, 51) && my > 48 && !popup_id && !instance_exists(obj_edit_menu))
        // Al pasar el cursor la tarjeta se ensancha poco a poco (y vuelve igual al quitarlo)
        if (!variable_struct_exists(n, "hov")) n.hov = 0
        n.hov = lerp(n.hov, hov_card ? 1 : 0, 0.25)
        draw_sprite_ext(spr_nm_card, 0, x0 + 126, y0, 1 + 0.03 * n.hov, 1, 0, c_white, 1)
        draw_sprite(spr_carteles_small, clamp(n.style, 0, 4), x0 + 2, y0 + 1)
        // Textos centrados en vertical con su icono (posiciones medidas sobre SMM:WE 3.5.1)
        draw_set_valign(fa_middle)
        draw_set_color(col_oscuro)
        draw_text(x0 + 31, y0 + 6, recortar(n.name, 190))
        draw_sprite(spr_nm_card_image, online_theme_imagen(n.theme), x0 + 2, y0 + 13)
        // Fecha sobre una franja azul oscura en la parte de abajo de la imagen
        draw_set_alpha(0.85); draw_set_color(make_colour_rgb(40, 46, 104))
        draw_rectangle(x0 + 2, y0 + 43, x0 + 75, y0 + 50, false)
        draw_set_alpha(1); draw_set_color(c_white)
        draw_text(x0 + 4, y0 + 46, fecha(n.created_at))
        draw_set_color(col_oscuro)
        draw_sprite(spr_nm_icons, 0, x0 + 81, y0 + 18)
        draw_text(x0 + 95, y0 + 21, string(variable_struct_exists(n, "likes") ? n.likes : 0))
        draw_sprite(spr_nm_icons, 1, x0 + 117, y0 + 18)
        draw_text(x0 + 131, y0 + 21, string(n.plays))
        draw_sprite(spr_nm_icons, 3, x0 + 83, y0 + 37)
        draw_text(x0 + 95, y0 + 39, nombre_etiqueta(n.tag1))
        draw_set_halign(fa_right)
        draw_text(x0 + 245, y0 + 39, n.author)
        draw_set_halign(fa_left)
        draw_set_valign(fa_top)
    }
    // Barra de desplazamiento
    var total_h = max(1, array_length(niveles) * card_paso)
    barra(cx, cy, (total_h > 160) ? scroll / (total_h - 160) : 0)

    // Cargando: indicador blanco girando con el texto debajo (como en el original)
    if (cargando)
        draw_sprite_ext(spr_load_image, 1, cx + 192, cy + 108, 1, 1, -current_time * 0.36, c_white, 1)
    var aviso = cargando ? txt.cargando : ((mensaje != "") ? mensaje : ((array_length(niveles) == 0) ? txt.vacio : ""))
    if (aviso != "")
    {
        draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_color(c_white)
        draw_text(cx + 192, cy + (cargando ? 127 : 110), aviso)
        draw_set_halign(fa_left); draw_set_valign(fa_top)
    }
    // Sin resultados: cuenta atrás de 3 s en rojo oscuro y luego "Reintentar" en amarillo
    if (!cargando && array_length(niveles) == 0)
    {
        var _espera = reintentar_t - current_time
        draw_sprite(spr_bt_parent, (_espera > 0) ? 1 : 0, cx + 136, cy + 126)
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_set_color((_espera > 0) ? c_white : col_oscuro)
        draw_text(cx + 192, cy + 137, (_espera > 0) ? string(ceil(_espera / 1000)) + "s" : txt.reintentar)
        draw_set_halign(fa_left); draw_set_valign(fa_top)
        if (_espera <= 0 && dentro(mouse_x - cx, mouse_y - cy, 136, 126, 112, 22))
            esquinas(cx + 136, cy + 126, 112, 22)
    }
}

// --- Formulario de búsqueda ---
if (pantalla == "busqueda")
{
    var sc = form_scroll
    var campos = [[42, txt.nombre_nivel, f_nombre, "nombre"], [208, txt.nombre_creador, f_creador, "creador"]]
    for (var f = 0; f < 2; f++)
    {
        var fx = cx + campos[f][0], fy = cy + 62 - sc
        draw_set_color(c_white); draw_text(fx, fy - 6, campos[f][1])
        draw_sprite(spr_sid_inputs, 0, fx, fy + 6)
        draw_set_color(c_black)
        var cur = (foco == campos[f][3] && (current_time div 500) mod 2 == 0) ? "|" : ""
        draw_text(fx + 4, fy + 9, recortar(campos[f][2], 132) + cur)
    }
    for (var k = 0; k < array_length(filtros); k++)
    {
        var fl = filtros[k]
        var sx = cx + fl.x, sy = cy + fl.y - sc
        var puede_izq = fl.valor > 0, puede_der = fl.valor < array_length(fl.opciones) - 1
        draw_set_color(c_white); draw_text(sx, sy - 13, fl.titulo)   // separado del recuadro como en 3.5.1
        // spr_sid_button_arrow tiene el origen en el centro (8, 9)
        draw_sprite(spr_sid_button_arrow, puede_izq ? 1 : 0, sx + 8, sy + 9)
        draw_sprite(spr_sid_inputs2, 0, sx + 17, sy)
        draw_sprite_ext(spr_sid_button_arrow, puede_der ? 1 : 0, sx + 138, sy + 9, -1, 1, 0, c_white, 1)
        draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_color(c_black)
        draw_text(sx + 73, sy + 9, recortar(fl.opciones[fl.valor], 108))
        draw_set_halign(fa_left); draw_set_valign(fa_top)
    }
    // ETIQUETAS
    draw_set_halign(fa_center); draw_set_color(c_white)
    draw_text_transformed(cx + 192, cy + 242 - sc, scr_language(191), 1.5, 1.5, 0)
    for (var e = 0; e < 15; e++)
    {
        var ex = cx + [56, 150, 244][e mod 3], ey = cy + 264 + (e div 3) * 20 - sc
        var marcada = (array_get_index(etiquetas_sel, e) >= 0)
        var bloqueada = (!marcada && array_length(etiquetas_sel) >= 2)
        draw_sprite(spr_nm_etiquetas_bg, marcada ? 1 : (bloqueada ? 2 : 0), ex, ey)
        draw_set_valign(fa_middle)
        draw_set_color(marcada ? c_white : (bloqueada ? make_colour_rgb(200, 200, 205) : col_oscuro))
        draw_text(ex + 44, ey + 7, nombre_etiqueta(e))
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    // Barra de desplazamiento
    barra(cx, cy, sc / form_scroll_max)
}

// --- Ficha del nivel ---
if (pantalla == "detalle" && is_struct(sel))
{
    var n = sel
    var dx = cx + det_x, dy = cy + det_y
    var alterna = (current_time div 2500) mod 2
    draw_sprite(spr_nm_card_expand, 0, dx, dy)
    draw_sprite(spr_carteles_small, clamp(n.style, 0, 4), dx + 3, dy + 1)
    draw_set_color(col_oscuro)
    draw_text(dx + 36, dy + 2, recortar(n.name, 205))
    draw_sprite(spr_nm_card_image, online_theme_imagen(n.theme), dx + 3, dy + 14)
    // Fecha sobre una franja gris semitransparente en la parte de abajo de la imagen (como en 3.5.1)
    draw_set_alpha(0.75); draw_set_color(make_colour_rgb(80, 80, 80))
    draw_rectangle(dx + 3, dy + 42, dx + 76, dy + 51, false)
    draw_set_alpha(1)
    draw_set_color(c_white); draw_text(dx + 5, dy + 40, fecha(n.created_at))
    draw_set_color(col_oscuro)
    draw_sprite(spr_nm_icons, alterna ? 6 : 0, dx + 83, dy + 25)
    // Corazón: ¡Genial!; alternando con el corazón roto: ¡Así no!
    draw_text(dx + 96, dy + 23, string(variable_struct_exists(n, "likes") ? (alterna ? n.boos : n.likes) : 0))
    draw_sprite(spr_nm_icons, 1, dx + 114, dy + 25)
    draw_text(dx + 128, dy + 23, string(n.plays))
    draw_sprite(spr_nm_icons, 3, dx + 85, dy + 37)
    var etiqueta = alterna ? n.tag2 : n.tag1
    if (etiqueta < 0) etiqueta = n.tag1
    draw_text(dx + 96, dy + 35, nombre_etiqueta(etiqueta))
    draw_set_halign(fa_right)
    draw_text(dx + 237, dy + 41, n.author)
    draw_set_halign(fa_left)
    draw_text_ext(dx + 14, dy + 57, (n.description != "") ? n.description : txt.sin_desc, 12, 220)
    // Cajas: Record, Victorias, ID
    draw_set_halign(fa_center)
    draw_set_color(col_gris)
    draw_text(dx + 35, dy + 91, txt.record)
    draw_text(dx + 102, dy + 91, txt.victorias)
    draw_text(dx + 180, dy + 91, txt.id_nivel)
    draw_set_color(col_oscuro)
    draw_text(dx + 35, dy + 105, txt.sin_record)
    draw_text(dx + 102, dy + 105, alterna ? "0%" : string(n.plays))
    draw_text(dx + 193, dy + 107, n.code)
    draw_set_halign(fa_left)
    draw_sprite(spr_nm_icons, 11, dx + 235, dy + 90)
    // Botones
    // Descargar se queda bloqueado (gris) si ya tienes el nivel descargado
    var ya = (req_datos != -1 && accion_datos == "descargar") || file_exists(ruta_descarga(n))
    var hd = !ya && dentro(mx, my, det_x + 80, det_y + 139, 81, 22), hj = dentro(mx, my, det_x + 167, det_y + 139, 81, 22)
    var propio = online_logged_in() && string_lower(n.author) == string_lower(global.online_user)
    if (propio)
    {
        // Tu nivel: papelera (se pone roja al pasar el ratón) y el de reportar en gris
        var hb = dentro(mx, my, det_x + 5, det_y + 139, 21, 21) && !instance_exists(obj_ventana_verificar)
        draw_sprite(spr_nm_btn_delete, (req_borrar != -1) ? 2 : (hb ? 1 : 0), dx + 5, dy + 139)
        if (hb) esquinas(dx + 5, dy + 139, 21, 21)
        draw_sprite(spr_nm_button_report, 2, dx + 50, dy + 139)
    }
    else
        draw_sprite(spr_nm_button_report, dentro(mx, my, det_x + 50, det_y + 139, 21, 21) ? 1 : 0, dx + 50, dy + 139)
    draw_sprite(spr_nm_button_download, ya ? 2 : (hd ? 1 : 0), dx + 80, dy + 139)
    draw_sprite(spr_nm_button_play, hj ? 1 : 0, dx + 167, dy + 139)
    draw_set_halign(fa_center); draw_set_valign(fa_middle)
    draw_set_color(ya ? make_colour_rgb(222, 225, 230) : (hd ? make_colour_rgb(253, 203, 0) : col_oscuro)); draw_text(dx + 80 + 50, dy + 150, txt.descargar)
    draw_set_color(hj ? make_colour_rgb(253, 203, 0) : col_oscuro); draw_text(dx + 167 + 52, dy + 150, txt.jugar)
    draw_set_halign(fa_left); draw_set_valign(fa_top)
}

// --- Cabecera (encima de las tarjetas al desplazar) ---
draw_sprite(spr_nm_bg, 0, cx, cy)
draw_sprite_ext(spr_nm_robot, 0, cx + 198, cy + 13 + sin(t * 2.5) * 2, 1, 1, 360 - ((t * 80) mod 360), c_white, 1)   // gira sin parar hacia la izquierda
draw_sprite(spr_nm_profile, 0, cx + 4, cy + 5)
draw_sprite(spr_nm_player, clamp(global.jugador, 0, 3), cx + 4, cy + 5)
if (dentro(mx, my, 4, 5, 20, 20) && !popup_id && !instance_exists(obj_edit_menu)) esquinas(cx + 4, cy + 5, 20, 20)
draw_sprite(spr_nm_mode_icon, 0, cx + 35, cy + 8)
draw_set_color(c_white); draw_set_valign(fa_middle)
draw_text(cx + 54, cy + 16, txt.explorar)
draw_sprite(spr_nm_pages, 0, cx + 258, cy + 9)
draw_set_halign(fa_center)
draw_text(cx + 310, cy + 15, string(pagina + 1))
draw_set_halign(fa_left); draw_set_valign(fa_top)
draw_sprite(spr_menu, 0, cx + 361, cy + 4)
    if (dentro(mx, my, 361, 4, 21, 22) && !popup_id && !instance_exists(obj_edit_menu)) esquinas(cx + 361, cy + 4, 21, 22)

// --- Pestañas ---
var nombres = [txt.prometedores, txt.populares, txt.novedades, txt.busqueda]
// Mientras no se puede cambiar de pestaña (viendo un nivel, cargando o en la cuenta atrás) no se iluminan
var _pest_bloq = (pantalla == "detalle" || cargando || (current_time < reintentar_t && array_length(niveles) == 0 && pantalla == "lista"))
for (var p = 0; p < 4; p++)
{
    var act = (pestana == p)
    var hov_tab = (!act && !_pest_bloq && dentro(mx, my, p * 86, 30, 85, 18) && !popup_id && !instance_exists(obj_edit_menu))
    draw_sprite_ext(spr_nm_tabs, act ? 1 : 0, cx + p * 86, cy + 30, 1, 1, 0, hov_tab ? make_colour_rgb(205, 215, 215) : c_white, 1)
    draw_set_halign(fa_center); draw_set_valign(fa_middle)
    draw_set_color(act ? c_white : col_teal_txt)
    draw_text(cx + p * 86 + 42, cy + 39, nombres[p])
}
var hov_star = (pestana < 4 && !_pest_bloq && dentro(mx, my, 344, 30, 40, 18) && !popup_id && !instance_exists(obj_edit_menu))
draw_sprite_ext(spr_nm_tabs_small, (pestana >= 4) ? 1 : 0, cx + 344, cy + 30, 1, 1, 0, hov_star ? make_colour_rgb(205, 215, 215) : c_white, 1)
draw_sprite(spr_nm_ministar, (pestana >= 4) ? 1 : 0, cx + 359, cy + 34)
draw_set_halign(fa_left); draw_set_valign(fa_top)

// --- Columna izquierda ---
draw_sprite(spr_nm_search_id_bn, dentro(mx, my, 0, 96, 29, 34) ? 1 : 0, cx, cy + 96)
if (pantalla == "busqueda")
    draw_sprite(spr_nm_search_button, 0, cx, cy + 139)
else
    draw_sprite(spr_nm_refresh, dentro(mx, my, 0, 136, 29, 34) ? 1 : 0, cx, cy + 136)
draw_sprite(spr_back_button_white, 0, cx + 5, cy + 185)

// --- Ventana IDENTIFICADOR ---
if (popup_id)
{
    draw_set_alpha(0.6); draw_set_color(make_colour_rgb(0, 20, 60))
    draw_rectangle(cx, cy, cx + 384, cy + 216, false)
    draw_set_alpha(1)
    draw_set_color(c_white); draw_set_halign(fa_center)
    draw_text(cx + 184, cy + 56, txt.identificador)
    draw_set_halign(fa_left)
    draw_sprite(spr_sid_inputs, 0, cx + 107, cy + 72)
    draw_set_color(c_black)
    var cur = ((current_time div 500) mod 2 == 0) ? "|" : ""
    draw_text(cx + 111, cy + 75, id_texto + cur)
    draw_sprite(spr_sid_search, dentro(mx, my, 254, 72, 21, 18) ? 1 : 0, cx + 254, cy + 72)
    draw_sprite(spr_button_close, 0, cx + 358, cy + 11)
}
draw_set_color(c_white)
