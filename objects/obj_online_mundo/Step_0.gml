// El Mii grande se gira arrastrándolo; mientras se edita suena la música del Canal Mii
m3_girar_paso(is_undefined(fundido_pend) && !bloqueado_antes && !instance_exists(obj_edit_menu))
mii_musica(pantalla == "maker" && maker_sel == "mii")
tv_rueda = tv_rueda_pend; tv_rueda_pend = 0   // Android TV: bajar/subir la lista con el mando
// En la sala de Multijugador local los mandos no se convierten en teclas (obj_persistent):
// así el teclado y cada mando son jugadores distintos
global.mj_sala = ((pantalla == "mj_local" || pantalla == "mj_niveles") && !mj_red_niv)
// Multijugador en red: el anfitrión ha empezado un nivel; todos lo descargan y empiezan (Other_62)
if (!is_undefined(global.mp_empezar) && req_datos == -1)
{
    var _e = global.mp_empezar
    global.mp_empezar = undefined
    if (!is_undefined(global.mp_sala))
    {
        sel = is_struct(_e.info) ? _e.info : { name: "", author: "", likes: 0, plays: 0, tag1: 0, tag2: 0, style: 0 }
        sel.code = _e.nivel
        mj_pend_red = _e
        red_cargando = true
        // Antes de empezar se presentan los jugadores durante 5 segundos
        red_presenta_jug = global.mp_sala.jugadores
        red_presenta_t = current_time
        red_datos_pend = undefined
        pantalla = "red_presenta"
        accion_datos = "jugar"
        reintentos_datos = 0
        req_datos = online_request("GET", "/api/levels/" + _e.nivel + "/data?play=1", undefined)
    }
}
if (global.mp_error != "")
{
    snd3dw_stop(snd_wrong); snd3dw_play(snd_wrong, 0, false)
    scr_toast(1, red_error_txt(global.mp_error))
    global.mp_error = ""
    if (is_undefined(global.mp_sala) && (pantalla == "red_sala" || pantalla == "red_busca")) pantalla = "red"
}
// El menú principal (botón amarillo) bloquea esta pantalla mientras está abierto, y también el
// paso en que se cierra: su botón de cerrar está encima del amarillo y ese clic lo volvería a abrir
// Durante el fundido no se puede tocar nada; cuando la pantalla ya está negra se cambia de
// pantalla y empieza a aparecer
if (!is_undefined(fundido_pend))
{
    if (obj_persistent.done >= 1 && global.sf_carga == 0)
    {
        var _f = fundido_pend
        fundido_pend = undefined
        _f()
        with (obj_persistent) { mode = 0; done = 0 }
    }
    exit
}
lis_paso()
det_x = 63
// La ficha del nivel abierta desde tu ficha de creador va un poco más arriba (para caber en el marco)
det_y = (pantalla == "detalle" && (volver_a == "perfil" || volver_a == "amigos")) ? 41 : 49
// Notificaciones de amigos: se miran cada 30 s mientras hay sesión
if (online_logged_in() && current_time > notifs_t && req_notifs == -1) pedir_notifs()
// El Desafío de Mario Sin Fin (obj_sinfin) tiene su propia pantalla
if (pantalla == "sinfin" || pantalla == "supermundo")
    exit
var _bloqueo = (instance_exists(obj_edit_menu) || (instance_exists(obj_nm_reportar) || instance_exists(obj_comentarios)) || instance_exists(obj_ventana_verificar) || instance_exists(obj_iname_control) || instance_exists(obj_settings_panel) || instance_exists(obj_comentarios))
if (_bloqueo || bloqueado_antes)
{
    bloqueado_antes = _bloqueo
    exit
}

var cx = camera_get_view_x(view_get_camera(0))
var cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx, my = mouse_y - cy
var _vb = floor(global.vdy)   // lo que se ve de más por arriba y por abajo (4:3 y ventanas altas): cada cosa, a su borde
var clic = mouse_check_button_pressed(mb_left)
if (_vb != vb_antes)   // si cambia el alto de la ventana, las listas no se quedan pasadas de largo
{
    vb_antes = _vb
    form_scroll = clamp(form_scroll, 0, max(0, form_scroll_max - 2 * _vb))
    if (pantalla == "lista") scroll = clamp(scroll, 0, lis_max(array_length(niveles), 160 + 2 * _vb))
    clasif_scroll = clamp(clasif_scroll, 0, max(0, array_length(clasif) * 30 - 150 - 2 * _vb))
}

// En Android, al entrar en un campo de texto se abre el cuadro de texto del sistema (como al iniciar
// sesión o al poner el nombre de un nivel); lo que se escriba llega en el evento Async Diálogo (Other_63)
if (foco != foco_antes)
{
    foco_antes = foco
    if (foco != "" && teclado_movil())
    {
        peticion_foco = foco
        peticion_texto = get_string_async(titulo_campo(foco), keyboard_string)
    }
}
// --- Escritura en campos de texto (búsqueda e identificador) ---
if (foco != "")
{
    if (keyboard_check_pressed(vk_space) && (foco == "id" || foco == "amigo_id"))
    {
        // Como en el original: espacio pega lo copiado
        keyboard_string = string_replace_all(keyboard_string, " ", "")
        if clipboard_has_text()
            keyboard_string += string_trim(clipboard_get_text())
    }
    texto_al_campo()
}

// --- Ventana IDENTIFICADOR ---
if (popup_id)
{
    var _ok = keyboard_check_pressed(vk_enter)
    if (clic)
    {
        if dentro(mx, my, 358 + floor(global.vdx), 11 - _vb, 15, 15) { popup_id = false; foco = ""; snd3dw_play(snd_back, 0, false) }
        else if dentro(mx, my, 254, 72, 21, 18) _ok = true
        else if dentro(mx, my, 107, 72, 146, 18) { foco = "id"; keyboard_string = id_texto }
    }
    if keyboard_check_pressed(vk_escape) { popup_id = false; foco = "" }
    if (_ok && id_texto != "")
    {
        snd3dw_play(snd_aceptar, 0, false)
        popup_id = false
        foco = ""
        pestana = 3
        abrir_por_id(id_texto)
    }
    exit
}

