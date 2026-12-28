var cx = camera_get_view_x(view_get_camera(0))
var cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx, my = mouse_y - cy
var _vb = floor(global.vdy)   // lo que se ve de más por arriba y por abajo (4:3 y ventanas altas): cada cosa, a su borde
// Android TV: la zona elegida con el mando se dibuja como si el ratón estuviera encima
if (tv_activo() && instance_exists(obj_persistent) && obj_persistent.tv_usado && obj_persistent.tv_juego_antes == 0 && obj_persistent.tv_sel == noone)
{
    var _tvr = obj_persistent.tv_rect_sel()
    if (!is_undefined(_tvr)) { mx = (_tvr[0] + _tvr[2]) / 2 - cx; my = (_tvr[1] + _tvr[3]) / 2 - cy }
}
// Con Ajustes u otra ventana delante, nada de esta pantalla se ilumina al pasar por encima
if (instance_exists(obj_settings_panel) || instance_exists(obj_edit_menu) || instance_exists(obj_nm_reportar) || instance_exists(obj_ventana_verificar) || instance_exists(obj_iname_control)) { mx = -9999; my = -9999 }
if (tv_grabando) tv_guardar_zonas(cx, cy)   // el dibujado anterior acabó en un exit (hub, etc.): guardar sus zonas ahora
tv_grabando = tv_activo(); tv_gmx = mx; tv_gmy = my; tv_zonas_nuevas = []
var t = current_time / 1000
draw_set_font(global.font_google)
draw_set_halign(fa_left); draw_set_valign(fa_top)

// El Desafío de Mario Sin Fin (obj_sinfin) dibuja su propia pantalla
if (pantalla == "sinfin")
    exit

