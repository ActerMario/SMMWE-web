/// @description Ratón, teclas y paso de cada pantalla
var _vx = vista_x() + global.vdx, _vy = vista_y() + global.vdy
var mx = mouse_x - _vx, my = mouse_y - _vy
var clic = mouse_check_button_pressed(mb_left)
if (!visto) exit   // todavía está llegando (obj_sm_paso)
if (lista_t < 15) lista_t++
if (mezcla_t > 0)
{
    mezcla_t++
    if (mezcla_t >= 45 && is_struct(lista_pend))
    {
        cargando = false
        sel = 0; sel_t = 0; lista_pos = 1 - lista_pos; lista_gira = array_create(10, 0)   // (al recargar cambian de sitio)
        lista = lista_pend.ok ? lista_pend.worlds : []
        mensaje = lista_pend.ok ? ((array_length(lista) == 0) ? txt.nadie : "") : online_error_text(lista_pend.error)
        lista_pend = undefined
        mezcla_t = 0
        lista_t = 0
        primera = false
    }
    else mezcla_t = min(mezcla_t, 60)
}
if (keyboard_check_pressed(vk_escape) && modo == "lista" && !cargando) { snd3dw_play(snd_back, 0, false); al_menu(); exit }
var _bloqueo = (instance_exists(obj_edit_menu) || instance_exists(obj_settings_panel) || instance_exists(obj_iname_control) || instance_exists(obj_ventana_verificar) || instance_exists(obj_profile))
if (_bloqueo || bloqueado_antes)
{
    bloqueado_antes = _bloqueo
    hover = ""
    ed_traza = -1
    exit
}
hover = ""
for (var _i = 0; _i < array_length(zonas); _i++)   // (manda la última dibujada, que es la que está encima)
{
    var _z = zonas[_i]
    if (dentro(mx, my, _z[1], _z[2], _z[3], _z[4])) hover = _z[0]
}
if (hover != hover_antes && hover != "" && hover != "nada")
{
    var _sm = snd_panel_right_move, _p2 = string_copy(hover, 1, 2)
    if (modo == "editor")
    {
        if (_p2 == "t_" || _p2 == "g_" || _p2 == "l_") _sm = snd_pass_carditems
        else if (hover == "mundos" || hover == "entorno" || hover == "vidas" || _p2 == "e_" || _p2 == "m_") _sm = snd_panel_izquierdo_move
        else if (hover == "campo" || hover == "globo" || hover == "fuera") _sm = -1
    }
    if (_sm != -1) { snd3dw_stop(_sm); snd3dw_play(_sm, 0, false) }
}
hover_antes = hover
if (clic && hover == "menu") { snd3dw_play(snd_abrir_menu, 0, false); instance_create(_vx, _vy, obj_edit_menu); exit }