// --- Menú de Niveles Mundiales (como en Mario Maker 2) ---
if (pantalla == "hub")
{
    if keyboard_check_pressed(vk_escape) { snd3dw_play(snd_back, 0, false); room_goto(rm_title); exit }
    // Sonido al pasar el ratón por un botón (el mismo que los botones del menú del editor)
    var _hh = ""
    if (!popup_id && !instance_exists(obj_edit_menu))
    {
        if dentro(mx, my, 361 + global.vdx, 4 - _vb, 21, 22) _hh = "menu"
        else if dentro(mx, my, 4 - global.vdx, 4 - _vb, 24, 24) _hh = "icono"
        else if dentro(mx, my, 61, 38 - hub_sep(), 128, 38) _hh = "explorar"
        else if dentro(mx, my, 195, 38 - hub_sep(), 128, 38) _hh = "clasif"
        else if dentro(mx, my, 61, 141 + hub_sep(), 128, 38) _hh = "multi"
        else if dentro(mx, my, 195, 141 + hub_sep(), 128, 38) _hh = "sinfin"
        else if dentro(mx, my, 336 + global.vdx, 42 - hub_sep(), 48, 27) _hh = "id"
        else if dentro(mx, my, -global.vdx, 42 - hub_sep(), 48, 27) _hh = "amigos"
        else if dentro(mx, my, 340 + global.vdx, 100, 44, 76) _hh = "maker"
        else if dentro(mx, my, 8 - global.vdx, 157 + floor(global.vdy), 48, 48) _hh = "super"
        else if dentro(mx, my, 112, 187 + floor(global.vdy), 160, 22) _hh = "ninji"
    }
    if (_hh != hub_hover && _hh != "")
    {
        snd3dw_stop(snd_panel_right_move)
        snd3dw_play(snd_panel_right_move, 0, false)
    }
    hub_hover = _hh
    if (!clic) exit
    if (_hh == "menu") { snd3dw_play(snd_abrir_menu, 0, false); instance_create(cx, cy, obj_edit_menu); exit }
    // Tu icono y el panel Maker necesitan sesión (si no, se abre la de iniciar sesión)
    if ((_hh == "icono" || _hh == "maker" || _hh == "amigos") && !online_logged_in())
    {
        snd3dw_play(snd_abrir_menu, 0, false)
        instance_create(cx + 112, cy + 12, obj_iname_control2)
        exit
    }
    // Amigos, solicitudes y notificaciones (encima del menú, sin fundido)
    if (_hh == "amigos")
    {
        snd3dw_play(snd_aceptar, 0, false)
        abrir_amigos((is_struct(notifs) && notifs.unseen > 0) ? 2 : 0)
        exit
    }
    if (_hh == "icono")
    {
        snd3dw_play(snd_aceptar, 0, false)
        perfil_de = ""
        perfil_volver = "hub"
        perfil_desde_hub = true
        pantalla = "perfil"; perfil = undefined; perfil_pestana(0)   // encima del menú: sin fundido
        exit
    }
    if (_hh == "maker")
    {
        snd3dw_play(snd_aceptar, 0, false)
        fundido(function() { pantalla = "maker"; maker_sel = ""; foco = "" })
        exit
    }
    if (_hh == "id")
    {
        snd3dw_play(snd_abrir_menu, 0, false)
        popup_id = true
        id_texto = ""
        foco = "id"
        keyboard_string = ""
        exit
    }
    if (_hh == "explorar") { snd3dw_play(snd_aceptar, 0, false); fundido(function() { cambiar_pestana(0) }); exit }
    if (_hh == "clasif")
    {
        snd3dw_play(snd_aceptar, 0, false)
        fundido(function() { pantalla = "clasif"; clasif_tab = 0; pedir_clasif() })
        exit
    }
    if (_hh == "ninji")
    {
        snd3dw_play(snd_aceptar, 0, false)
        fundido(function() { pantalla = "supermundo"; instance_create_depth(0, 0, depth - 1, obj_nj_menu) })   // a negro, como los demás
        exit
    }
    if (_hh == "super")
    {
        snd3dw_play(snd_aceptar, 0, false)
        global.sm_abrir = "lista"
        pantalla = "supermundo"
        with (instance_create_depth(0, 0, depth - 1, obj_supermundo)) visto = false
        sm_paso(true)   // con la animación de SMM2
        exit
    }
    // Multijugador (1.2.0; en 3.5.1 aquí estaba Juego Local, sin usar)
    if (_hh == "multi") { snd3dw_play(snd_aceptar, 0, false); fundido(function() { pantalla = "multi"; mj_hover = "" }); exit }
    if (_hh == "sinfin")
    {
        // Desafío de Mario Sin Fin (hace falta sesión para guardar el récord)
        if (!online_logged_in())
        {
            snd3dw_play(snd_abrir_menu, 0, false)
            instance_create(cx + 112, cy + 12, obj_iname_control2)
            exit
        }
        snd3dw_play(snd_aceptar, 0, false)
        // La partida está en la nube (3.6.0): en negro, con la carga roja abajo a la derecha, hasta que llega
        sinfin_nube_pedir()
        fundido(function() { pantalla = "sinfin"; instance_create_depth(0, 0, depth - 1, obj_sinfin) })
        exit
    }
    exit
}

// --- Amigos, solicitudes, notificaciones y chat (paso_amigos en Create) ---
if (pantalla == "amigos" || pantalla == "chat")
{
    paso_amigos(mx, my, clic)
    exit
}
// --- Nivel abierto desde una notificación: encima de la pantalla de amigos ---
if (pantalla == "detalle" && volver_a == "amigos")
{
    var _fuera = clic && !dentro(mx, my, det_x, det_y, 252, 167)
    if (keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 352, 5, 18, 18)) || _fuera)
    {
        snd3dw_play(snd_back, 0, false)
        pantalla = "amigos"
        exit
    }
    if (!clic) exit
}
// --- Ficha del creador (tu icono): resumen y listas de tus niveles ---
if (pantalla == "perfil")
{
    var _volver = keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 352, 5, 18, 18))   // volver está desactivado aquí
    if (_volver)
    {
        snd3dw_play(snd_back, 0, false)
        // Si se abrió desde el menú se cierra sin fundido (estaba encima); desde otra pantalla, con fundido
        if (perfil_desde_hub) { pantalla = perfil_volver; pestana = 0; if (perfil_volver == "amigos") pedir_amigos() }
        else fundido(function() { pantalla = "hub"; pestana = 0 })
        exit
    }
    if (perfil_tab == 0 && is_struct(perfil) && !variable_struct_exists(perfil, "error"))
    {
        perfil_t = clamp(perfil_t + (perfil_mas ? 1 : -1), 0, 8)
        var _q = pf_caja()
        if (clic && dentro(mx, my, _q[0] - _q[2] / 2, _q[1] - _q[3] / 2, _q[2], _q[3]))
        {
            perfil_mas = !perfil_mas
            snd3dw_play(snd_select_guardabot, 0, false)
            exit
        }
        // Jugar su supermundo
        if (clic && perfil_t == 0 && dentro(mx, my, 268, 146, 83, 22) && variable_struct_exists(perfil, "world") && is_struct(perfil.world))
        {
            snd3dw_play(snd_aceptar, 0, false)
            global.sm_abrir = "juega:" + perfil.world.code
            fundido(function() { pantalla = "supermundo"; instance_create_depth(0, 0, depth - 1, obj_supermundo) })
            exit
        }
    }
    if (perfil_tab > 0)
    {
        var _max = max(0, array_length(niveles) * card_paso - 160)
        var rueda = (mouse_wheel_down() - mouse_wheel_up() + tv_rueda)
        // Arrastrar con el dedo o el ratón (en el móvil no hay rueda)
        if (mouse_check_button(mb_left) && !clic && dentro(mx, my, 14, 40, 356, 169) && variable_instance_exists(id, "perfil_arr_y"))
        {
            perfil_scroll = clamp(perfil_scroll + (perfil_arr_y - my), 0, _max)
            if (abs(perfil_arr_y0 - my) > 4) perfil_arrastrado = true
        }
        perfil_arr_y = my
        if (clic) { perfil_arr_y0 = my; perfil_arrastrado = false }
        perfil_scroll = lista_rueda("perfil", perfil_scroll, rueda * 40, _max)
        // Al llegar abajo se pide la página siguiente
        if (!cargando && pagina < paginas - 1 && perfil_scroll >= _max - 10 && array_length(niveles) > 0)
        {
            pagina += 1
            pedir_lista(true)
        }
        // Abrir un nivel al soltar sin haber arrastrado
        if (mouse_check_button_released(mb_left) && !perfil_arrastrado && my > 40 && my < 208)
        {
            for (var i = 0; i < array_length(niveles); i++)
            {
                var _y0 = 46 + i * card_paso - perfil_scroll
                if dentro(mx, my, card_x, _y0, 252, 51)
                {
                    // Tu foto en tus niveles no hace nada; la de otro abre su ficha
                    if (tarjeta_foto(card_x, _y0, mx, my) && string_lower(niveles[i].author) != string_lower((perfil_de != "") ? perfil_de : global.online_user)) { abrir_perfil_de(niveles[i].author); exit }
                    snd3dw_play(snd_aceptar, 0, false)
                    sel = niveles[i]
                    volver_a = "perfil"
                    pantalla = "detalle"
                    exit
                }
            }
        }
    }
    if (!clic) exit
    for (var p = 0; p < 5; p++)
    {
        var _tp = perfil_tab_rect(p)
        if (p != perfil_tab && dentro(mx, my, _tp[0], 25, _tp[1], 14))
        {
            snd3dw_play(snd_select_guardabot, 0, false)
            perfil_pestana(p)
            exit
        }
    }
    exit
}