// ================= MENÚ DE NIVELES MUNDIALES (como en Mario Maker 2) =================
// También la ficha del creador ("perfil", tu icono) y la pantalla del creador ("maker", panel Maker),
// que se ven encima del mismo fondo
var _det_perfil = (pantalla == "detalle" && volver_a == "perfil")   // nivel abierto desde tu ficha
var _det_amigos = (pantalla == "detalle" && volver_a == "amigos")   // nivel abierto desde una notificación
if (pantalla == "hub" || pantalla == "perfil" || pantalla == "maker" || _det_perfil || pantalla == "amigos" || pantalla == "chat" || _det_amigos)
{
    var _bloq = (popup_id || instance_exists(obj_edit_menu) || _det_perfil || _det_amigos || pantalla == "amigos" || pantalla == "chat")
    // Degradado azul noche → azul verdoso, con dos ondas más claras y estrellas (como el original)
    var c_arriba = make_colour_rgb(0, 25, 58), c_abajo = make_colour_rgb(16, 92, 128)
    if (global.hd)
    {
        // Como la 5.0.0: morado arriba, azul noche en medio y un poco más verdoso abajo
        var _cm = make_colour_rgb(2, 40, 90)
        c_arriba = make_colour_rgb(38, 38, 134); c_abajo = make_colour_rgb(2, 60, 97)
        draw_rectangle_colour(cx - global.vdx, cy - global.vdy, cx + 384 + global.vdx, cy + 84, c_arriba, c_arriba, _cm, _cm, false)
        draw_rectangle_colour(cx - global.vdx, cy + 84, cx + 384 + global.vdx, cy + 216 + global.vdy, _cm, _cm, c_abajo, c_abajo, false)
    }
    else draw_rectangle_colour(cx - global.vdx, cy - global.vdy, cx + 384 + global.vdx, cy + 216 + global.vdy, c_arriba, c_arriba, c_abajo, c_abajo, false)
    var ondas = [[70, 28, 0.010, 0.0, 0.18], [150, 22, 0.014, 2.0, 0.14]]
    for (var o = 0; o < 2; o++)
    {
        draw_set_alpha(global.hd ? 0.07 : ondas[o][4]); draw_set_colour(global.hd ? make_colour_rgb(150, 90, 200) : make_colour_rgb(70, 150, 190))
        draw_primitive_begin(pr_trianglestrip)
        for (var wx = -8 * ceil(global.vdx / 8); wx <= 384 + 8 * ceil(global.vdx / 8); wx += 8)
        {
            // Las ondas avanzan hacia la izquierda con el tiempo
            draw_vertex(cx + wx, cy + ondas[o][0] + sin((wx + t * 25 * (o + 1)) * ondas[o][2] + ondas[o][3]) * ondas[o][1])
            draw_vertex(cx + wx, cy + 216 + global.vdy)
        }
        draw_primitive_end()
    }
    draw_set_alpha(1)
    if (global.hd)
    {
        // Muchas más estrellas, redondeadas: tres azules por cada amarilla
        var _sw2 = 384 + 2 * ceil(global.vdx), _sh2 = 216 + 2 * floor(global.vdy)
        for (var s = 0; s < 110; s++)
        {
            var _vs = ((s mod 3) + 1) * 4, _fs = ((s mod 4) == 0) ? 2 : ((s mod 9) == 5 ? 3 : ((s mod 2) ? 1 : 0))
            draw_sprite(spr_nm_estrella, _fs, cx + ((s * 97 + 13 - t * _vs) mod _sw2 + _sw2) mod _sw2 - ceil(global.vdx), cy + (s * 61 + (s div 27) * 19 + 7) mod _sh2 - floor(global.vdy))
        }
    }
    else for (var s = 0; s < 36; s++)
    {
        // Estrellas desplazándose hacia la izquierda (las lejanas más despacio)
        var vel = ((s mod 3) + 1) * 6
        var _sw = 384 + 2 * ceil(global.vdx), sx = ((s * 97 + 13 - t * vel) mod _sw + _sw) mod _sw - ceil(global.vdx), sy = (s * 61 + 7) mod (210 + 2 * floor(global.vdy)) - floor(global.vdy)
        draw_set_colour(((s mod 3) == 0) ? make_colour_rgb(255, 230, 120) : make_colour_rgb(90, 150, 200))
        draw_rectangle(cx + sx, cy + sy, cx + sx + ((s mod 5) == 0), cy + sy + ((s mod 5) == 0), false)
    }
    draw_sprite(spr_nm_planet_3, 0, cx + 110, cy + 18)
    draw_sprite(spr_nm_planet_2, 0, cx + 275, cy + 71)
    draw_sprite(spr_nm_planet_1, 0, cx + 14, cy + 106)
    if (global.hd)
    {
        // El robot y el ovni cruzan la pantalla de lado a lado haciendo olas (medido en la 5.0.0: el robot a 24 px/s, sube y baja
        // 20 px cada 5,2 s y da la vuelta a 25 grados/s). Solo cambian de altura cuando ya están fuera
        for (var _i = 0; _i < 2; _i++)
        {
            var _lado = 34 + global.vdx
            var _dur = (384 + 2 * _lado) / (_i ? 24.2 : 36)
            var _tf = t - flota_t0 + _dur * 0.3, _k = floor(_tf / _dur) * 2 + _i + flota_s, _u = (_tf mod _dur) / _dur
            var _a = abs(frac(sin(_k * 12.9898) * 43758.5453)), _b = abs(frac(sin(_k * 78.233) * 43758.5453))
            var _dir = (_b < 0.5) ? 1 : -1
            var _fx = cx + 192 + _dir * (_u - 0.5) * (384 + 2 * _lado)
            var _my = (_a < 0.4) ? 58 : ((_a < 0.7) ? 108 : 160)
            if (_i == 0) draw_sprite_ext(spr_nm_ovni, (current_time div 150) mod 4, _fx, cy + _my + sin(t * 2 * pi / 9) * 26, 1, 1, sin(t * 0.7) * 10, c_white, 1)
            else draw_sprite_ext(spr_nm_robot, 0, _fx, cy + _my + sin(t * 2 * pi / 5.2) * 20, 1, 1, 360 - ((t * 25) mod 360), c_white, 1)
        }
    }
    else draw_sprite_ext(spr_nm_robot, 0, cx + 288, cy + 24 + sin(t * 2.5) * 3, 1, 1, 360 - ((t * 80) mod 360), c_white, 1)   // gira sin parar hacia la izquierda

    // --- Pantalla del creador: el personaje a la izquierda y los botones a la derecha ---
    if (pantalla == "maker")
    {
        var _c1 = make_colour_rgb(252, 252, 252), _c2 = make_colour_rgb(222, 224, 232)
        draw_rectangle_colour(cx - global.vdx, cy - global.vdy, cx + 194, cy + 216 + global.vdy, _c1, _c1, _c2, _c2, false)
        // Peana gris debajo del personaje
        draw_set_colour(make_colour_rgb(205, 205, 210)); px_elipse(cx + 60, cy + 168, cx + 134, cy + 184, false)
        draw_set_colour(make_colour_rgb(232, 232, 236)); px_elipse(cx + 62, cy + 167, cx + 132, cy + 181, false)
        global.mii_tapado = (maker_sel == "ropa" || maker_sel == "cara")   // cambiando la ropa se ve a tu personaje
        if (maker_sel == "mii") mii_ed_figura(cx, cy)
        else dibujar_pj(global.jugador, cx + 97, cy + 46, 4)
        // Barras para mover el estampado o el accesorio (vertical a la derecha, horizontal encima)
        var _ab = acc_barra()
        if (!is_undefined(_ab))
        {
            var _ac = make_colour_rgb(60, 40, 30)
            var _hv = (acc_arrastrando == "v") || (acc_arrastrando == "" && dentro(mx, my, _ab.vx - 7, _ab.v1 - 12, 14, _ab.v2 - _ab.v1 + 24) && !_bloq)
            var _hh2 = (acc_arrastrando == "h") || (acc_arrastrando == "" && dentro(mx, my, _ab.h1 - 12, _ab.hy - 7, _ab.h2 - _ab.h1 + 24, 14) && !_bloq)
            draw_set_colour(make_colour_rgb(200, 200, 206))
            px_roundrect(cx + _ab.vx - 2, cy + _ab.v1 - 4, cx + _ab.vx + 2, cy + _ab.v2 + 4, 3, 3, false)
            px_roundrect(cx + _ab.h1 - 4, cy + _ab.hy - 2, cx + _ab.h2 + 4, cy + _ab.hy + 2, 3, 3, false)
            draw_set_colour(_ac)
            draw_triangle(cx + _ab.vx - 4, cy + _ab.v1 - 7, cx + _ab.vx + 4, cy + _ab.v1 - 7, cx + _ab.vx, cy + _ab.v1 - 12, false)
            draw_triangle(cx + _ab.vx - 4, cy + _ab.v2 + 7, cx + _ab.vx + 4, cy + _ab.v2 + 7, cx + _ab.vx, cy + _ab.v2 + 12, false)
            draw_triangle(cx + _ab.h1 - 7, cy + _ab.hy - 4, cx + _ab.h1 - 7, cy + _ab.hy + 4, cx + _ab.h1 - 12, cy + _ab.hy, false)
            draw_triangle(cx + _ab.h2 + 7, cy + _ab.hy - 4, cx + _ab.h2 + 7, cy + _ab.hy + 4, cx + _ab.h2 + 12, cy + _ab.hy, false)
            draw_set_colour(_hv ? make_colour_rgb(255, 222, 0) : c_white); px_circulo(cx + _ab.vx, cy + _ab.vk, 5, false)
            draw_set_colour(_ac); px_circulo(cx + _ab.vx, cy + _ab.vk, 5, true)
            draw_set_colour(_hh2 ? make_colour_rgb(255, 222, 0) : c_white); px_circulo(cx + _ab.hk, cy + _ab.hy, 5, false)
            draw_set_colour(_ac); px_circulo(cx + _ab.hk, cy + _ab.hy, 5, true)
            // Barra del tamaño (a la izquierda): arriba un cuadrado grande, abajo uno pequeño
            var _ht = (acc_arrastrando == "t") || (acc_arrastrando == "" && dentro(mx, my, _ab.tx - 7, _ab.t1 - 14, 14, _ab.t2 - _ab.t1 + 28) && !_bloq)
            draw_set_colour(make_colour_rgb(200, 200, 206))
            px_roundrect(cx + _ab.tx - 2, cy + _ab.t1 - 4, cx + _ab.tx + 2, cy + _ab.t2 + 4, 3, 3, false)
            draw_set_colour(_ac)
            draw_rectangle(cx + _ab.tx - 4, cy + _ab.t1 - 14, cx + _ab.tx + 4, cy + _ab.t1 - 6, false)
            draw_rectangle(cx + _ab.tx - 2, cy + _ab.t2 + 7, cx + _ab.tx + 2, cy + _ab.t2 + 11, false)
            draw_set_colour(_ht ? make_colour_rgb(255, 222, 0) : c_white); px_circulo(cx + _ab.tx, cy + _ab.tk, 5, false)
            draw_set_colour(_ac); px_circulo(cx + _ab.tx, cy + _ab.tk, 5, true)
            // Guías punteadas hasta donde está
            draw_set_alpha(0.45)
            draw_line(cx + _ab.vx - 6, cy + _ab.vk, cx + _ab.hk, cy + _ab.vk)
            draw_line(cx + _ab.hk, cy + _ab.hy + 6, cx + _ab.hk, cy + _ab.vk)
            draw_set_alpha(1)
        }
        // Nombre (o el que se está escribiendo)
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        if (foco == "maker_nombre")
        {
            draw_set_colour(c_white); px_roundrect(cx + 37, cy + 190, cx + 157, cy + 206, 4, 4, false)
            draw_set_colour(make_colour_rgb(230, 0, 18)); px_roundrect(cx + 37, cy + 190, cx + 157, cy + 206, 4, 4, true)
            draw_set_colour(make_colour_rgb(60, 40, 30))
            draw_text(cx + 97, cy + 199, nombre_nuevo + (((current_time div 500) mod 2 == 0) ? "|" : " "))
            draw_set_colour(make_colour_rgb(120, 120, 130))
            draw_text(cx + 97, cy + 182, mm.escribe)
        }
        else
        {
            draw_set_colour(make_colour_rgb(60, 40, 30))
            draw_text(cx + 97, cy + 199, global.online_user)
        }
        draw_set_halign(fa_left); draw_set_valign(fa_top)
        var _am = make_colour_rgb(255, 228, 0), _osc = make_colour_rgb(60, 40, 30)
        if (maker_sel == "")
        {
            // Con un personaje importado no se le puede cambiar la ropa ni la cara (en gris)
            var _imp = pj_tex_hay(), _gris = make_colour_rgb(150, 150, 158), _osc2 = make_colour_rgb(95, 95, 104)
            boton_mm(cx + 230, cy + 58, 122, 22, _am, "Mii", _osc, mm_hover == "mii" && !_bloq)
            boton_mm(cx + 230, cy + 86, 122, 22, _imp ? _gris : _am, mm.ropa, _imp ? _osc2 : _osc, mm_hover == "ropa" && !_bloq)
            boton_mm(cx + 256, cy + 118, 96, 16, _imp ? make_colour_rgb(228, 60, 50) : _am, _imp ? mm.borrar_pj : mm.importar, _imp ? c_white : _osc, mm_hover == "importar" && !_bloq)
            boton_mm(cx + 256, cy + 162, 96, 16, _imp ? _gris : _am, mm.cara, _imp ? _osc2 : _osc, mm_hover == "cara" && !_bloq)
            // Usar tu personaje al jugar (sí: verde; no: gris)
            skin_cargar()
            var _sj = _imp ? (global.pj_tex_usar == 1) : (global.skin_jugar == 1)
            boton_mm(cx + 256, cy + 140, 96, 16, _sj ? make_colour_rgb(80, 200, 90) : make_colour_rgb(200, 200, 206), _sj ? mm.jugar_si : mm.jugar_no, _osc, mm_hover == "skinjugar" && !_bloq)
            boton_mm(cx + 256, cy + 184, 96, 16, _am, mm.nombre, _osc, mm_hover == "nombre" && !_bloq)
        }
        else if (maker_sel == "mii") mii_ed_dibujar(cx, cy, _bloq)
        else
        {
            // Editor amarillo a la derecha: pestañas con iconos arriba y cuadrícula de opciones
            var _ics = maker_pest_iconos(), _np = array_length(_ics), _pw = floor(172 / _np)
            draw_set_colour(_am); px_roundrect(cx + 200, cy + 30, cx + 378, cy + 210, 6, 6, false)
            for (var p = 0; p < _np; p++)
            {
                var _px = cx + 203 + p * _pw, _act_p = (maker_pest == p)
                draw_set_colour(_act_p ? col_oscuro : make_colour_rgb(255, 240, 120))
                draw_rectangle(_px, cy + 33, _px + _pw - 2, cy + 48, false)
                draw_sprite_ext(spr_nm_pest, _ics[p], _px + (_pw - 1) / 2, cy + 41, 1, 1, 0, _act_p ? c_white : _osc, 1)
            }
            draw_set_colour(make_colour_rgb(250, 246, 222)); draw_rectangle(cx + 206, cy + 50, cx + 372, cy + 206, false)
            var _n = maker_n_opciones(), _elegido = maker_valor()
            for (var k = 0; k < _n; k++)
            {
                var _gx = cx + 210 + (k mod 4) * 40, _gy = cy + 53 + (k div 4) * 38
                // La elegida, con el fondo amarillo clarito
                draw_set_colour((_elegido == k) ? make_colour_rgb(255, 244, 190) : c_white); draw_rectangle(_gx, _gy, _gx + 37, _gy + 36, false)
                draw_set_colour(make_colour_rgb(225, 215, 170)); px_borde(_gx, _gy, _gx + 37, _gy + 36)
                // Cada opción se ve puesta en tu personaje
                var _r = array_create(NM_N_ROPA, 0)
                array_copy(_r, 0, global.nm_ropa, 0, NM_N_ROPA)
                if (maker_sel == "cara")
                {
                    if (maker_pest == 0) dibujar_cabeza(k, _gx + 11, _gy + 10)
                    else if (maker_pest == 1) dibujar_cabeza(global.jugador, _gx + 11, _gy + 10, global.nm_ropa, k)
                    else
                    {
                        _r[10 + maker_pest] = k
                        dibujar_pj(global.jugador, _gx + 19, _gy + 1, 1, _r)
                    }
                }
                else
                {
                    _r[maker_pest] = k
                    dibujar_pj(global.jugador, _gx + 19, _gy + 1, 1, _r)
                    // En los colores, una muestra del color abajo a la derecha; quitársela, una X roja
                    if (maker_pest < 5 && k > 0 && k < NM_QUITAR) { draw_set_colour(nm_cols[k]); draw_rectangle(_gx + 30, _gy + 29, _gx + 35, _gy + 34, false); draw_set_colour(c_black); px_borde(_gx + 30, _gy + 29, _gx + 35, _gy + 34) }
                    if (k == NM_QUITAR) { draw_set_colour(make_colour_rgb(230, 0, 18)); px_equis(_gx + 29, _gy + 28, 7) }
                }
            }
            // Después de todas (para que no las tapen las de al lado): el marco de la elegida, con una
            // marca de «puesto» arriba a la derecha, y las esquinas de la que tiene el ratón encima
            if (_elegido >= 0 && _elegido < _n)
            {
                var _sx = cx + 210 + (_elegido mod 4) * 40, _sy = cy + 53 + (_elegido div 4) * 38
                draw_set_colour(make_colour_rgb(230, 0, 18))
                for (var _g = 0; _g < 3; _g++) px_borde(_sx - 1 + _g, _sy - 1 + _g, _sx + 38 - _g, _sy + 37 - _g)
                px_circulo(_sx + 35, _sy + 2, 6, false)
                draw_set_colour(c_white)
                px_linea(_sx + 32, _sy + 2, _sx + 34, _sy + 4)
                px_linea(_sx + 34, _sy + 4, _sx + 38, _sy - 1)
            }
            for (var k = 0; k < _n; k++)
                if (mm_hover == "g" + string(k) && !_bloq) esquinas(cx + 210 + (k mod 4) * 40, cy + 53 + (k div 4) * 38, 38, 37)
            // Y las de la pestaña con el ratón encima (si no, las tapan la de al lado y el fondo de abajo)
            for (var p = 0; p < _np; p++)
                if (maker_pest != p && mm_hover == "p" + string(p) && !_bloq) esquinas(cx + 203 + p * _pw, cy + 33, _pw - 1, 16)
            // Nombre de lo elegido (en el hueco de la última fila)
            draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(_osc)
            var _v = maker_valor(), _txt = ""
            if (maker_sel == "ropa")
            {
                if (maker_pest < 5) _txt = (_v == 0) ? mm.de_siempre : ((_v == NM_QUITAR) ? mm.quitar : "")
                else if (maker_pest == 5) _txt = (_v == 0) ? mm.sin : ((_v == 1) ? mm.logo : "")
                else _txt = (_v == 0) ? mm.sin : [mm.centro, mm.manga_izq, mm.manga_der][maker_pest - 6]
            }
            else if (maker_pest == 1 && _v == 0) _txt = mm.de_siempre
            else if (maker_pest >= 2) _txt = [mm.tamano, mm.gordura][maker_pest - 2]
            var _ult = (_n - 1) div 4, _libre = 4 - ((_n - 1) mod 4 + 1)
            var _ty = (_libre >= 2) ? cy + 53 + _ult * 38 + 18 : cy + 53 + (_ult + 1) * 38 + 8
            var _tx = (_libre >= 2) ? cx + 210 + (4 - _libre) * 40 + _libre * 20 - 2 : cx + 289
            if (_txt != "") draw_text(_tx, _ty, _txt)
            draw_set_halign(fa_left); draw_set_valign(fa_top)
        }
        draw_sprite((global.hd && maker_sel == "") ? spr_nm_volver : spr_back_button_white, 0, cx + 200, cy - _vb + 4)
        if (mm_hover == "volver" && !_bloq) esquinas(cx + 200, cy - _vb + 4, 23, 23)
        draw_sprite(spr_menu, 0, cx + 361 + global.vdx, cy - _vb + 4)
        if (dentro(mx, my, 361 + global.vdx, 4 - _vb, 21, 22) && !_bloq) esquinas(cx + 361 + global.vdx, cy - _vb + 4, 21, 22)
        exit
    }
    global.mii_tapado = false

    // Tu icono arriba a la izquierda (abre la ficha del creador)
    dibujar_icono(cx + 4 - global.vdx, cy - _vb + 4)
    if (pantalla == "hub" && dentro(mx, my, 4 - global.vdx, 4 - _vb, 24, 24) && !_bloq) esquinas(cx + 4 - global.vdx, cy - _vb + 4, 24, 24)
    draw_sprite(spr_menu, 0, cx + 361 + global.vdx, cy - _vb + 4)
    if (pantalla == "hub" && dentro(mx, my, 361 + global.vdx, 4 - _vb, 21, 22) && !_bloq) esquinas(cx + 361 + global.vdx, cy - _vb + 4, 21, 22)

    // Botones (como en Mario Maker 2: dos arriba, el título en medio y dos abajo)
    var bx = [61, 195, 61, 195], by = [38 - hub_sep(), 38 - hub_sep(), 141 + hub_sep(), 141 + hub_sep()]
    var lab = [txt.explorar, txt.clasificaciones, mj.titulo, txt.sinfin]
    for (var i = 0; i < 4; i++)
    {
        var hov = (pantalla == "hub" && dentro(mx, my, bx[i], by[i], 128, 38) && !_bloq)
        draw_sprite_ext(spr_nm_buttons_big, i, cx + bx[i], cy + by[i], 0.5, 0.5, 0, c_white, 1)
        if (hov) esquinas(cx + bx[i], cy + by[i], 128, 38)
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_set_color(c_white)
        draw_text(cx + bx[i] + 64, cy + by[i] + (global.hd ? 24 : 28), lab[i])   // (5.0.0: más pegado al icono)
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    draw_sprite(spr_nm_title, clamp(global.idioma, 0, 5), cx + 118, cy + 102)

    // Pestaña ID (buscar un nivel por su código)
    var _azul = make_colour_rgb(52, 84, 200)
    draw_set_colour(_azul); px_roundrect(cx + 336 + global.vdx, cy + 42 - hub_sep(), cx + 392 + global.vdx, cy + 68 - hub_sep(), 6, 6, false)
    draw_sprite(spr_nm_lupa_id, 0, cx + 346 + global.vdx, cy + 48 - hub_sep())   // la misma lupa e "ID" que en Explorar niveles
    if (pantalla == "hub" && dentro(mx, my, 336 + global.vdx, 42 - hub_sep(), 48, 27) && !_bloq) esquinas(cx + 336 + global.vdx, cy + 42 - hub_sep(), 48, 27)
    // Pestaña Amigos (a la izquierda, como la del ID): las cabezas de Mario y Luigi y el globo rojo con lo nuevo
    draw_set_colour(_azul); px_roundrect(cx - 8 - global.vdx, cy + 42 - hub_sep(), cx + 48 - global.vdx, cy + 68 - hub_sep(), 6, 6, false)
    var _def = ropa_de("")
    dibujar_cabeza(0, cx + 6 - global.vdx, cy + 47 - hub_sep(), _def[0], _def[1]); dibujar_cabeza(1, cx + 24 - global.vdx, cy + 47 - hub_sep(), _def[0], _def[1])
    globo(cx + 44 - global.vdx, cy + 45 - hub_sep(), amigos_aviso())
    if (pantalla == "hub" && dentro(mx, my, -global.vdx, 42 - hub_sep(), 48, 27) && !_bloq) esquinas(cx - global.vdx, cy + 42 - hub_sep(), 48, 27)
    // Panel Maker: tu personaje (abre la pantalla del creador)
    draw_set_colour(_azul); px_roundrect(cx + 340 + global.vdx, cy + 100, cx + 392 + global.vdx, cy + 176, 6, 6, false)
    draw_set_colour(make_colour_rgb(18, 22, 70)); draw_rectangle(cx + 343 + global.vdx, cy + 112, cx + 384 + global.vdx, cy + 173, false)
    draw_set_colour(c_white); draw_set_halign(fa_center); draw_set_valign(fa_middle)
    draw_text(cx + 363 + global.vdx, cy + 106, mm.maker)
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    dibujar_pj(global.jugador, cx + 363.5 + global.vdx, cy + 113, 1.85)   // lo más grande que cabe en el panel
    if (pantalla == "hub" && dentro(mx, my, 340 + global.vdx, 100, 44, 76) && !_bloq) esquinas(cx + 340 + global.vdx, cy + 100, 44, 76)

    // Ventana IDENTIFICADOR (también desde el menú)
    if (popup_id)
    {
        draw_set_alpha(0.6); draw_set_color(make_colour_rgb(0, 20, 60))
        draw_rectangle(cx - global.vdx, cy - global.vdy, cx + 384 + global.vdx, cy + 216 + global.vdy, false)
        draw_set_alpha(1)
        draw_set_color(c_white); draw_set_halign(fa_center)
        draw_text(cx + 184, cy + 56, txt.identificador)
        draw_set_halign(fa_left)
        draw_sprite(spr_sid_inputs, 0, cx + 107, cy + 72)
        draw_set_color(c_black)
        draw_text(cx + 111, cy + 75, id_texto + (((current_time div 500) mod 2 == 0) ? "|" : ""))
        draw_sprite(spr_sid_search, dentro(mx, my, 254, 72, 21, 18) ? 1 : 0, cx + 254, cy + 72)
        draw_sprite(spr_button_close, 0, cx + 358 + floor(global.vdx), cy + 11 - _vb)
    }
    if (pantalla == "hub") { draw_set_color(c_white); exit }
    // ---------- Amigos y chat (dibujar_amigos y dibujar_chat en Create) ----------
    if (pantalla == "amigos" || pantalla == "chat" || _det_amigos)
    {
        if (pantalla == "chat") dibujar_chat(mx, my)
        else dibujar_amigos(_det_amigos ? -100 : mx, my)
        if (_det_amigos)
        {
            draw_set_alpha(0.5); draw_set_colour(c_black); draw_rectangle(cx + 14, cy + 40, cx + 370, cy + 208, false); draw_set_alpha(1)
            if (is_struct(sel)) dibujar_ficha(mx, my)
            // Volver (lo cierra el paso, como tocar fuera de la ficha)
            draw_sprite(spr_back_button_white, 0, cx + 27, cy + 180)
            if (dentro(mx, my, 27, 180, 23, 23) && !instance_exists(obj_edit_menu) && !instance_exists(obj_nm_reportar) && !instance_exists(obj_ventana_verificar)) esquinas(cx + 27, cy + 180, 23, 23)
        }
        draw_set_valign(fa_top); draw_set_color(c_white)
        exit
    }

    // ---------- Ficha del creador (encima del menú oscurecido) ----------
    draw_set_alpha(0.45); draw_set_colour(c_black); draw_rectangle(cx - global.vdx, cy - global.vdy, cx + 384 + global.vdx, cy + 216 + global.vdy, false); draw_set_alpha(1)
    var _am = make_colour_rgb(255, 222, 0), _osc = make_colour_rgb(60, 40, 30), _fondo = make_colour_rgb(238, 236, 226)
    draw_set_colour(_am); px_roundrect(cx + 8, cy + 3, cx + 376, cy + 214, 8, 8, false)
    draw_set_colour(_fondo); draw_rectangle(cx + 14, cy + 40, cx + 370, cy + 208, false)
    if (perfil_tab == 0)
    {
        if (is_undefined(perfil) || variable_struct_exists(perfil, "error"))
        {
            draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(_osc)
            if (is_undefined(perfil)) draw_sprite_ext(spr_load_image, 1, cx + 192, cy + 118, 1, 1, -current_time * 0.36, make_colour_rgb(150, 140, 120), 1)
            draw_text(cx + 192, cy + 140, is_undefined(perfil) ? txt.cargando : perfil.error)
            draw_set_halign(fa_left); draw_set_valign(fa_top)
        }
        else
        {
            // Tarjeta del personaje
            draw_set_colour(make_colour_rgb(222, 222, 218)); draw_rectangle(cx + 22, cy + 46, cx + 205, cy + 202, false)
            draw_set_colour(make_colour_rgb(200, 200, 196)); px_borde(cx + 22, cy + 46, cx + 205, cy + 202)
            var _dp = (perfil_de == "") ? [global.jugador, global.nm_ropa, global.nm_piel] : pj_de(perfil.name, perfil.character, variable_struct_exists(perfil, "outfit") ? perfil.outfit : "")
            dibujar_pj(_dp[0], cx + 113, cy + 58, 4, _dp[1], _dp[2])
            // ID de jugador (para buscarlo con el botón ID)
            if variable_struct_exists(perfil, "maker_id")
            {
                draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(col_gris)
                draw_text(cx + 113, cy + 195, "ID: " + perfil.maker_id)
            }
            draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(_osc)
            // Puntos de creador
            draw_sprite(spr_nm_icons, 9, cx + 236, cy + 50)
            draw_text(cx + 296, cy + 52, mm.puntos)
            draw_set_colour(c_white); px_roundrect(cx + 220, cy + 59, cx + 364, cy + 80, 4, 4, false)   // (sin el píxel de las esquinas)
            draw_set_colour(col_oscuro); draw_text_transformed(cx + 293, cy + 66, string(perfil.maker_points), 2, 2, 0)
            // Medallas: 5 arriba (creador y niveles) y 5 abajo (Desafío sin fin)
            draw_set_colour(_osc); draw_text(cx + 292, cy + 89, mm.medallas)
            var _rk = perfil.maker_rank, _er = perfil.endless_rank
            var _ok = [_rk > 0 && _rk <= 10, _rk > 0 && _rk <= 50, perfil.uploaded >= 10, perfil.cleared >= 50, perfil.played >= 100,
                _er[0] > 0 && _er[0] <= 50, _er[1] > 0 && _er[1] <= 50, _er[2] > 0 && _er[2] <= 50, _er[3] > 0 && _er[3] <= 50,
                (perfil.endless[0] + perfil.endless[1] + perfil.endless[2] + perfil.endless[3]) > 0]
            var _ico = [9, 0, 5, 7, 1, 8, 8, 8, 8, 4]   // corazón, corazón, bandera, meta, pisadas, sin fin..., reloj
            var _caja = [[0, 0, 10, 8], [0, 0, 10, 8], [3, 0, 6, 8], [0, 0, 9, 9], [0, 0, 10, 8], [0, 1, 7, 7], [0, 1, 7, 7], [0, 1, 7, 7], [0, 1, 7, 7], [1, 0, 8, 8]]
            var _med_hov = -1
            for (var k = 0; k < 10; k++)
            {
                var _mx0 = cx + 233 + (k mod 5) * 30, _my0 = cy + 106 + (k div 5) * 24
                // Lo que se ve del icono (esquina y tamaño), para centrarlo; el círculo es par o impar como él
                var _b = _caja[k], _dm = 20 + (_b[2] mod 2), _cx0 = _mx0 - 10, _cy0 = _my0 - 10
                draw_set_colour(_ok[k] ? make_colour_rgb(255, 196, 30) : make_colour_rgb(226, 226, 222))
                px_ovalo(_cx0, _cy0, _dm, _dm, false)
                draw_set_colour(_ok[k] ? make_colour_rgb(200, 130, 0) : make_colour_rgb(205, 205, 200))
                px_ovalo(_cx0, _cy0, _dm, _dm, true)
                var _est = (k >= 5 && k < 9) ? 4 : 0   // debajo van las estrellas de la dificultad
                draw_sprite_ext(spr_nm_icons, _ico[k], _cx0 + (_dm - _b[2]) / 2 - _b[0], _cy0 + (_dm - _b[3] - _est) / 2 - _b[1], 1, 1, 0, _ok[k] ? c_white : make_colour_rgb(150, 150, 150), _ok[k] ? 1 : 0.6)
                if (_est > 0)
                {
                    draw_set_colour(c_white)
                    for (var e = 0; e <= k - 5; e++) px_estrella(_cx0 + (_dm - ((k - 4) * 4 - 1)) / 2 + e * 4, _cy0 + 13, false)
                }
                if (point_distance(mx, my, _mx0 - cx, _my0 - cy) <= 10 && !_bloq) _med_hov = k
            }
            draw_set_colour(make_colour_rgb(130, 115, 100))
            draw_text(cx + 292, cy + 141, (_med_hov >= 0) ? mm.medalla[_med_hov] : "")
            // Desafío sin fin: el mejor récord en cada dificultad
            draw_set_colour(_osc); draw_text(cx + 292, cy + 159, mm.sinfin)
            draw_set_colour(c_white); px_roundrect(cx + 220, cy + 167, cx + 364, cy + 200, 4, 4, false)
            for (var k = 0; k < 4; k++)
            {
                var _cen = [238, 274.5, 310.5, 347][k]   // centro de la columna, entre barrita y barrita
                draw_set_colour(make_colour_rgb(255, 180, 0))
                for (var e = 0; e <= k; e++) px_estrella(cx + floor(_cen - (k * 7 + 5) / 2 + 0.5) + e * 7, cy + 172, true)
                if (k > 0) { draw_set_colour(make_colour_rgb(214, 206, 192)); px_caja(cx + 220 + k * 36, cy + 171, 1, 26) }   // separación
                draw_set_colour(col_oscuro); draw_set_halign(fa_left)
                var _num = string(perfil.endless[k])
                draw_text(cx + floor(_cen - (string_width(_num) - 1) / 2 + 0.5), cy + 189, _num)   // (la letra deja un píxel vacío detrás)
                draw_set_halign(fa_center)
            }
            draw_set_halign(fa_left); draw_set_valign(fa_top)
        }
    }
    else
    {
        // Lista de niveles (subidos, me gusta o jugados); se carga más al llegar abajo
        for (var i = 0; i < array_length(niveles); i++)
        {
            var _y0 = 46 + i * card_paso - perfil_scroll
            if (_y0 > 216 || _y0 + 51 < 40) continue
            tarjeta(niveles[i], cx + card_x, cy + _y0, dentro(mx, my, card_x, _y0, 252, 51) && my > 40 && my < 208 && !_bloq)
        }
        var aviso = cargando ? txt.cargando : ((mensaje != "") ? mensaje : ((array_length(niveles) == 0) ? txt.vacio : ""))
        if (cargando) draw_sprite_ext(spr_load_image, 1, cx + 192, cy + ((array_length(niveles) == 0) ? 118 : 196), 1, 1, -current_time * 0.36, make_colour_rgb(150, 140, 120), 1)
        if (aviso != "" && array_length(niveles) == 0)
        {
            draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(_osc)
            draw_text(cx + 192, cy + 140, aviso)
            draw_set_halign(fa_left); draw_set_valign(fa_top)
        }
    }
    // Cabecera y borde de abajo (tapan las tarjetas que se salen)
    draw_set_colour(_am)
    draw_rectangle(cx + 12, cy + 3, cx + 372, cy + 39, false)
    draw_rectangle(cx + 12, cy + 209, cx + 372, cy + 214, false)
    // Volver
    // Volver: el marrón de siempre; en gris (desactivado) hasta que abres un nivel
    draw_sprite_ext(spr_back_button_white, 0, cx + 14, cy + 5, 0.8, 0.8, 0, _det_perfil ? c_white : make_colour_rgb(150, 150, 150), _det_perfil ? 1 : 0.55)
    if (_det_perfil && dentro(mx, my, 14, 5, 18, 18)) esquinas(cx + 14, cy + 5, 18, 18)
    // Tu personaje y tu nombre
    if (perfil_de == "") dibujar_icono(cx + 34, cy + 1)
    else
    {
        var _di = is_struct(perfil) && variable_struct_exists(perfil, "character") ? pj_de(perfil_de, perfil.character, variable_struct_exists(perfil, "outfit") ? perfil.outfit : "") : pj_de(perfil_de, 0, "")
        dibujar_icono(cx + 34, cy + 1, _di[0], _di[1], _di[2])
    }
    draw_set_valign(fa_middle); draw_set_colour(_osc)
    draw_text(cx + 62, cy + 14, (perfil_de != "") ? perfil_de : global.online_user)
    // Niveles subidos (sin límite)
    draw_set_colour(make_colour_rgb(255, 250, 228)); px_roundrect(cx + 222, cy + 7, cx + 348, cy + 21, 6, 6, false)
    draw_set_colour(make_colour_rgb(214, 170, 0)); px_roundrect(cx + 222, cy + 7, cx + 348, cy + 21, 6, 6, true)
    draw_sprite(spr_nm_icons, 7, cx + 227, cy + 10)
    draw_set_colour(_osc); draw_text(cx + 241, cy + 14, mm.subidos)
    draw_set_halign(fa_right); draw_set_colour(col_oscuro)
    draw_text(cx + 344, cy + 14, is_struct(perfil) && variable_struct_exists(perfil, "uploaded") ? string(perfil.uploaded) : "-")
    draw_set_halign(fa_left)
    // Cerrar
    draw_set_colour(c_black); px_roundrect(cx + 352, cy + 5, cx + 369, cy + 22, 4, 4, false)
    draw_set_colour(c_white); px_equis(cx + 356, cy + 9, 10)
    if (dentro(mx, my, 352, 5, 18, 18) && !_bloq) esquinas(cx + 352, cy + 5, 18, 18)
    // Pestañas
    // 4 con texto y la de la bandera con el reloj (niveles que superaste el primero)
    var _nom_t = [mm.resumen, mm.subidos, mm.megusta, mm.jugados, ""]
    for (var p = 0; p < 5; p++)
    {
        var _tp = perfil_tab_rect(p), _tx = cx + _tp[0], _act = (perfil_tab == p)
        draw_set_colour(_act ? col_oscuro : make_colour_rgb(255, 236, 80))
        draw_rectangle(_tx, cy + 25, _tx + _tp[1] - 1, cy + 38, false)
        draw_set_halign(fa_center); draw_set_colour(_act ? c_white : _osc)
        if (p < 4) draw_text(_tx + _tp[1] / 2, cy + 32, _nom_t[p])
        else
        {
            // Elegida, en blanco (los iconos son marrones y no se verían sobre el fondo oscuro)
            if (_act) gpu_set_fog(true, c_white, 0, 0)
            draw_sprite(spr_nm_icons, 5, _tx + _tp[1] / 2 - 11, cy + 27)
            draw_sprite_ext(spr_nm_icons, 4, _tx + _tp[1] / 2 + 1, cy + 28, 0.9, 0.9, 0, c_white, 1)
            if (_act) gpu_set_fog(false, c_white, 0, 0)
        }
        draw_set_halign(fa_left)
    }
    // Después de todas: si no, la pestaña de al lado tapa las flechitas
    for (var p = 0; p < 5; p++)
    {
        var _tp = perfil_tab_rect(p)
        if (perfil_tab != p && dentro(mx, my, _tp[0], 25, _tp[1], 14) && !_bloq) esquinas(cx + _tp[0], cy + 25, _tp[1], 14)
    }
    // Encima, el nivel que has abierto
    if (_det_perfil)
    {
        draw_set_alpha(0.5); draw_set_colour(c_black); draw_rectangle(cx + 14, cy + 40, cx + 370, cy + 208, false); draw_set_alpha(1)
        if (is_struct(sel)) dibujar_ficha(mx, my)
    }
    draw_set_valign(fa_top)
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
    draw_sprite(spr_back_button_white, 0, cx + 5 - global.vdx, cy + 186 + _vb)
    if (_nj >= 2)
    {
        var _hs = dentro(mx, my, mj_start_x, mj_start_y + _vb, 44, 16) && !instance_exists(obj_edit_menu)
        mj_boton_jugar(cx + mj_start_x, cy + mj_start_y + _vb, _hs)
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
    exit
}

// ================= MULTIJUGADOR LOCAL: ELEGIR NIVEL =================
if (pantalla == "mj_niveles")
{
    // Fondo naranja con los dibujitos de Clasificaciones, moviéndose en diagonal como allí
    draw_set_colour(mj_naranja)
    draw_rectangle(cx - global.vdx, cy - global.vdy, cx + 384 + global.vdx, cy + 216 + global.vdy, false)
    mosaico(bg_leaderboards, cx, cy, 32, 48, 0.5)
    // Lista de niveles (por debajo de la cabecera y las pestañas)
    var _lista = mj_lista()
    if (array_length(mj_hov_n) != array_length(_lista)) mj_hov_n = array_create(array_length(_lista), 0)
    for (var i = 0; i < array_length(_lista); i++)
    {
        var x0 = cx + card_x, y0 = cy + 56 - _vb + i * card_paso - mj_scroll
        var _hc = dentro(mx, my, card_x, y0 - cy, 252, 51) && my > 50 - _vb && my < 186 + _vb && !instance_exists(obj_edit_menu)
        mj_hov_n[i] = clamp(mj_hov_n[i] + (_hc ? 0.25 : -0.25), 0, 1)
        if (y0 > cy + 190 + _vb || y0 + 51 < cy + 50 - _vb) continue
        // Sombra y tarjeta (se ensancha al pasar el ratón, como en Explorar)
        draw_set_alpha(0.25); draw_set_colour(c_black)
        px_roundrect(x0 + 2, y0 + 3, x0 + 254, y0 + 53, 6, 6, false)
        draw_set_alpha(1)
        draw_sprite_ext(spr_nm_card, 0, x0 + 126, y0, 1 + 0.02 * mj_hov_n[i], 1, 0, c_white, 1)
        draw_set_valign(fa_middle); draw_set_colour(col_oscuro)
        if (mj_tab == 0)
        {
            var n = _lista[i]
            draw_sprite(spr_carteles_small, clamp(n.style, 0, 5), x0 + 2, y0 + 1)
            draw_text(x0 + 31, y0 + 5, recortar(n.name, 190))
            online_tema_dibujar(n, x0 + 2, y0 + 13)
            draw_sprite(spr_nm_icons, 0, x0 + 81, y0 + 18)
            var _lk = string(variable_struct_exists(n, "likes") ? n.likes : 0)
            draw_text(x0 + 95, y0 + 20, _lk)
            var _px = x0 + 102 + string_width(_lk)   // las pisadas van pegadas a los corazones, como en la 3.6.0
            draw_sprite(spr_nm_icons, 1, _px, y0 + 18)
            draw_text(_px + 14, y0 + 20, string(n.plays))
            draw_sprite(spr_nm_icons, 3, x0 + 81, y0 + 36)
            draw_text(x0 + 95, y0 + 38, nombre_etiqueta(n.tag1))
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
    if (_tot > 132 + 2 * _vb) barra(cx, cy, mj_scroll / max(1, _tot - 132 - 2 * _vb), make_colour_rgb(255, 190, 90), make_colour_rgb(150, 60, 10))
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
        var _pj = mj_slots[k].pj, _jy = cy + 58 - _vb + _fy * 28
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
    draw_rectangle(cx - global.vdx, cy + 188 + _vb, cx + 384 + global.vdx, cy + 216 + global.vdy, false)
    draw_set_alpha(1)
    draw_sprite(spr_back_button_white, 0, cx + 5 - global.vdx, cy + 190 + _vb)
    // Buscador
    draw_sprite(spr_sid_inputs, 0, cx + 34, cy + 193 + _vb)
    draw_set_halign(fa_left); draw_set_valign(fa_middle)
    var _cur = (foco == "mj_busca" && (current_time div 500) mod 2 == 0) ? "|" : ""
    if (mj_busca == "" && foco != "mj_busca")
    {
        draw_set_colour(make_colour_rgb(150, 150, 150))
        draw_text(cx + 38, cy + 201 + _vb, mj_txt.buscar)
    }
    else
    {
        draw_set_colour(c_black)
        draw_text(cx + 38, cy + 201 + _vb, recortar(mj_busca, 132) + _cur)
    }
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
    draw_text(cx + 282, cy + 201 + _vb, (obj_persistent.modo_android == 1) ? mj_txt.ayuda_nivel_pan : mj_txt.ayuda_nivel)

    // Cabecera y pestañas encima de la lista: franja marrón con la pestaña elegida unida al fondo
    mj_cabecera(cx, cy, mx, my, mj_txt.niveles_t, false, mj_cabezas())
    draw_set_colour(mj_marron)
    draw_rectangle(cx - global.vdx, cy - _vb + 28, cx + 384 + global.vdx, cy - _vb + 49, false)
    var _tl = [mj_txt.mundiales, mj_txt.guardabot]
    for (var t = 0; t < 2; t++)
    {
        var _tx = cx + 72 + t * 124, _act = (mj_tab == t)
        var _ht = (!_act && dentro(mx, my, 72 + t * 124, 31 - _vb, 118, 18) && !instance_exists(obj_edit_menu))
        draw_set_colour(_act ? mj_naranja : (_ht ? make_colour_rgb(150, 70, 30) : make_colour_rgb(120, 50, 22)))
        mj_px(_tx + 2, cy - _vb + 31, _tx + 115, cy - _vb + 31)
        mj_px(_tx + 1, cy - _vb + 32, _tx + 116, cy - _vb + 32)
        mj_px(_tx, cy - _vb + 33, _tx + 117, cy - _vb + (_act ? 50 : 48))
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_set_colour(_act ? c_white : make_colour_rgb(235, 190, 150))
        draw_text(_tx + 59, cy - _vb + 38, _tl[t])
    }
    if (current_time < mj_aviso_t)
    {
        draw_set_alpha(0.85); draw_set_colour(c_black)
        px_roundrect(cx + 132, cy + 160, cx + 252, cy + 180, 6, 6, false)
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
        // Las salas de tus amigos ("solo amigos") salen primero y con el código en verde
        if (variable_struct_exists(_e, "amigos") && _e.amigos) draw_set_colour(make_colour_rgb(0, 150, 60))
        draw_text(x0 + 6, y0 + 10, _e.codigo)
        draw_set_colour(col_oscuro)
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
    draw_sprite(spr_back_button_white, 0, cx + 5 - global.vdx, cy + 185 + _vb)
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
        mj_boton_jugar(cx + RED_JUGAR_X, cy + RED_JUGAR_Y + _vb, dentro(mx, my, RED_JUGAR_X, RED_JUGAR_Y + _vb, 44, 16) && !instance_exists(obj_edit_menu))
    draw_set_halign(fa_center); draw_set_valign(fa_middle)
    // Calidad de la conexión: barras de señal y aviso si va lenta
    var _ping = web_mp_ping()
    var _barras = (_ping <= 0) ? 4 : ((_ping < 90) ? 4 : ((_ping < 160) ? 3 : ((_ping < 260) ? 2 : 1)))
    for (var b = 0; b < 4; b++)
    {
        draw_set_alpha((b < _barras) ? 1 : 0.35)
        draw_set_colour(c_white)
        draw_rectangle(cx + 318 + b * 4, cy + _vb + 207 - (b + 1) * 3, cx + 320 + b * 4, cy + _vb + 207, false)
    }
    draw_set_alpha(1)
    if (_barras <= 2)
    {
        draw_set_alpha(0.25); draw_set_colour(c_black)
        px_roundrect(cx + 112, cy + _vb + 180, cx + 312, cy + _vb + 208, 6, 6, false)
        draw_triangle(cx + 312, cy + _vb + 199, cx + 312, cy + _vb + 206, cx + 317, cy + _vb + 207, false)
        draw_set_alpha(1); draw_set_colour(c_white)
        draw_text_transformed(cx + 212, cy + _vb + 194, rt.lenta, 0.6, 0.6, 0)
    }
    // Jugadores en la sala
    draw_set_colour(make_colour_rgb(40, 22, 0))
    px_roundrect(cx + 338, cy + _vb + 189, cx + 380, cy + _vb + 209, 6, 6, false)
    draw_set_colour(c_white)
    draw_text(cx + 359, cy + _vb + 199, string(max(1, _n)) + "/4")
    draw_sprite(spr_back_button_white, 0, cx + 5 - global.vdx, cy + 185 + _vb)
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
        draw_sprite(spr_back_button_white, 0, cx + 5 - global.vdx, cy + 185 + _vb)
        draw_set_halign(fa_left); draw_set_valign(fa_top)
        exit
    }
    var _sa = variable_struct_exists(_s, "amigos") && _s.amigos
    var _vis_txt = rt.privada
    if (_s.publica) _vis_txt = rt.publica
    else if (_sa) _vis_txt = am.solo_amigos
    draw_text(cx + 192, cy + 37, _vis_txt + "  -  " + red_modo_txt(_s.modo) + "  -  " + rt.cambiar)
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
    if (red_cargando) texto_puntos(cx + 204, cy + 199 + _vb, rt.cargando)
    else if (_s.host == _s.yo)
    {
        // El botón de modo dice el siguiente: cooperativo -> competitivo -> editor
        // El de la visibilidad dice la siguiente: privada -> pública -> solo amigos
        var _sig = rt.publica
        if (_s.publica) _sig = am.solo_amigos
        else if (variable_struct_exists(_s, "amigos") && _s.amigos) _sig = rt.privada
        var _bs = [[34, "publica", _sig], [150, "modo", red_modo_txt((_s.modo == "coop") ? "comp" : ((_s.modo == "comp") ? "edit" : "coop"))], [266, "elegir", (_s.modo == "edit") ? rt.editar : rt.elegir]]
        for (var i = 0; i < 3; i++)
        {
            draw_sprite(spr_bt_parent, 0, cx + _bs[i][0], cy + 186 + _vb)
            draw_set_colour(col_oscuro)
            draw_text(cx + _bs[i][0] + 56, cy + 196 + _vb, _bs[i][2])
            if (dentro(mx, my, _bs[i][0], 186 + _vb, 112, 22) && !instance_exists(obj_edit_menu)) esquinas(cx + _bs[i][0], cy + 186 + _vb, 112, 22)
        }
    }
    else texto_puntos(cx + 204, cy + 199 + _vb, (_s.modo == "edit") ? rt.esperando_ed : rt.esperando_host)
    draw_sprite(spr_back_button_white, 0, cx + 5 - global.vdx, cy + 185 + _vb)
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
                flor_dibuja(_ix, _iy, mj_marron, make_colour_rgb(235, 120, 40))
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
    draw_sprite((global.hd && pantalla == "multi") ? spr_nm_volver : spr_back_button_white, 0, cx + 5 - global.vdx, cy + 185 + _vb)
    // Aviso de que todavía no funciona
    if (current_time < mj_aviso_t)
    {
        draw_set_alpha(0.85); draw_set_colour(c_black)
        px_roundrect(cx + 132, cy + 190, cx + 252, cy + 210, 6, 6, false)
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
    draw_rectangle(cx - global.vdx, cy - global.vdy, cx + 384 + global.vdx, cy + 216 + global.vdy, false)
    mosaico(bg_leaderboards, cx, cy, 32, 48)
    // Tarjetas: puesto, nombre y récord; al pasar el ratón se ensanchan un poco (como en Explorar)
    for (var i = 0; i < array_length(clasif); i++)
    {
        var y0 = cy + 60 - _vb + i * 30 - clasif_scroll
        if (array_length(clasif_hov) <= i) clasif_hov[i] = 0
        var hov_c = (dentro(mx, my, 57, y0 - cy, 270, 26) && my > 48 - _vb && !instance_exists(obj_edit_menu))
        clasif_hov[i] = lerp(clasif_hov[i], hov_c ? 1 : 0, 0.25)   // la tarjeta se ensancha con animación
        if (y0 + 26 < cy + 48 - _vb || y0 > cy + 216 + global.vdy) continue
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
        // Su foto (se pulsa para ver su ficha) y su nombre
        dibujar_foto(pj_struct(e, e.name), cx + 85, y0 + 2, dentro(mx, my, 85, y0 - cy + 2, 22, 22) && my > 48 - _vb && !instance_exists(obj_edit_menu))
        draw_set_halign(fa_left); draw_set_color(col_oscuro)
        draw_text(cx + 112, y0 + 7, recortar(e.name, 160))
        draw_set_halign(fa_right)
        draw_text(cx + 321, y0 + 7, txt.record)
        draw_set_halign(fa_left)
        draw_text(cx + 302, y0 + 20, string(e.record))
        draw_set_valign(fa_top)
    }
    var _maxc = max(0, array_length(clasif) * 30 - 150 - 2 * _vb)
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
    vista_cabecera(cx, cy - _vb)
    draw_sprite_ext(spr_nm_robot, 0, cx + 198, cy - _vb + (global.hd ? 10.5 : 13) + sin(t * 2.5) * 2, 1, 1, 360 - ((t * (global.hd ? 60 : 80)) mod 360), c_white, 1)   // gira sin parar hacia la izquierda
    draw_sprite(spr_nm_profile, 0, cx + 4 - floor(global.vdx), cy - _vb + 5)
    dibujar_icono(cx + 2 - floor(global.vdx), cy - _vb + 3)   // tu personaje personalizado (pantalla Maker)
    draw_sprite(spr_nm_mode_icon, 2, cx + 35 - floor(global.vdx), cy - _vb + 8)
    draw_set_color(c_white); draw_set_valign(fa_middle)
    draw_text(cx + 54 - floor(global.vdx), cy - _vb + 16, txt.clasificaciones)
    draw_set_valign(fa_top)
    draw_sprite(spr_menu, 0, cx + 361 + global.vdx, cy - _vb + 4)
    if (dentro(mx, my, 361 + global.vdx, 4 - _vb, 21, 22) && !instance_exists(obj_edit_menu)) esquinas(cx + 361 + global.vdx, cy - _vb + 4, 21, 22)
    // Pestañas
    var nombres_c = [txt.prometedores, txt.sinfin, "Kaizo"]
    for (var p = 0; p < 3; p++)
    {
        var _pc = clasif_pest[p], _cu = _pc[0]
        var act_c = (clasif_tab == _cu)
        var _px = pest_x(_pc[1]), _pw = pest_x(_pc[2]) - _px
        var hov_t = (!act_c && dentro(mx, my, _px, 30 - _vb, _pw, 18) && !instance_exists(obj_edit_menu))
        pest_dibujar(spr_lb_tabs, act_c ? 1 : 0, cx + _px, cy - _vb + 30, _pw, 0.5, hov_t ? make_colour_rgb(225, 215, 240) : c_white)
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_set_color(act_c ? c_white : make_colour_rgb(111, 82, 167))
        var _tx = cx + _px + round(_pw / 2)
        if (_cu != 1)   // con su icono: la estrella y la calavera
        {
            var _ti = _tx - (string_width(nombres_c[_cu]) + 11) div 2
            draw_sprite_ext((_cu == 0) ? spr_nm_ministar : spr_nm_minikaizo, 1, _ti - 1, cy - _vb + 35, 1, 1, 0, act_c ? c_white : make_colour_rgb(111, 82, 167), 1)
            _tx = _ti + 10 + string_width(nombres_c[_cu]) div 2
        }
        draw_text(_tx, cy - _vb + 39, nombres_c[_cu])
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    // Columna izquierda: dificultad (solo Sin Fin) y volver
    if (clasif_tab == 1)
    {
        draw_sprite_ext(spr_lb_difficulty, dificultad, cx - global.vdx, cy + 93, 0.5, 0.5, 0, c_white, 1)
        if (dentro(mx, my, -global.vdx, 93, 29, 35) && !instance_exists(obj_edit_menu)) esquinas(cx - global.vdx, cy + 93, 29, 35)
    }
    draw_sprite(global.hd ? spr_nm_volver : spr_back_button_white, 0, cx + 5 - global.vdx, cy + 185 + _vb)
    draw_set_color(c_white)
    exit
}

// ================= EXPLORADOR =================
// Fondo: verde azulado + robots en mosaico (fondo de rm_niveles_mundiales)
draw_set_color(col_teal)
draw_rectangle(cx - global.vdx, cy - global.vdy, cx + 384 + global.vdx, cy + 216 + global.vdy, false)
// Mosaico desplazándose de abajo a la derecha hacia arriba a la izquierda
mosaico(bg_nivelesmundiales, cx, cy, 50, 40)

// --- Tarjetas de la lista ---
if (pantalla == "lista")
{
    for (var i = 0; i < array_length(niveles); i++)
    {
        var n = niveles[i]
        var x0 = cx + card_x, y0 = cy + card_y0 - _vb + i * card_paso - scroll
        if (y0 > cy + 216 + global.vdy || y0 + 51 < cy + 40 - _vb) continue
        var hov_card = (dentro(mx, my, card_x, card_y0 - _vb + i * card_paso - scroll, 252, 51) && my > 48 - _vb && !popup_id && !instance_exists(obj_edit_menu))
        tarjeta(n, x0, y0, hov_card)
    }
    // Barra de desplazamiento
    var total_h = max(1, array_length(niveles) * card_paso)
    barra(cx, cy, (total_h > 160 + 2 * _vb) ? scroll / (total_h - 160 - 2 * _vb) : 0)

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
        if (_espera <= 0 && dentro(mx, my, 136, 126, 112, 22))
            esquinas(cx + 136, cy + 126, 112, 22)
    }
}

// --- Formulario de búsqueda ---
if (pantalla == "busqueda")
{
    var sc = form_scroll + _vb   // (todo el formulario, pegado a las pestañas)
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
    barra(cx, cy, form_scroll / max(1, form_scroll_max - 2 * _vb))
}

// --- Ficha del nivel ---
if (pantalla == "detalle" && is_struct(sel)) dibujar_ficha(mx, my)

// --- Cabecera (encima de las tarjetas al desplazar) ---
vista_cabecera(cx, cy - _vb)
draw_sprite_ext(spr_nm_robot, 0, cx + 198, cy - _vb + (global.hd ? 10.5 : 13) + sin(t * 2.5) * 2, 1, 1, 360 - ((t * (global.hd ? 60 : 80)) mod 360), c_white, 1)   // gira sin parar hacia la izquierda
draw_sprite(spr_nm_profile, 0, cx + 4 - floor(global.vdx), cy - _vb + 5)
dibujar_icono(cx + 2 - floor(global.vdx), cy - _vb + 3)   // tu personaje personalizado (pantalla Maker)
if (dentro(mx, my, 4 - floor(global.vdx), 5 - _vb, 20, 20) && !popup_id && !instance_exists(obj_edit_menu)) esquinas(cx + 4 - floor(global.vdx), cy - _vb + 5, 20, 20)
draw_sprite(spr_nm_mode_icon, 0, cx + 35 - floor(global.vdx), cy - _vb + 8)
draw_set_color(c_white); draw_set_valign(fa_middle)
draw_text(cx + 54 - floor(global.vdx), cy - _vb + (global.hd ? 13 : 16), txt.explorar)
draw_sprite(spr_nm_pages, 0, cx + 258 + floor(global.vdx), cy - _vb + 9)
// Los botones de página se aclaran al pasar el cursor
if (!popup_id && !instance_exists(obj_edit_menu))
{
    var _pgs = [[0, 21], [22, 21], [65, 21]]
    for (var _pb = 0; _pb < 3; _pb++)
        if (dentro(mx, my, 258 + floor(global.vdx) + _pgs[_pb][0], 9 - _vb, _pgs[_pb][1], 12))
        {
            draw_set_alpha(0.2); draw_set_color(c_white)
            draw_rectangle(cx + 258 + floor(global.vdx) + _pgs[_pb][0], cy - _vb + 9, cx + 258 + floor(global.vdx) + _pgs[_pb][0] + _pgs[_pb][1] - 1, cy - _vb + 20, false)
            draw_set_alpha(1)
        }
}
draw_set_halign(fa_center)
draw_text(cx + 312 + floor(global.vdx), cy - _vb + 13, string(pagina + 1))   // (centrado en su recuadro)
draw_set_halign(fa_left); draw_set_valign(fa_top)
draw_sprite(spr_menu, 0, cx + 361 + global.vdx, cy - _vb + 4)
    if (dentro(mx, my, 361 + global.vdx, 4 - _vb, 21, 22) && !popup_id && !instance_exists(obj_edit_menu)) esquinas(cx + 361 + global.vdx, cy - _vb + 4, 21, 22)

// --- Pestañas ---
var nombres = [txt.prometedores, "Kaizo", txt.populares, txt.novedades]
// Mientras no se puede cambiar de pestaña (viendo un nivel, cargando o en la cuenta atrás) no se iluminan
var _pest_bloq = (pantalla == "detalle" || cargando || (current_time < reintentar_t && array_length(niveles) == 0 && pantalla == "lista"))
for (var p = 0; p < 4; p++)
{
    var act = (pestana == pest_orden[p])
    var _px = pest_x(p * 86), _pw = pest_x(p * 86 + 85) - _px
    var hov_tab = (!act && !_pest_bloq && dentro(mx, my, _px, 30 - _vb, _pw, 18) && !popup_id && !instance_exists(obj_edit_menu))
    pest_dibujar(spr_nm_tabs, act ? 1 : 0, cx + _px, cy - _vb + 30, _pw, 1, hov_tab ? make_colour_rgb(205, 215, 215) : c_white)
    draw_set_halign(fa_center); draw_set_valign(fa_middle)
    draw_set_color(act ? c_white : col_teal_txt)
    var _tx = cx + _px + _pw div 2
    if (p < 2)   // con su icono: la estrella y la calavera
    {
        var _ti = _tx - (string_width(nombres[p]) + 11) div 2
        draw_sprite_ext((p == 0) ? spr_nm_ministar : spr_nm_minikaizo, act ? 1 : 0, _ti - 1, cy - _vb + 35, 1, 1, 0, c_white, 1)
        _tx = _ti + 10 + string_width(nombres[p]) div 2
    }
    draw_text(_tx, cy - _vb + 38, nombres[p])
}
var _ex = pest_x(344), _ew = pest_x(384) - _ex
var hov_star = (pestana != 3 && !_pest_bloq && dentro(mx, my, _ex, 30 - _vb, _ew, 18) && !popup_id && !instance_exists(obj_edit_menu))
pest_dibujar(spr_nm_tabs_small, (pestana == 3) ? 1 : 0, cx + _ex, cy - _vb + 30, _ew, 1, hov_star ? make_colour_rgb(205, 215, 215) : c_white)
draw_sprite(spr_nm_search_icon, (pestana == 3) ? 1 : 0, cx + _ex + _ew div 2 - 9, cy - _vb + 31)
draw_set_halign(fa_left); draw_set_valign(fa_top)

// --- Columna izquierda ---
draw_sprite(spr_nm_search_id_bn, dentro(mx, my, -global.vdx, 96, 29, 34) ? 1 : 0, cx - global.vdx, cy + 96)
if (pantalla == "busqueda")
    draw_sprite(spr_nm_search_button, 0, cx - global.vdx, cy + 139)
else
    draw_sprite(spr_nm_refresh, dentro(mx, my, -global.vdx, 136, 29, 34) ? 1 : 0, cx - global.vdx, cy + 136)
draw_sprite(global.hd ? spr_nm_volver : spr_back_button_white, 0, cx + 5 - global.vdx, cy + 185 + _vb)   // en HD, con el planeta de la 5.0.0

// --- Ventana IDENTIFICADOR ---
if (popup_id)
{
    draw_set_alpha(0.6); draw_set_color(make_colour_rgb(0, 20, 60))
    draw_rectangle(cx - global.vdx, cy - global.vdy, cx + 384 + global.vdx, cy + 216 + global.vdy, false)
    draw_set_alpha(1)
    draw_set_color(c_white); draw_set_halign(fa_center)
    draw_text(cx + 184, cy + 56, txt.identificador)
    draw_set_halign(fa_left)
    draw_sprite(spr_sid_inputs, 0, cx + 107, cy + 72)
    draw_set_color(c_black)
    var cur = ((current_time div 500) mod 2 == 0) ? "|" : ""
    draw_text(cx + 111, cy + 75, id_texto + cur)
    draw_sprite(spr_sid_search, dentro(mx, my, 254, 72, 21, 18) ? 1 : 0, cx + 254, cy + 72)
    draw_sprite(spr_button_close, 0, cx + 358 + floor(global.vdx), cy + 11 - _vb)
}
draw_set_color(c_white)

// Android TV: guardar las zonas de botón vistas en este dibujado (sin las que están dentro de otra,
// como el perfil dentro de la tarjeta de un nivel: ese solo se elige al abrir el nivel)
tv_guardar_zonas(cx, cy)