switch (modo)
{
    // ------------------------------------------------ Lista de planetas
    case "lista":
        if (sel_t < 20) sel_t++
        if (cargando) break
        if (keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("R"))) gira(1)
        if (keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("L"))) gira(-1)
        if (!clic || hover == "") break
        if (hover == "volver") { snd3dw_play(snd_back, 0, false); al_menu(); exit }
        else if (hover == "sig") gira(1)
        else if (hover == "ant") gira(-1)
        else if (hover == "mezcla") { snd3dw_play(snd_aceptar, 0, false); mezcla_t = 1; lista_pend = undefined; pide_lista() }
        else if (hover == "perfil")
        {
            snd3dw_play(snd_aceptar, 0, false); pon_musica(-1); musica_menus()
            global.sm_activo = 0
            with (obj_online_mundo) { perfil_de = ""; perfil_volver = "hub"; perfil_desde_hub = true; pantalla = "perfil"; perfil = undefined; perfil_pestana(0) }
            instance_destroy(); exit
        }
        else if (string_copy(hover, 1, 1) == "p") { var _pn = real(string_delete(hover, 1, 1)); if (_pn != sel) gira(_pn - sel) }
        else if (hover == "jugar" && sel < array_length(lista))
        {
            snd3dw_play(snd_aceptar, 0, false)
            cargando = true
            mensaje = ""
            req_mundo = online_request("GET", "/api/worlds/" + lista[sel].code + "?play=1", undefined)
        }
        break
    // ------------------------------------------------ Mundobot
    case "robot":
        if (ro_boca > 0)
        {
            ro_boca--
            if (ro_modo != "" && ro_boca == 0) { cambia(ed_abre); ro_modo = "" }   // guardado: de vuelta al editor
            break
        }
        if (ro_modo != "" && keyboard_check_pressed(vk_escape)) { snd3dw_play(snd_back, 0, false); cambia(ed_abre); break }
        if (!clic) break
        if (ro_modo != "")
        {
            if (string_copy(hover, 1, 1) != "h") break
            ro_sel = real(string_delete(hover, 1, 1))
            var _hu = global.sm_guardado.huecos[ro_sel]
            if (ro_modo == "guardar")
            {
                if (is_struct(_hu)) pregunta(txt.pisa, function() { ed_en_hueco(ro_sel) })
                else ed_en_hueco(ro_sel)
            }
            else if (!is_struct(_hu)) { snd3dw_play(snd_back, 0, false); scr_toast(1, txt.vacia) }
            else
            {
                snd3dw_play(snd_aceptar, 0, false)
                global.sm_edit = sm_copia(_hu)
                ed_hueco = ro_sel
                ed_guarda()
                ro_boca = 40
            }
            break
        }
        if (ro_hueco < 0)
        {
            if (string_copy(hover, 1, 1) == "h") { ro_hueco = real(string_delete(hover, 1, 1)); snd3dw_play(snd_abrir_menu, 0, false) }
            break
        }
        var _g = global.sm_guardado
        if (hover == "cerrar") { ro_hueco = -1; snd3dw_play(snd_back, 0, false) }
        else if (hover == "guardar")
        {
            var _ac = function() {
                global.sm_guardado.huecos[ro_hueco] = sm_copia(global.sm_guardado.edit)
                sm_escribir()
                ro_hueco = -1
                ro_boca = 40
                snd3dw_play(snd_aceptar, 0, false)
                scr_toast(0, txt.guardado)
            }
            if (!is_struct(_g.edit)) _g.edit = sm_nuevo()
            if (is_struct(_g.huecos[ro_hueco])) pregunta(txt.pisa, _ac)
            else _ac()
        }
        else if (hover == "cargar")
        {
            snd3dw_play(snd_aceptar, 0, false)
            ro_boca = 40
            global.sm_edit = sm_copia(_g.huecos[ro_hueco])
            ed_hueco = ro_hueco
            ed_guarda()
            cambia(ed_abre)
        }
        else if (hover == "borrar")
            pregunta(txt.borra_hueco, function() {
                global.sm_guardado.huecos[ro_hueco] = 0
                sm_escribir()
                ro_hueco = -1
                snd3dw_play(snd_back, 0, false)
            })
        else if (hover == "jugar")
        {
            snd3dw_play(snd_aceptar, 0, false)
            cambia(function() { jugar_mundo(sm_copia(global.sm_guardado.huecos[ro_hueco]), "h" + string(ro_hueco), "robot", global.online_user) })
        }
        else if (hover == "publicar")
        {
            var _f = sm_falta_todo(_g.huecos[ro_hueco])
            if (_f != "") { snd3dw_play(snd_back, 0, false); scr_toast(1, _f); break }
            _f = sm_local(_g.huecos[ro_hueco])
            if (_f != "") { snd3dw_play(snd_back, 0, false); scr_toast(1, tr("Antes de publicar el mundo, sube este nivel: ", "Upload this course before the world: ", "Antes de publicar o mundo, envia este nível: ", "Prima di pubblicare il mondo, carica questo livello: ", "发布世界前请先上传此关卡：") + _f); break }
            if (!online_logged_in()) { snd3dw_play(snd_abrir_menu, 0, false); instance_create(_vx + 112, _vy + 12, obj_iname_control2); break }
            if (cargando) break
            snd3dw_play(snd_aceptar, 0, false)
            cargando = true
            req_pub = online_request("POST", "/api/worlds", { data: json_stringify(_g.huecos[ro_hueco]) })
        }
        break
    // ------------------------------------------------ Editor
    case "editor":
        var _w = ed_mundo()
        if (ed_panel != ed_pan_ant)   // se abre o se cierra una ventana de la barra
        {
            ed_pnl_abre = (ed_panel != "")
            if (ed_pnl_abre) ed_pnl = ed_panel
            ed_pnl_t = current_time
            if (ed_panel == "guardar") ed_son(snd_open_guardabot)
            else if (ed_pan_ant == "guardar") ed_son(snd_close_guardabot)
            else ed_son(ed_pnl_abre ? snd_panel_open : snd_panel_close)
            ed_pan_ant = ed_panel
        }
        if (current_time - pase_t < 417) break   // llegando de probarlo
        if (ed_jt > 0)   // la claqueta golpea y se entra a jugar
        {
            if (global.hd && current_time - ed_jt < 330) break
            ed_jt = 0
            ed_guarda()
            global.sm_dat = sm_copia(global.sm_edit)
            global.sm_cod = "edit"
            global.sm_origen = "editor"
            global.sm_autor = global.online_user
            global.sm_prog = sm_prog_nuevo(global.sm_dat)
            global.sm_prog.w = ed_w
            global.lives = global.sm_prog.vidas
            al_mapa()   // directo, sin fundido: el mapa crece hasta su sitio
            pase_t = current_time
            break
        }
        // Con la goma elegida, o mientras se aprieta el botón derecho, el cursor es la goma, como en Crear
        var _gder = ed_der || (mouse_check_button(mb_right) && ed_panel == "" && ed_globo < 0 && ed_elige < 0), _gcur = ed_goma || _gder
        if (_gcur != ed_goma_c)
        {
            ed_goma_c = _gcur
            ed_goma_n = 0
            ed_goma_f = 0
            if (!_gcur) with (obj_cursor) event_user(0)
        }
        if (_gcur) with (obj_cursor) { cursor = spr_cursor_clean; i_index = (_gder || mouse_check_button(mb_left)) ? 1 : 0 }
        if (ed_elige >= 0) { elg_paso(mx, my, clic); break }   // elegir el nivel de una casilla
        // Cohete: hay que mantenerlo pulsado hasta que acabe la cuenta atrás
        if (ed_cohete > 0)
        {
            if (!mouse_check_button(mb_left) || hover != "cohete") { ed_cohete = 0; snd3dw_stop(snd_rocket_count); break }
            ed_cohete += 0.15
            if (ed_cohete >= 11.85)
            {
                ed_cohete = 0
                snd3dw_stop(snd_rocket_count)
                snd3dw_play(snd_rocket_go, 0, false)
                ed_humo_t = current_time
                ed_apunta()
                global.sm_edit.w[ed_w] = sm_mundo_nuevo(_w.t)
                ed_guarda()
            }
            break
        }
        // Un mundo pulsado en la ventana: soltar lo abre, arrastrar lo cambia de orden y mantener lo borra
        if (ed_arr >= 0)
        {
            var _nw = array_length(global.sm_edit.w)
            if (abs(mx - ed_arr_x) > 8) { ed_arr_m = true; snd3dw_stop(snd_rocket_count) }
            if (mouse_check_button(mb_left))
            {
                if (ed_arr_m || _nw < 2) break
                ed_arr_t++
                if (ed_arr_t == 20) snd3dw_play(snd_rocket_count, 0, false)
                if (ed_arr_t >= 99)
                {
                    snd3dw_stop(snd_rocket_count)
                    snd3dw_play(snd_rocket_go, 0, false)
                    ed_apunta()
                    array_delete(global.sm_edit.w, ed_arr, 1)
                    if (ed_w > ed_arr || ed_w >= _nw - 1) ed_w = max(0, ed_w - 1)
                    ed_arr = -1
                    musica_mapa(ed_mundo().t)
                    ed_guarda()
                }
                break
            }
            snd3dw_stop(snd_rocket_count)
            if (ed_arr_m)
            {
                var _a = clamp(floor((mx + floor(global.vdx) - 57.6) / 33.6), 0, _nw - 1), _q = global.sm_edit.w[ed_arr]
                if (_a != ed_arr)
                {
                    ed_apunta()
                    array_delete(global.sm_edit.w, ed_arr, 1)
                    array_insert(global.sm_edit.w, _a, _q)
                    if (ed_w == ed_arr) ed_w = _a
                    else if (ed_arr < ed_w && _a >= ed_w) ed_w--
                    else if (ed_arr > ed_w && _a <= ed_w) ed_w++
                    ed_guarda()
                }
                ed_son(snd_mario_add)
            }
            else if (ed_arr_t < 20) { ed_w = ed_arr; musica_mapa(ed_mundo().t); ed_son(snd_select_tile) }
            ed_arr = -1
            break
        }
        var _cel = ed_celda(mx, my)
        // Una carta de arriba: soltarla en el mapa la coloca (y si solo se toca, queda elegida)
        if (ed_saca >= 0)
        {
            if (!ed_saca_va && my > 30 - floor(global.vdy) && point_distance(mx, my, ed_saca_x, ed_saca_y) > 6) { ed_saca_va = true; ed_son(snd_drag) }
            if (mouse_check_button(mb_left)) break
            if (ed_saca_va)
            {
                var _bien = false
                ed_apunta()
                if (_cel >= 0 && dentro(mx, my, 40 - floor(global.vdx), 31 - floor(global.vdy), 306 + 2 * floor(global.vdx), 190 + 2 * floor(global.vdy)))
                {
                    // encima de un camino se cambia por el nuevo
                    if (ed_tool >= 3 && ed_tool < 10 && _w.c[_cel] == "-" && _w.h[_cel] == 0) { _w.c[_cel] = "."; _w.m[_cel] = 0; if (ed_tool == 3) _w.g[_cel] = "~" }
                    _bien = ed_pon(_cel)
                    sm_orienta(_w)
                }
                if (_bien) ed_son((ed_tool < 3) ? snd_colocar_objectos : snd_mario_add)
                else { ed_son(snd_wrong); global.sm_edit = json_parse(array_pop(ed_atras)) }
                ed_guarda()
            }
            ed_saca = -1
            ed_saca_va = false
            break
        }
        // Globo abierto: sus botones, o fuera para cerrarlo
        if (ed_globo >= 0)
        {
            if (mouse_check_button_pressed(mb_right) || keyboard_check_pressed(vk_escape)) { ed_globo = -1; ed_son(snd_panel_close); break }
            if (!clic || hover == "globo") break
            var _c = _w.c[ed_globo], _n = _w.n[ed_globo], _g = ed_globo
            if (hover == "gb_cambia") { ed_globo = -1; elg_abre(_g); break }
            if (hover == "gb_quita") { ed_apunta(); _w.n[_g] = 0; ed_guarda(); ed_son(snd_erase_clean); break }
            if (string_copy(hover, 1, 2) == "g_")
            {
                var _q = real(string_delete(hover, 1, 2))
                ed_apunta()
                if (_c == "c") { if (is_struct(_n)) _n.i = _q }
                else if (_c == "G") _w.go = _q
                else _w.c[_g] = chr(ord("K") + _q)
                ed_guarda()
                ed_son(snd_cambio_objecto)
                break
            }
            ed_globo = -1
            ed_son(snd_panel_close)
            break
        }
        // Trazo en marcha (con el botón derecho siempre se borra)
        if (ed_traza >= 0 || ed_coge >= 0)
        {
            if (ed_traza >= 0 && _cel >= 0 && _cel != ed_traza)
            {
                // de casilla en casilla, aunque el ratón vaya rápido
                for (var _n = 0; _n < 12 && ed_traza != _cel; _n++)
                {
                    var _ddx = (_cel mod 7) - (ed_traza mod 7), _ddy = (_cel div 7) - (ed_traza div 7), _d
                    if (abs(_ddx) >= abs(_ddy)) _d = (_ddx > 0) ? 1 : 3
                    else _d = (_ddy > 0) ? 2 : 0
                    ed_traza = sm_lado(ed_traza, _d)
                    if (ed_goma || ed_der) { if (ed_vacia(ed_traza)) ed_son(snd_erase_clean) }
                    else if (ed_pon(ed_traza)) ed_son(snd_mario_add)
                }
            }
            if (!mouse_check_button(ed_der ? mb_right : mb_left))
            {
                if (ed_coge >= 0)
                {
                    if (_cel == ed_coge) ed_toca(_cel)
                    else if (_cel >= 0) { if (ed_mover(ed_coge, _cel)) ed_son(snd_mario_add); else ed_son(snd_wrong) }
                }
                ed_traza = -1
                ed_coge = -1
                ed_der = false
                if (array_length(ed_atras) > 0) if (ed_atras[array_length(ed_atras) - 1] == json_stringify(global.sm_edit)) array_pop(ed_atras)   // no ha cambiado nada
                ed_guarda()
            }
            break
        }
        if (keyboard_check(vk_control) && keyboard_check_pressed(ord("Z"))) ed_deshace()
        if (mouse_check_button_pressed(mb_right) && hover == "campo" && _cel >= 0 && ed_panel == "")
        {
            ed_apunta()
            ed_der = true
            ed_traza = _cel
            if (ed_vacia(_cel)) ed_son(snd_erase_clean)
            break
        }
        // Vidas: mantener pulsado sigue contando
        if ((hover == "v+" || hover == "v-") && ed_panel == "vidas" && mouse_check_button(mb_left))
        {
            if (clic || (ed_rep > 24 && ed_rep mod 4 == 0))
            {
                var _v0 = global.sm_edit.vidas
                global.sm_edit.vidas = clamp(_v0 + ((hover == "v+") ? 1 : -1), SM_VIDAS_MIN, 99)
                if (_v0 != global.sm_edit.vidas) ed_son((hover == "v+") ? snd_timeup : snd_timedown)
                ed_guarda()
            }
            ed_rep = clic ? 1 : ed_rep + 1
            break
        }
        ed_rep = 0
        if (!clic) break
        if (hover == "" || hover == "campo")
        {
            if (ed_panel != "") { ed_panel = ""; break }
            if (_cel < 0) break
            ed_apunta()
            if (ed_goma) { ed_traza = _cel; if (ed_vacia(_cel)) ed_son(snd_erase_clean) }
            else if (ed_tool < 3 && sm_sitio(_w, _cel))
            {
                if (ed_pon(_cel)) { ed_son(snd_colocar_objectos); ed_guarda() }
                else { ed_son(snd_wrong); array_pop(ed_atras) }
            }
            // En tierra sin nada encima, las piezas se colocan; solo con Hierba se cambia su adorno
            else if (_w.c[_cel] != "." || _w.h[_cel] != 0 || (_w.g[_cel] != "~" && ed_tool < 4)) { ed_coge = _cel; ed_son(snd_move_object) }
            else if (ed_pon(_cel))
            {
                ed_son(snd_mario_add)
                if (ed_tool == 10) ed_guarda()   // las colinas, de una en una
                else ed_traza = _cel
            }
            else { array_pop(ed_atras); ed_son(snd_wrong) }
            break
        }
        if (string_copy(hover, 1, 2) == "t_")
        {
            ed_tool = real(string_delete(hover, 1, 2))
            ed_goma = false
            ed_panel = ""
            ed_saca = ed_tool
            ed_saca_va = false
            ed_saca_x = mx
            ed_saca_y = my
            ed_son(snd_select_tile)
            break
        }
        if (string_copy(hover, 1, 4) == "bar_")
        {
            var _q = real(string_delete(hover, 1, 4))
            ed_barra[_q] = 1 - ed_barra[_q]
            ed_son(snd_close_palette2)
            break
        }
        if (string_copy(hover, 1, 2) == "e_")
        {
            var _te = real(string_delete(hover, 1, 2))
            if (_te == _w.t) break
            ed_apunta(); _w.t = _te; ed_te = _te; ed_te_t = current_time; musica_mapa(_te); ed_guarda(); ed_son(snd_seleccion_entorno1)
            break
        }
        if (string_copy(hover, 1, 2) == "m_")
        {
            var _m = real(string_delete(hover, 1, 2))
            if (_m < array_length(global.sm_edit.w)) { ed_arr = _m; ed_arr_x = mx; ed_arr_t = 0; ed_arr_m = false; break }
            ed_apunta()
            array_push(global.sm_edit.w, sm_mundo_nuevo(0))
            ed_w = _m
            musica_mapa(0)
            ed_guarda()
            ed_son(snd_colocar_objectos)
            break
        }
        switch (hover)
        {
            case "mundos": case "entorno": case "vidas": ed_panel = (ed_panel == hover) ? "" : hover; break
            case "robot": ed_panel = (ed_panel == "guardar") ? "" : "guardar"; break
            case "panel_x": case "panel_ok": ed_panel = ""; break
            case "g_nuevo": snd3dw_play(snd_aceptar, 0, false); ed_robot("guardar"); break
            case "g_cargar": snd3dw_play(snd_aceptar, 0, false); ed_robot("cargar"); break
            case "g_cambios": ed_en_hueco(ed_hueco); ro_boca = 0; ed_panel = ""; break
            case "goma": ed_goma = !ed_goma; ed_goma_n = 0; ed_goma_f = 0; ed_panel = ""; ed_son(snd_select_tile); break
            case "deshacer": ed_deshace(); break
            case "cohete": ed_cohete = 0.15; ed_panel = ""; snd3dw_play(snd_rocket_count, 0, false); break
            case "jugar":   // como la claqueta de los niveles: a probarlo ya, desde el mundo en el que se está
                ed_panel = ""
                ed_jt = current_time
                ed_son(snd_play_start_create)
                break
        }
        break
    // ------------------------------------------------ Título
    case "titulo":
        if (!clic) break
        if (hover == "volver") { snd3dw_play(snd_back, 0, false); cambia(sal_partida) }
        else if (hover == "nueva") { snd3dw_play(snd_letsgo, 0, false); empieza(true) }
        else if (hover == "continuar") { snd3dw_play(snd_letsgo, 0, false); empieza(false) }
        else if (hover == "gusta" && global.sm_origen == "net" && !sm_gusta)
        {
            if (!online_logged_in()) { snd3dw_play(snd_abrir_menu, 0, false); instance_create(_vx + 112, _vy + 12, obj_iname_control2); break }
            sm_gusta = true
            sm_likes++
            snd3dw_play(snd_aceptar, 0, false)
            online_request("POST", "/api/worlds/" + global.sm_cod + "/like", {})
        }
        break
    // ------------------------------------------------ Mapa
    case "mapa":
        if (map_jt > 0)   // la claqueta de Editar: golpea y se vuelve a crear
        {
            if (global.hd && current_time - map_jt < 330) break
            map_jt = 0
            sal_partida()
            pase_t = current_time
            break
        }
        if (current_time - pase_t < 417) break
        if (muestra > 0) { muestra--; if (clic) muestra = 0; break }
        if (espera_jugar > 0) { espera_jugar--; if (espera_jugar == 0) { espera_jugar = -1; cambia(al_nivel) } break }
        if (cargando) break
        if (salto_t >= 0)
        {
            salto_t++
            if (salto_t >= 16) { salto_t = -1; sube = salto_a }
            break
        }
        if (tubo_t >= 0)
        {
            tubo_t++
            if (tubo_t == 30)
            {
                global.sm_prog.pos = tubo_i
                jx = tubo_i mod 7
                jy = tubo_i div 7
                sm_guardar_partida()
            }
            else if (tubo_t >= 60) tubo_t = -1
            break
        }
        if (array_length(cola) > 0)
        {
            if (sube == 1) { salto_t = 0; salto_a = 0; break }   // primero se baja del tubo
            var _a = global.sm_prog.pos, _b = cola[0], _tx = _b mod 7, _ty = _b div 7
            if (_tx > _a mod 7) jd = 1
            else if (_tx < _a mod 7) jd = 3
            else if (_ty > _a div 7) jd = 2
            else jd = 0
            var _v = 1.5 / 48
            jquieto = 0; jbaile = -1
            jx += clamp(_tx - jx, -_v, _v)
            jy += clamp(_ty - jy, -_v, _v)
            jpaso++
            if (abs(jx - _tx) < 0.001 && abs(jy - _ty) < 0.001)
            {
                jx = _tx; jy = _ty
                global.sm_prog.pos = _b
                array_delete(cola, 0, 1)
                if (array_length(cola) == 0 && sm_para(global.sm_dat.w[global.sm_prog.w], _b)) { snd3dw_play(snd_mwc_paso, 0, false); jsuelta = true }
                if (array_length(cola) == 0) jd = 2
                if (array_length(cola) == 0 && global.sm_dat.w[global.sm_prog.w].c[_b] == "P") { salto_t = 0; salto_a = 1 }
            }
            break
        }
        // Parado un rato, baila
        if (jbaile < 0) { jquieto++; if (jquieto > 300) { jbaile = irandom(2); jbaile_t = 0 } }
        else { jbaile_t++; if (jbaile_t >= ((jbaile == 0) ? 240 : 60)) { jbaile = -1; jquieto = 60 } }
        if (jsuelta)   // en cada casilla se para, aunque se siga apretando
        {
            jsuelta = (keyboard_check(vk_up) || keyboard_check(ord("W")) || keyboard_check(vk_right) || keyboard_check(ord("D")) || keyboard_check(vk_down) || keyboard_check(ord("S")) || keyboard_check(vk_left) || keyboard_check(ord("A")))
            if (jsuelta && !clic) break
        }
        else if (keyboard_check(vk_up) || keyboard_check(ord("W"))) anda(0)
        else if (keyboard_check(vk_right) || keyboard_check(ord("D"))) anda(1)
        else if (keyboard_check(vk_down) || keyboard_check(ord("S"))) anda(2)
        else if (keyboard_check(vk_left) || keyboard_check(ord("A"))) anda(3)
        else if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space)) usa()
        if (!clic || cargando) break
        if (hover == "salir") { sale_mapa(); break }
        else if (hover == "usa") usa()
        else
        {
            var _cx = floor((mx - MX) / 40), _cy = floor((my - MY) / 40)
            if (_cx >= 0 && _cy >= 0 && _cx < 7 && _cy < 4)
            {
                if (_cy * 7 + _cx == global.sm_prog.pos) usa()
                else va_a(_cy * 7 + _cx)
            }
        }
        break
    // ------------------------------------------------ Casas de Toad
    case "casa":
        mg_paso(clic || keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_enter))
        break
    // ------------------------------------------------ Final
    case "fin":
        if (current_time - t0 > 2500 && (clic || keyboard_check_pressed(vk_enter)))
        {
            t0 = current_time + 99999
            snd3dw_play(snd_aceptar, 0, false)
            cambia(sal_partida)
        }
        break
}