// --- Pantalla del creador (panel Maker): ropa, cara y nombre ---
if (pantalla == "maker")
{
    // Escribiendo el nombre: Intro lo manda, Escape lo deja
    if (foco == "maker_nombre")
    {
        if keyboard_check_pressed(vk_escape) { foco = ""; snd3dw_play(snd_back, 0, false); exit }
        if (keyboard_check_pressed(vk_enter) || (clic && !dentro(mx, my, 37, 190, 121, 17)))
        {
            foco = ""
            if (nombre_nuevo != "" && nombre_nuevo != global.online_user && req_nombre == -1)
                req_nombre = online_request("POST", "/api/me/name", { username: nombre_nuevo })
            exit
        }
        exit
    }
    // Barras para mover el estampado o el accesorio: se arrastra el tirador (o se pulsa en la barra o
    // en las flechas)
    var _ab = acc_barra()
    if (acc_arrastrando != "" && (!mouse_check_button(mb_left) || is_undefined(_ab))) { acc_arrastrando = ""; guardar_ropa() }
    if (!is_undefined(_ab) && foco == "")
    {
        if (clic && dentro(mx, my, _ab.vx - 7, _ab.v1 - 12, 14, _ab.v2 - _ab.v1 + 24)) acc_arrastrando = "v"
        else if (clic && dentro(mx, my, _ab.h1 - 12, _ab.hy - 7, _ab.h2 - _ab.h1 + 24, 14)) acc_arrastrando = "h"
        else if (clic && dentro(mx, my, _ab.tx - 7, _ab.t1 - 14, 14, _ab.t2 - _ab.t1 + 28)) acc_arrastrando = "t"
        if (acc_arrastrando != "")
        {
            var _ix = nm_el_idx(_ab.el), _nv, _k
            if (acc_arrastrando == "v") { _k = _ix[0]; _nv = clamp(round((my - _ab.y0) / _ab.ey - _ab.b[1]), _ab.l[0], _ab.l[1]) }
            else if (acc_arrastrando == "t") { _k = 19 + _ab.el; _nv = clamp(round((_ab.t2 - my) * 6 / (_ab.t2 - _ab.t1)), 0, 6) }
            else { _k = _ix[1]; _nv = clamp(round((mx - _ab.x0) / _ab.ex - _ab.b[0]), _ab.l[2], _ab.l[3]) }
            if (_nv != global.nm_ropa[_k])
            {
                global.nm_ropa[_k] = _nv
                snd3dw_stop(snd_panel_right_move); snd3dw_play(snd_panel_right_move, 0, false)
            }
            exit
        }
    }
    var _hh = ""
    if dentro(mx, my, 361 + global.vdx, 4 - _vb, 21, 22) _hh = "menu"
    else if dentro(mx, my, 200, 4 - _vb, 23, 23) _hh = "volver"
    else if (maker_sel == "")
    {
        if dentro(mx, my, 230, 58, 122, 22) _hh = "mii"
        else if (dentro(mx, my, 230, 86, 122, 22) && !pj_tex_hay()) _hh = "ropa"
        else if (dentro(mx, my, 256, 162, 96, 16) && !pj_tex_hay()) _hh = "cara"
        else if dentro(mx, my, 256, 118, 96, 16) _hh = "importar"
        else if dentro(mx, my, 256, 140, 96, 16) _hh = "skinjugar"
        else if dentro(mx, my, 256, 184, 96, 16) _hh = "nombre"
    }
    else if (maker_sel == "mii") _hh = mii_ed_encima(mx, my)
    else
    {
        var _np = array_length(maker_pest_iconos()), _pw = floor(172 / _np)
        for (var p = 0; p < _np; p++)
            if dentro(mx, my, 203 + p * _pw, 33, _pw - 1, 16) _hh = "p" + string(p)
        var _n = maker_n_opciones()
        for (var k = 0; k < _n; k++)
            if dentro(mx, my, 210 + (k mod 4) * 40, 53 + (k div 4) * 38, 38, 37) _hh = "g" + string(k)
    }
    if (_hh != mm_hover && _hh != "")
    {
        snd3dw_stop(snd_panel_right_move)
        snd3dw_play(snd_panel_right_move, 0, false)
    }
    mm_hover = _hh
    if (keyboard_check_pressed(vk_escape) || (clic && _hh == "volver"))
    {
        snd3dw_play(snd_back, 0, false)
        if (maker_sel == "mii") mii_guardar()
        if (maker_sel != "") maker_sel = ""
        else fundido(function() { pantalla = "hub" })
        exit
    }
    if (!clic) exit
    if (_hh == "menu") { snd3dw_play(snd_abrir_menu, 0, false); instance_create(cx, cy, obj_edit_menu); exit }
    if (_hh == "mii") { snd3dw_play(snd_open_windows, 0, false); mii_abrir(); exit }
    if (maker_sel == "mii") { mii_ed_clic(_hh); exit }
    if (_hh == "importar")
    {
        snd3dw_play(snd_aceptar, 0, false)
        if (!IS_WEB) scr_toast(1, tr("Importar personajes solo funciona en la versión web", "Importing characters only works in the web version", "Importar personagens só funciona na versão web", "Importare personaggi funziona solo nella versione web", "导入角色仅限网页版"))
        else if (!pj_tex_hay()) web_pj_elegir()   // .zip con las texturas del personaje
        else
        {
            var _v = instance_create_depth(0, 0, depth - 100, obj_ventana_verificar)
            _v.texto = tr("Se borrará el personaje que importaste.\n¿Quieres continuar?", "The character you imported will be deleted.\nDo you want to continue?", "O personagem que você importou será apagado.\nDeseja continuar?", "Il personaggio importato verrà eliminato.\nVuoi continuare?", "将删除你导入的角色。\n要继续吗？")
            _v.accion = function() {
                pj_tex_borrar()
                scr_toast(0, tr("Personaje borrado", "Character deleted", "Personagem apagado", "Personaggio eliminato", "角色已删除"))
            }
        }
        exit
    }
    if (_hh == "skinjugar" && pj_tex_hay())
    {
        global.pj_tex_usar = 1 - global.pj_tex_usar
        pj_tex_guardar()
        snd3dw_play(snd_select_guardabot, 0, false)
        exit
    }
    if (_hh == "skinjugar")
    {
        skin_cargar()
        global.skin_jugar = 1 - global.skin_jugar
        skin_guardar()
        pj_subir()   // (va con la cuenta)
        snd3dw_play(snd_select_guardabot, 0, false)
        exit
    }
    if (_hh == "ropa" || _hh == "cara") { snd3dw_play(snd_open_windows, 0, false); maker_sel = _hh; maker_pest = 0; exit }
    if (_hh == "nombre")
    {
        snd3dw_play(snd_abrir_menu, 0, false)
        foco = "maker_nombre"
        nombre_nuevo = global.online_user
        keyboard_string = global.online_user
        exit
    }
    if (string_char_at(_hh, 1) == "p")
    {
        snd3dw_play(snd_select_guardabot, 0, false)
        maker_pest = real(string_delete(_hh, 1, 1))
        exit
    }
    if (string_char_at(_hh, 1) == "g")
    {
        var _k = real(string_delete(_hh, 1, 1))
        snd3dw_play(snd_select_guardabot, 0, false)
        if (maker_sel == "ropa") global.nm_ropa[maker_pest] = _k
        else if (maker_pest == 1) global.nm_piel = _k
        else if (maker_pest >= 2) global.nm_ropa[10 + maker_pest] = _k   // tamaño o gordura
        else
        {
            // El personaje es el de siempre del juego (el mismo que en Ajustes)
            global.jugador = _k
            with (obj_persistent) event_user(7)
            online_send_character()
        }
        guardar_ropa()
        exit
    }
    exit
}

// --- Multijugador local: sala de espera de mandos ---
if (pantalla == "mj_local")
{
    mj_sala_step()
    var _nj = mj_jugadores()
    if (keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 5 - global.vdx, 186 + _vb, 23, 23)))
    {
        snd3dw_play(snd_back, 0, false)
        fundido(function() { pantalla = "multi"; mj_hover = "" })
        exit
    }
    var _hh = ""
    if dentro(mx, my, 361 + global.vdx, 4 - _vb, 21, 22) _hh = "menu"
    else if (_nj >= 2 && dentro(mx, my, mj_start_x, mj_start_y + _vb, 44, 16)) _hh = "start"
    if (_hh != mj_hover && _hh != "")
    {
        snd3dw_stop(snd_panel_right_move)
        snd3dw_play(snd_panel_right_move, 0, false)
    }
    mj_hover = _hh
    if (_nj >= 2 && ((clic && _hh == "start") || keyboard_check_pressed(vk_enter) || mj_start_mando()))
    {
        snd3dw_play(snd_aceptar, 0, false)
        fundido(function() { mj_abrir_niveles() })
        exit
    }
    if (clic && _hh == "menu") { snd3dw_play(snd_abrir_menu, 0, false); instance_create(cx, cy, obj_edit_menu) }
    exit
}

// --- Multijugador local: elegir nivel ---
if (pantalla == "mj_niveles")
{
    if (!mj_red_niv) mj_sala_step()
    // Buscador: Escape o Enter dejan de escribir; en los mundiales se busca al dejar de escribir
    if (foco == "mj_busca" && (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_enter)))
    {
        foco = ""
        if (mj_tab == 0 && mj_busca != mj_busca_env) mj_pedir_mundo()
        exit
    }
    if (mj_tab == 0 && mj_busca != mj_busca_env && current_time - mj_busca_t > 700) mj_pedir_mundo()
    if (clic)
    {
        if dentro(mx, my, 34, 193 + _vb, 146, 18) { foco = "mj_busca"; keyboard_string = mj_busca; exit }
        foco = ""
    }
    if (keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 5 - global.vdx, 190 + _vb, 23, 23)))
    {
        snd3dw_play(snd_back, 0, false)
        if (mj_red_niv) { mj_red_niv = false; fundido(function() { pantalla = "red_sala"; mj_hover = "" }) }
        else fundido(function() { pantalla = "mj_local"; mj_hover = "" })
        exit
    }
    var _lista = mj_lista()
    var _max = lis_max(array_length(_lista), 132 + 2 * _vb)
    var _rueda = (mouse_wheel_down() - mouse_wheel_up() + tv_rueda)
    if (_rueda != 0) lis_meta = -1
    if (lis_meta < 0) mj_scroll = lista_rueda("mj", mj_scroll, _rueda * 45, _max)
    // Barra de desplazamiento: se arrastra la barrita o se pulsa en el carril
    if (_max > 0 && clic && dentro(mx, my, 370 + floor(global.vdx), 56 - _vb, 12, 154 + 2 * _vb)) arrastrando_barra = true
    if (!mouse_check_button(mb_left)) arrastrando_barra = false
    if (arrastrando_barra) { mj_scroll = clamp((my - 58 + _vb - 8) / (134 + 2 * _vb), 0, 1) * _max; exit }
    if (!clic) exit
    if dentro(mx, my, 361 + global.vdx, 4 - _vb, 21, 22) { snd3dw_play(snd_abrir_menu, 0, false); instance_create(cx, cy, obj_edit_menu); exit }
    for (var t = 0; t < 2; t++)
        if (mj_tab != t && dentro(mx, my, 72 + t * 124, 31 - _vb, 118, 18))
        {
            // En red solo valen los Niveles Mundiales (los de Guardabot solo los tiene este navegador)
            if (mj_red_niv) { snd3dw_stop(snd_wrong); snd3dw_play(snd_wrong, 0, false); exit }
            snd3dw_play(snd_select_guardabot, 0, false)
            mj_tab = t
            mj_scroll = 0
            lis_cierra()
            if (t == 0) mj_pedir_mundo() else mj_leer_locales()
            exit
        }
    if (flecha_toca(186 + _vb, mx, my)) exit
    if (my > 50 - _vb && my < 188 + _vb)
        for (var i = 0; i < array_length(_lista); i++)
        {
            var _yy = 56 - _vb + lis_y(i) - mj_scroll
            if dentro(mx, my, card_x, _yy, 252, 51 + FICHA_MAS * lis_k(i))
            {
                if (req_datos != -1) exit
                // Los mundiales se abren primero en la propia lista; se empieza con el botón Jugar de su ficha
                if (mj_tab == 0)
                {
                    if (i != ab_i || my < _yy + 53) { lis_toca(i, mj_scroll, 132 + 2 * _vb); exit }
                    if (ab_t < 10 || !dentro(mx, my, card_x + 167, _yy + 139, 81, 22)) exit
                }
                if (mj_red_niv)
                {
                    // El anfitrión elige: el servidor avisa a todos y cada uno lo descarga
                    snd3dw_play(snd_aceptar, 0, false)
                    var _info = _lista[i]
                    mp_enviar({ t: "empezar", nivel: _info.code, retraso: web_mp_retraso(),
                        info: { code: _info.code, name: _info.name, author: _info.author, likes: _info.likes, plays: _info.plays, tag1: _info.tag1, tag2: _info.tag2, style: _info.style } })
                    mj_red_niv = false
                    pantalla = "red_sala"
                    exit
                }
                var _jug = []
                for (var k = 0; k < 4; k++)
                    if (mj_slots[k].pad >= 0) array_push(_jug, { pad: mj_slots[k].pad, pj: mj_slots[k].pj })
                if (array_length(_jug) < 2)
                {
                    snd3dw_stop(snd_wrong); snd3dw_play(snd_wrong, 0, false)
                    exit
                }
                snd3dw_play(snd_aceptar, 0, false)
                if (mj_tab == 0)
                {
                    // Nivel mundial: se descarga como al pulsar Jugar y empieza al llegar (Other_62)
                    sel = _lista[i]
                    mj_pend_jug = _jug
                    accion_datos = "jugar"
                    reintentos_datos = 0
                    req_datos = online_request("GET", "/api/levels/" + sel.code + "/data?play=1", undefined)
                }
                else
                {
                    mj_empezar(_jug)
                    global.nm_play = 0
                    global.levelguardabot = _lista[i]
                    global.level_g = 1
                    room_goto(rm_guardabot_play)
                }
                exit
            }
        }
    exit
}

// --- Multijugador (de momento solo el menú) ---
if (pantalla == "multi" || pantalla == "red")
{
    var _atras = keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 5 - global.vdx, 185 + _vb, 23, 23))
    if (_atras)
    {
        snd3dw_play(snd_back, 0, false)
        if (pantalla == "red" && global.apk_red) web_apk_cerrar()
        else if (pantalla == "red") fundido(function() { pantalla = "multi" })
        else fundido(function() { pantalla = "hub" })
        exit
    }
    var _bs = mj_botones(), _hh = "", _accion = ""
    if dentro(mx, my, 361 + global.vdx, 4 - _vb, 21, 22) _hh = "menu"
    for (var i = 0; i < array_length(_bs); i++)
        if dentro(mx, my, _bs[i][0], _bs[i][1], 112, 22) { _hh = _bs[i][2]; _accion = _bs[i][2] }
    if (_hh != mj_hover && _hh != "")
    {
        snd3dw_stop(snd_panel_right_move)
        snd3dw_play(snd_panel_right_move, 0, false)
    }
    mj_hover = _hh
    if (!clic) exit
    if (_hh == "menu") { snd3dw_play(snd_abrir_menu, 0, false); instance_create(cx, cy, obj_edit_menu); exit }
    if (_accion == "red")
    {
        snd3dw_play(snd_aceptar, 0, false)
        fundido(function() { pantalla = "red" })
        exit
    }
    if (_accion == "local")
    {
        snd3dw_play(snd_aceptar, 0, false)
        fundido(function() { pantalla = "mj_local"; mj_reset_sala(); mj_hover = "" })
        exit
    }
    if (_accion == "coop" || _accion == "comp")
    {
        // Partida rápida: el servidor te mete en una sala pública que esté esperando (o crea una)
        snd3dw_play(snd_aceptar, 0, false)
        global.mp_sala = undefined
        mp_enviar({ t: "rapida", modo: _accion })
        red_busca_modo = _accion
        red_busca_t = 0
        mj_busca = ""
        mj_pedir_mundo()
        fundido(function() { pantalla = "red_busca"; mj_hover = "" })
        exit
    }
    if (_accion == "crear")
    {
        snd3dw_play(snd_aceptar, 0, false)
        global.mp_sala = undefined
        mp_enviar({ t: "crear", publica: false, modo: "coop" })
        fundido(function() { pantalla = "red_sala"; mj_hover = "" })
        exit
    }
    if (_accion == "buscar")
    {
        snd3dw_play(snd_aceptar, 0, false)
        global.mp_lista = []
        red_lista_t = 0
        red_codigo = ""
        mp_conectar()
        fundido(function() { pantalla = "red_buscar"; mj_hover = "" })
        exit
    }
    exit
}

// --- Multijugador en red: buscar sala (públicas o por código) ---
if (pantalla == "red_buscar")
{
    if (current_time > red_lista_t) { red_lista_t = current_time + 3000; mp_enviar({ t: "lista" }) }
    if (foco == "red_codigo" && keyboard_check_pressed(vk_escape)) { foco = ""; exit }
    var _unir = (foco == "red_codigo" && keyboard_check_pressed(vk_enter))
    if (keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 5 - global.vdx, 185 + _vb, 23, 23)))
    {
        snd3dw_play(snd_back, 0, false)
        foco = ""
        mp_desconectar()
        fundido(function() { pantalla = "red"; mj_hover = "" })
        exit
    }
    var _l = is_array(global.mp_lista) ? global.mp_lista : []
    var _hh = ""
    if dentro(mx, my, 251, 118, 112, 22) _hh = "unir"
    for (var i = 0; i < min(6, array_length(_l)); i++) if dentro(mx, my, 14, 50 + i * 23, 220, 20) _hh = "s" + string(i)
    if (_hh != mj_hover && _hh != "") { snd3dw_stop(snd_panel_right_move); snd3dw_play(snd_panel_right_move, 0, false) }
    mj_hover = _hh
    if (clic)
    {
        if dentro(mx, my, 234, 92, 146, 18) { foco = "red_codigo"; keyboard_string = red_codigo; exit }
        foco = ""
        if (_hh == "unir") _unir = true
        else if (_hh != "")
        {
            var _s = _l[real(string_delete(_hh, 1, 1))]
            snd3dw_play(snd_aceptar, 0, false)
            global.mp_sala = undefined
            mp_enviar({ t: "unir", codigo: _s.codigo })
            fundido(function() { pantalla = "red_sala"; mj_hover = "" })
            exit
        }
    }
    if (_unir)
    {
        if (string_length(red_codigo) != 4) { snd3dw_stop(snd_wrong); snd3dw_play(snd_wrong, 0, false); exit }
        foco = ""
        snd3dw_play(snd_aceptar, 0, false)
        global.mp_sala = undefined
        mp_enviar({ t: "unir", codigo: red_codigo })
        fundido(function() { pantalla = "red_sala"; mj_hover = "" })
    }
    exit
}

// --- Partida rápida: buscando jugadores; el anfitrión empieza solo con un nivel popular al azar ---
if (pantalla == "red_busca")
{
    if (keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 5 - global.vdx, 185 + _vb, 23, 23)))
    {
        snd3dw_play(snd_back, 0, false)
        mp_enviar({ t: "salir" })
        mp_desconectar()
        red_cargando = false
        fundido(function() { pantalla = "red"; mj_hover = "" })
        exit
    }
    var _s = global.mp_sala
    if (is_undefined(_s) || red_cargando || _s.estado != "espera") { red_cuenta_t = 0; red_quiere = false; exit }
    var _n = 0
    for (var k = 0; k < array_length(_s.jugadores); k++) if (is_struct(_s.jugadores[k])) _n++
    // Si entra o sale alguien se vuelve a esperar 5 segundos
    if (_n != red_busca_n) { red_busca_n = _n; red_busca_t = current_time; red_cuenta_t = 0 }
    if (_n < 2) { red_quiere = false; exit }
    var _quieto = (current_time >= red_busca_t + 5000)
    var _empezar = red_quiere
    if (_n >= 4)
    {
        // Sala llena: cuenta atrás de 5 segundos y empieza el anfitrión
        if (_quieto && red_cuenta_t == 0) red_cuenta_t = current_time
        if (red_cuenta_t > 0 && current_time >= red_cuenta_t + 5000 && _s.host == _s.yo) _empezar = true
    }
    else if (_quieto)
    {
        // Con 2 o 3: botón "Jugar" encima de 2/4 (lo puede pulsar cualquiera)
        var _hj = dentro(mx, my, RED_JUGAR_X, RED_JUGAR_Y + _vb, 44, 16) && !instance_exists(obj_edit_menu)
        if (_hj && mj_hover != "jugar") { snd3dw_stop(snd_panel_right_move); snd3dw_play(snd_panel_right_move, 0, false) }
        mj_hover = _hj ? "jugar" : ""
        if (_hj && clic) { snd3dw_play(snd_aceptar, 0, false); _empezar = true }
        if (obj_persistent.prueba_red && _s.host == _s.yo) _empezar = true
    }
    if (!_empezar) exit
    if (array_length(mj_mundo) == 0)
    {
        red_quiere = true
        if (!mj_cargando && req_mj == -1) mj_pedir_mundo()
        exit
    }
    red_quiere = false
    var _info = mj_mundo[irandom(array_length(mj_mundo) - 1)]
    mp_enviar({ t: "empezar", nivel: _info.code, retraso: web_mp_retraso(),
        info: { code: _info.code, name: _info.name, author: _info.author, likes: _info.likes, plays: _info.plays, tag1: _info.tag1, tag2: _info.tag2, style: _info.style } })
    red_busca_t = current_time + 100000   // no se vuelve a mandar mientras llega la respuesta
    red_cuenta_t = 0
    exit
}

// --- Multijugador en red: presentación de los jugadores (5 s) mientras se descarga el nivel ---
if (pantalla == "red_presenta")
{
    if (!is_undefined(red_datos_pend) && current_time >= red_presenta_t + RED_PRESENTA_MS)
    {
        var _r = red_datos_pend
        red_datos_pend = undefined
        usar_datos(_r)
    }
    exit
}

// --- Multijugador en red: la sala (jugadores, y el anfitrión elige el nivel) ---
if (pantalla == "red_sala")
{
    var _s = global.mp_sala
    if (keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 5 - global.vdx, 185 + _vb, 23, 23)))
    {
        snd3dw_play(snd_back, 0, false)
        mp_enviar({ t: "salir" })
        mp_desconectar()
        red_cargando = false
        fundido(function() { pantalla = "red"; mj_hover = "" })
        exit
    }
    if (is_undefined(_s) || red_cargando) exit
    // Cambiar de personaje con izquierda/derecha (teclado o mando)
    var _h = (keyboard_check_pressed(vk_right) || keyboard_check_pressed(global.derecha)) - (keyboard_check_pressed(vk_left) || keyboard_check_pressed(global.izquierda))
    for (var g = 0; g < 16; g++) if (gamepad_is_connected(g)) _h += gamepad_button_check_pressed(g, gp_padr) - gamepad_button_check_pressed(g, gp_padl)
    // ...o pulsando las flechas de tu tarjeta
    if (clic && variable_struct_exists(_s, "yo") && _s.yo >= 0)
    {
        var _fx = 7 + _s.yo * 94
        if (dentro(mx, my, _fx + 2, 86, 14, 22)) _h--
        if (dentro(mx, my, _fx + 72, 86, 14, 22)) _h++
    }
    if (_h != 0)
    {
        global.jugador = (global.jugador + sign(_h) + 4) mod 4
        mp_enviar(mp_yo_msg())
        snd3dw_stop(snd_panel_right_move); snd3dw_play(snd_panel_right_move, 0, false)
    }
    if (_s.host != _s.yo) exit
    var _hh = ""
    if dentro(mx, my, 34, 186 + _vb, 112, 22) _hh = "publica"
    else if dentro(mx, my, 150, 186 + _vb, 112, 22) _hh = "modo"
    else if dentro(mx, my, 266, 186 + _vb, 112, 22) _hh = "elegir"
    if (_hh != mj_hover && _hh != "") { snd3dw_stop(snd_panel_right_move); snd3dw_play(snd_panel_right_move, 0, false) }
    mj_hover = _hh
    if (!clic) exit
    if (_hh == "publica")
    {
        // Privada -> pública -> solo amigos (la ven en la lista tus amigos) -> privada
        snd3dw_play(snd_aceptar, 0, false)
        var _sa = variable_struct_exists(_s, "amigos") && _s.amigos
        if (_s.publica) mp_enviar({ t: "ajustes", publica: false, amigos: true })
        else if (_sa) mp_enviar({ t: "ajustes", publica: false, amigos: false })
        else mp_enviar({ t: "ajustes", publica: true })
    }
    else if (_hh == "modo") { snd3dw_play(snd_aceptar, 0, false); mp_enviar({ t: "ajustes", modo: (_s.modo == "coop") ? "comp" : ((_s.modo == "comp") ? "edit" : "coop") }) }
    // Modo editor: se edita un nivel vacío entre todos (scr_editor_red); se puede empezar solo
    else if (_hh == "elegir" && _s.modo == "edit")
    {
        snd3dw_play(snd_aceptar, 0, false)
        red_cargando = true
        mp_enviar({ t: "empezar" })
    }
    else if (_hh == "elegir")
    {
        var _n = 0
        for (var k = 0; k < array_length(_s.jugadores); k++) if (is_struct(_s.jugadores[k])) _n++
        if (_n < 2) { snd3dw_stop(snd_wrong); snd3dw_play(snd_wrong, 0, false); scr_toast(1, rt.faltan); exit }
        snd3dw_play(snd_aceptar, 0, false)
        mj_red_niv = true
        mj_tab = 0
        fundido(function() { mj_abrir_niveles() })
    }
    exit
}

// --- Clasificaciones ---
if (pantalla == "clasif")
{
    if (keyboard_check_pressed(vk_escape))
    {
        snd3dw_play(snd_back, 0, false)
        fundido(function() { pantalla = "hub" })
        exit
    }
    var _max = max(0, array_length(clasif) * 30 - 150 - 2 * _vb)
    var _rueda = (mouse_wheel_down() - mouse_wheel_up() + tv_rueda)
    clasif_scroll = lista_rueda("clasif", clasif_scroll, _rueda * 45, _max)
    if (clic && dentro(mx, my, 370 + floor(global.vdx), 56 - _vb, 12, 154 + 2 * _vb)) arrastrando_barra = true
    if (!mouse_check_button(mb_left)) arrastrando_barra = false
    if (arrastrando_barra) { clasif_scroll = clamp((my - 58 + _vb - 8) / (134 + 2 * _vb), 0, 1) * _max; exit }
    if (!clic) exit
    if dentro(mx, my, 361 + global.vdx, 4 - _vb, 21, 22) { snd3dw_play(snd_abrir_menu, 0, false); instance_create(cx, cy, obj_edit_menu); exit }
    // Foto de un jugador: su ficha
    for (var i = 0; i < array_length(clasif); i++)
        if (dentro(mx, my, 85, 60 - _vb + i * 30 - clasif_scroll + 2, 22, 22) && my > 48 - _vb && is_struct(clasif[i]))
        {
            abrir_perfil_de(clasif[i].name)
            exit
        }
    for (var _t = 0; _t < 3; _t++)
    {
        var _pc = clasif_pest[_t]
        if (clasif_tab != _pc[0] && dentro(mx, my, pest_x(_pc[1]), 30 - _vb, pest_x(_pc[2]) - pest_x(_pc[1]), 18))
        {
            // (como en la 3.6.0, las pestañas no suenan)
            clasif_tab = _pc[0]
            pedir_clasif()
            exit
        }
    }
    // Sin Fin: el botón de la izquierda cambia la dificultad (1 a 4 estrellas)
    if (clasif_tab == 1 && dentro(mx, my, -global.vdx, 93, 29, 35))
    {
        snd3dw_play(snd_select_guardabot, 0, false)
        dificultad = (dificultad + 1) mod 4
        pedir_clasif()
        exit
    }
    if dentro(mx, my, 5 - global.vdx, 185 + _vb, 23, 23)
    {
        snd3dw_play(snd_back, 0, false)
        fundido(function() { pantalla = "hub" })
        exit
    }
    if (!cargando && array_length(clasif) == 0 && current_time >= reintentar_t && dentro(mx, my, 136, 126, 112, 22))
    {
        snd3dw_play(snd_aceptar, 0, false)
        pedir_clasif()
    }
    exit
}

// --- Nivel abierto desde tu ficha de creador: se ve encima de ella; volver, la X, Escape o tocar
// fuera lo cierran (los botones de la ficha van como en el explorador, más abajo) ---
if (pantalla == "detalle" && volver_a == "perfil")
{
    var _fuera = clic && !dentro(mx, my, det_x, det_y, 252, 167)
    if (keyboard_check_pressed(vk_escape) || (clic && (dentro(mx, my, 14, 5, 18, 18) || dentro(mx, my, 352, 5, 18, 18))) || _fuera)
    {
        snd3dw_play(snd_back, 0, false)
        pantalla = "perfil"
        exit
    }
    if (!clic) exit
}
// --- Cabecera, pestañas y columna izquierda (lista, búsqueda y ficha) ---
if (keyboard_check_pressed(vk_escape))
{
    snd3dw_play(snd_back, 0, false)
    foco = ""
    if (pantalla == "detalle") pantalla = volver_a
    else fundido(function() { pantalla = "hub" })   // al volver al menú también hay fundido
    exit
}
var rueda = (mouse_wheel_down() - mouse_wheel_up() + tv_rueda)
if (pantalla == "busqueda")
    form_scroll = lista_rueda("form", form_scroll, rueda * 34, max(0, form_scroll_max - 2 * _vb))
if (pantalla == "lista")
{
    if (rueda != 0) lis_meta = -1
    if (lis_meta < 0) scroll = lista_rueda("lista", scroll, rueda * 45, lis_max(array_length(niveles), 160 + 2 * _vb))
}
// Barra de desplazamiento: se puede arrastrar la barrita (o pulsar en el carril para saltar)
if ((pantalla == "lista" || pantalla == "busqueda") && clic && dentro(mx, my, 370 + floor(global.vdx), 56 - _vb, 12, 154 + 2 * _vb))
    arrastrando_barra = true
if (!mouse_check_button(mb_left))
    arrastrando_barra = false
if (arrastrando_barra)
{
    var _f = clamp((my - 58 + _vb - 8) / (134 + 2 * _vb), 0, 1)
    if (pantalla == "lista")
    { scroll = _f * lis_max(array_length(niveles), 160 + 2 * _vb); lis_meta = -1 }
    else if (pantalla == "busqueda")
        form_scroll = _f * max(0, form_scroll_max - 2 * _vb)
    exit
}

if (!clic) exit

if dentro(mx, my, 361 + global.vdx, 4 - _vb, 21, 22) { snd3dw_play(snd_abrir_menu, 0, false); instance_create(cx, cy, obj_edit_menu); exit }
// Volver
if dentro(mx, my, 5 - global.vdx, 185 + _vb, 23, 23)
{
    snd3dw_play(snd_back, 0, false)
    foco = ""
    if (pantalla == "detalle") pantalla = volver_a
    else fundido(function() { pantalla = "hub" })   // al volver al menú también hay fundido
    exit
}
// Pestañas (como en 3.5.1, no se puede cambiar viendo un nivel, mientras carga ni durante la
// cuenta atrás tras un error)
// (la cuenta atrás solo cuenta si se está mostrando el error / "sin resultados", no con la lista cargada)
var _pest_bloq = (pantalla == "detalle" || cargando || (current_time < reintentar_t && array_length(niveles) == 0 && pantalla == "lista"))
if (_pest_bloq && (dentro(mx, my, -global.vdx, 30 - _vb, 384 + 2 * global.vdx, 18) || dentro(mx, my, 4 - floor(global.vdx), 5 - _vb, 20, 20)))
    exit
for (var t = 0; t < 4; t++)
{
    if dentro(mx, my, pest_x(t * 86), 30 - _vb, pest_x(t * 86 + 85) - pest_x(t * 86), 18)
    {
        // Como en 3.5.1, las pestañas no suenan al pulsarlas
        foco = ""
        cambiar_pestana(pest_orden[t])
        exit
    }
}
if dentro(mx, my, pest_x(344), 30 - _vb, pest_x(384) - pest_x(344), 18)
{
    cambiar_pestana(3)   // la lupa: búsqueda (los jugados están en tu ficha)
    exit
}
// Tu icono: tus niveles publicados (se ve como la pestaña de la estrella)
if dentro(mx, my, 4 - floor(global.vdx), 5 - _vb, 20, 20)
{
    snd3dw_play(snd_select_guardabot, 0, false)
    if online_logged_in() cambiar_pestana(5)
    exit
}
// Paginación
if (pantalla == "lista")
{
    if dentro(mx, my, 258 + floor(global.vdx), 9 - _vb, 21, 12) && pagina > 0 { pagina = 0; pedir_lista(); exit }
    if dentro(mx, my, 279 + floor(global.vdx), 9 - _vb, 21, 12) && pagina > 0 { pagina -= 1; pedir_lista(); exit }
    if dentro(mx, my, 321 + floor(global.vdx), 9 - _vb, 21, 12) && pagina < paginas - 1 { pagina += 1; pedir_lista(); exit }
}
// Columna izquierda: ID y recargar / buscar
if dentro(mx, my, -global.vdx, 96, 29, 34)
{
    snd3dw_play(snd_abrir_menu, 0, false)
    popup_id = true
    id_texto = ""
    foco = "id"
    keyboard_string = ""
    exit
}
if dentro(mx, my, -global.vdx, 136, 29, 34)
{
    snd3dw_play(snd_select_guardabot, 0, false)
    foco = ""
    if (pantalla == "busqueda") { pagina = 0; pantalla = "lista"; pedir_lista() }
    else if (pantalla == "lista") pedir_lista()
    exit
}

// --- Lista: abrir un nivel ---
ficha_linea = false
if (pantalla == "lista")
{
    if (flecha_toca(212 + _vb, mx, my)) exit
    // Sin resultados: botón Reintentar (se activa tras la cuenta atrás de 3 s, como en el original)
    if (!cargando && array_length(niveles) == 0 && current_time >= reintentar_t && dentro(mx, my, 136, 126, 112, 22))
    {
        snd3dw_play(snd_aceptar, 0, false)
        pedir_lista()
        exit
    }
    for (var i = 0; i < array_length(niveles); i++)
    {
        var yy = card_y0 - _vb + lis_y(i) - scroll
        if (dentro(mx, my, card_x, yy, 252, 51 + FICHA_MAS * lis_k(i)) && my > 48 - _vb)
        {
            if (i == ab_i && ab_t >= 10 && (my >= yy + 53 || dentro(mx, my, card_x + 216, yy + 17, 22, 22)))
            {
                // Un botón de la ficha abierta: lo mira la parte de abajo
                sel = niveles[i]
                volver_a = "lista"
                det_x = card_x
                det_y = yy
                ficha_linea = true
                break
            }
            if (i != ab_i && tarjeta_foto(card_x, yy, mx, my)) { abrir_perfil_de(niveles[i].author); exit }
            sel = niveles[i]
            volver_a = "lista"
            lis_toca(i, scroll, 160 + 2 * _vb)
            exit
        }
    }
    if (!ficha_linea) exit
}

// --- Búsqueda: campos, selectores y etiquetas (todo se desplaza con form_scroll) ---
if (pantalla == "busqueda")
{
    foco = ""
    if (my < 48 - _vb) exit
    var sc = form_scroll + _vb
    if dentro(mx, my, 42, 68 - sc, 146, 18) { foco = "nombre"; keyboard_string = f_nombre; exit }
    if dentro(mx, my, 208, 68 - sc, 146, 18) { foco = "creador"; keyboard_string = f_creador; exit }
    for (var f = 0; f < array_length(filtros); f++)
    {
        var fl = filtros[f], fy = fl.y - sc, d = 0
        if dentro(mx, my, fl.x, fy, 16, 18) d = -1
        else if dentro(mx, my, fl.x + 130, fy, 16, 18) d = 1
        if (d != 0)
        {
            var nuevo = clamp(fl.valor + d, 0, array_length(fl.opciones) - 1)
            if (nuevo != fl.valor) { fl.valor = nuevo; snd3dw_play(snd_select_guardabot, 0, false) }
            exit
        }
    }
    // Etiquetas: 3 columnas x 5 filas
    for (var e = 0; e < 15; e++)
    {
        var ex = [56, 150, 244][e mod 3], ey = 264 + (e div 3) * 20 - sc
        if dentro(mx, my, ex, ey, 88, 15)
        {
            var pos = array_get_index(etiquetas_sel, e)
            if (pos >= 0)
                array_delete(etiquetas_sel, pos, 1)
            else if (array_length(etiquetas_sel) < 2)
                array_push(etiquetas_sel, e)
            else
                exit   // con 2 elegidas, las demás están bloqueadas
            snd3dw_play(snd_select_guardabot, 0, false)
            exit
        }
    }
    exit
}

// --- Ficha del nivel ---
if ((pantalla == "detalle" || ficha_linea) && is_struct(sel))
{
    var dx = det_x, dy = det_y
    // Comentarios del nivel
    if dentro(mx, my, dx + 27, dy + 139, 21, 21)
    {
        snd3dw_play(snd_abrir_menu, 0, false)
        com_abre(sel)
        exit
    }
    // Foto del creador: abre su ficha (si ya estabas en ella, vuelves)
    if dentro(mx, my, dx + 216, dy + 17, 22, 22)
    {
        var _quien = (online_logged_in() && string_lower(sel.author) == string_lower(global.online_user)) ? "" : sel.author
        if (volver_a == "perfil" && string_lower(_quien) == string_lower(perfil_de)) { snd3dw_play(snd_back, 0, false); pantalla = "perfil" }
        else abrir_perfil_de(sel.author)
        exit
    }
    if dentro(mx, my, dx + 138, dy + 86, 110, 33)   // toda la caja, no solo el dibujo
    {
        snd3dw_play(snd_aceptar, 0, false)
        clipboard_set_text(sel.code)
        scr_toast(0, txt.copiado)
        exit
    }
    // Tus niveles: papelera para quitarlos de Niveles Mundiales (y no se pueden reportar)
    var _propio = online_logged_in() && string_lower(sel.author) == string_lower(global.online_user)
    if (_propio && req_borrar == -1 && dentro(mx, my, dx + 5, dy + 139, 21, 21))
    {
        snd3dw_play(snd_abrir_menu, 0, false)
        var _code = sel.code
        var _v = instance_create_depth(0, 0, depth - 100, obj_ventana_verificar)
        _v.texto = txt.borrar_pregunta
        _v.accion = method(self, function() {
            req_borrar = online_request("DELETE", "/api/levels/" + sel.code, undefined)
        })
        exit
    }
    if (!_propio && dentro(mx, my, dx + 50, dy + 139, 21, 21))
    {
        snd3dw_play(snd_abrir_menu, 0, false)
        with (instance_create_depth(0, 0, depth - 100, obj_nm_reportar))
            codigo = other.sel.code
        exit
    }
    if (req_datos == -1 && !file_exists(ruta_descarga(sel)) && dentro(mx, my, dx + 80, dy + 139, 81, 22))
    {
        snd3dw_play(snd_aceptar, 0, false)
        accion_datos = "descargar"
        req_datos = online_request("GET", "/api/levels/" + sel.code + "/data", undefined)
        exit
    }
    if (req_datos == -1 && dentro(mx, my, dx + 167, dy + 139, 81, 22))
    {
        snd3dw_play(snd_aceptar, 0, false)
        mj_pend_jug = undefined
        accion_datos = "jugar"
        req_datos = online_request("GET", "/api/levels/" + sel.code + "/data?play=1", undefined)
        exit
    }
}
