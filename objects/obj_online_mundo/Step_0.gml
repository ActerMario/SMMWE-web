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
    if (obj_persistent.done >= 1)
    {
        var _f = fundido_pend
        fundido_pend = undefined
        _f()
        with (obj_persistent) { mode = 0; done = 0 }
    }
    exit
}
// El Desafío de Mario Sin Fin (obj_sinfin) tiene su propia pantalla
if (pantalla == "sinfin")
    exit
var _bloqueo = (instance_exists(obj_edit_menu) || instance_exists(obj_nm_reportar) || instance_exists(obj_ventana_verificar) || instance_exists(obj_iname_control) || instance_exists(obj_settings_panel))
if (_bloqueo || bloqueado_antes)
{
    bloqueado_antes = _bloqueo
    exit
}

var cx = camera_get_view_x(view_get_camera(0))
var cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx, my = mouse_y - cy
var clic = mouse_check_button_pressed(mb_left)

// --- Escritura en campos de texto (búsqueda e identificador) ---
if (foco != "")
{
    if (keyboard_check_pressed(vk_space) && foco == "id")
    {
        // Como en el original: espacio pega lo copiado
        keyboard_string = string_replace_all(keyboard_string, " ", "")
        if clipboard_has_text()
            keyboard_string += string_trim(clipboard_get_text())
    }
    var _max = (foco == "id") ? 16 : 32
    var _t = string_copy(string_replace_all(keyboard_string, "#", ""), 1, _max)
    keyboard_string = _t
    if (foco == "nombre") f_nombre = _t
    else if (foco == "creador") f_creador = _t
    else if (foco == "mj_busca") { if (_t != mj_busca) { mj_busca = _t; mj_busca_t = current_time; mj_scroll = 0 } }
    else if (foco == "red_codigo") { red_codigo = string_upper(string_copy(string_letters(_t), 1, 4)); keyboard_string = red_codigo }
    else id_texto = string_upper(_t)
}

// --- Ventana IDENTIFICADOR ---
if (popup_id)
{
    var _ok = keyboard_check_pressed(vk_enter)
    if (clic)
    {
        if dentro(mx, my, 358, 11, 15, 15) { popup_id = false; foco = ""; snd3dw_play(snd_back, 0, false) }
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

// --- Menú de Niveles Mundiales ---
if (pantalla == "hub")
{
    if keyboard_check_pressed(vk_escape) { snd3dw_play(snd_back, 0, false); room_goto(rm_title); exit }
    // Sonido al pasar el ratón por un botón (el mismo que los botones del menú del editor)
    var _hh = ""
    if (!popup_id && !instance_exists(obj_edit_menu))
    {
        if dentro(mx, my, 361, 4, 21, 22) _hh = "menu"
        else if dentro(mx, my, 54, 49, 128, 38) _hh = "explorar"
        else if dentro(mx, my, 191, 49, 128, 38) _hh = "clasif"
        else if dentro(mx, my, 54, 148, 128, 38) _hh = "multi"
        else if dentro(mx, my, 191, 148, 128, 38) _hh = "sinfin"
    }
    if (_hh != hub_hover && _hh != "")
    {
        snd3dw_stop(snd_panel_right_move)
        snd3dw_play(snd_panel_right_move, 0, false)
    }
    hub_hover = _hh
    if (!clic) exit
    if dentro(mx, my, 361, 4, 21, 22) { snd3dw_play(snd_abrir_menu, 0, false); instance_create(cx, cy, obj_edit_menu); exit }
    if dentro(mx, my, 54, 49, 128, 38) { snd3dw_play(snd_aceptar, 0, false); fundido(function() { cambiar_pestana(0) }); exit }
    if dentro(mx, my, 191, 49, 128, 38)
    {
        snd3dw_play(snd_aceptar, 0, false)
        fundido(function() { pantalla = "clasif"; clasif_tab = 0; pedir_clasif() })
        exit
    }
    // Multijugador (1.2.0; en 3.5.1 aquí estaba Juego Local, sin usar)
    if dentro(mx, my, 54, 148, 128, 38) { snd3dw_play(snd_aceptar, 0, false); fundido(function() { pantalla = "multi"; mj_hover = "" }); exit }
    if dentro(mx, my, 191, 148, 128, 38)
    {
        // Desafío de Mario Sin Fin (hace falta sesión para guardar el récord)
        if (!online_logged_in())
        {
            snd3dw_play(snd_abrir_menu, 0, false)
            instance_create(cx + 112, cy + 12, obj_iname_control2)
            exit
        }
        snd3dw_play(snd_aceptar, 0, false)
        fundido(function() { pantalla = "sinfin"; instance_create_depth(0, 0, depth - 1, obj_sinfin) })
        exit
    }
    exit
}

// --- Multijugador local: sala de espera de mandos ---
if (pantalla == "mj_local")
{
    mj_sala_step()
    var _nj = mj_jugadores()
    if (keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 5, 186, 23, 23)))
    {
        snd3dw_play(snd_back, 0, false)
        fundido(function() { pantalla = "multi"; mj_hover = "" })
        exit
    }
    var _hh = ""
    if dentro(mx, my, 361, 4, 21, 22) _hh = "menu"
    else if (_nj >= 2 && dentro(mx, my, mj_start_x, mj_start_y, 44, 16)) _hh = "start"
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
        if dentro(mx, my, 34, 193, 146, 18) { foco = "mj_busca"; keyboard_string = mj_busca; exit }
        foco = ""
    }
    if (keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 5, 190, 23, 23)))
    {
        snd3dw_play(snd_back, 0, false)
        if (mj_red_niv) { mj_red_niv = false; fundido(function() { pantalla = "red_sala"; mj_hover = "" }) }
        else fundido(function() { pantalla = "mj_local"; mj_hover = "" })
        exit
    }
    var _lista = mj_lista()
    var _max = max(0, array_length(_lista) * card_paso - 132)
    var _rueda = mouse_wheel_down() - mouse_wheel_up()
    if (_rueda != 0) mj_scroll = clamp(mj_scroll + _rueda * 30, 0, _max)
    // Barra de desplazamiento: se arrastra la barrita o se pulsa en el carril
    if (_max > 0 && clic && dentro(mx, my, 370, 56, 12, 154)) arrastrando_barra = true
    if (!mouse_check_button(mb_left)) arrastrando_barra = false
    if (arrastrando_barra) { mj_scroll = clamp((my - 58 - 8) / 134, 0, 1) * _max; exit }
    if (!clic) exit
    if dentro(mx, my, 361, 4, 21, 22) { snd3dw_play(snd_abrir_menu, 0, false); instance_create(cx, cy, obj_edit_menu); exit }
    for (var t = 0; t < 2; t++)
        if (mj_tab != t && dentro(mx, my, 72 + t * 124, 31, 118, 18))
        {
            // En red solo valen los Niveles Mundiales (los de Guardabot solo los tiene este navegador)
            if (mj_red_niv) { snd3dw_stop(snd_wrong); snd3dw_play(snd_wrong, 0, false); exit }
            snd3dw_play(snd_select_guardabot, 0, false)
            mj_tab = t
            mj_scroll = 0
            if (t == 0) mj_pedir_mundo() else mj_leer_locales()
            exit
        }
    if (my > 50 && my < 188)
        for (var i = 0; i < array_length(_lista); i++)
            if dentro(mx, my, card_x, 56 + i * card_paso - mj_scroll, 252, 51)
            {
                if (req_datos != -1) exit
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
    exit
}

// --- Multijugador (de momento solo el menú) ---
if (pantalla == "multi" || pantalla == "red")
{
    var _atras = keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 5, 185, 23, 23))
    if (_atras)
    {
        snd3dw_play(snd_back, 0, false)
        if (pantalla == "red" && global.apk_red) web_apk_cerrar()
        else if (pantalla == "red") fundido(function() { pantalla = "multi" })
        else fundido(function() { pantalla = "hub" })
        exit
    }
    var _bs = mj_botones(), _hh = "", _accion = ""
    if dentro(mx, my, 361, 4, 21, 22) _hh = "menu"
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
        // En la APK nativa el multijugador en red va con la versión web integrada (WebView): la
        // partida en red necesita el motor web para ir igual en todos los aparatos
        if (os_type == os_android && !IS_WEB)
        {
            apkAbrirRed(json_stringify({ token: online_logged_in() ? global.online_token : "", user: online_logged_in() ? global.online_user : "", jugador: global.jugador, idioma: global.idioma }))
            exit
        }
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
    if (keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 5, 185, 23, 23)))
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
    if (keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 5, 185, 23, 23)))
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
        var _hj = dentro(mx, my, RED_JUGAR_X, RED_JUGAR_Y, 44, 16) && !instance_exists(obj_edit_menu)
        if (_hj && mj_hover != "jugar") { snd3dw_stop(snd_panel_right_move); snd3dw_play(snd_panel_right_move, 0, false) }
        mj_hover = _hj ? "jugar" : ""
        if (_hj && clic) { snd3dw_play(snd_aceptar, 0, false); _empezar = true }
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
    if (keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 5, 185, 23, 23)))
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
        mp_enviar({ t: "yo", nombre: online_logged_in() ? global.online_user : "Jugador", pj: global.jugador })
        snd3dw_stop(snd_panel_right_move); snd3dw_play(snd_panel_right_move, 0, false)
    }
    if (_s.host != _s.yo) exit
    var _hh = ""
    if dentro(mx, my, 34, 186, 112, 22) _hh = "publica"
    else if dentro(mx, my, 150, 186, 112, 22) _hh = "modo"
    else if dentro(mx, my, 266, 186, 112, 22) _hh = "elegir"
    if (_hh != mj_hover && _hh != "") { snd3dw_stop(snd_panel_right_move); snd3dw_play(snd_panel_right_move, 0, false) }
    mj_hover = _hh
    if (!clic) exit
    if (_hh == "publica") { snd3dw_play(snd_aceptar, 0, false); mp_enviar({ t: "ajustes", publica: !_s.publica }) }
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
    var _max = max(0, array_length(clasif) * 30 - 150)
    var _rueda = mouse_wheel_down() - mouse_wheel_up()
    if (_rueda != 0) clasif_scroll = clamp(clasif_scroll + _rueda * 30, 0, _max)
    if (clic && dentro(mx, my, 370, 56, 12, 154)) arrastrando_barra = true
    if (!mouse_check_button(mb_left)) arrastrando_barra = false
    if (arrastrando_barra) { clasif_scroll = clamp((my - 58 - 8) / 134, 0, 1) * _max; exit }
    if (!clic) exit
    if dentro(mx, my, 361, 4, 21, 22) { snd3dw_play(snd_abrir_menu, 0, false); instance_create(cx, cy, obj_edit_menu); exit }
    for (var _t = 0; _t < 2; _t++)
        if (clasif_tab != _t && dentro(mx, my, _t * 193, 30, 191, 18))
        {
            snd3dw_play(snd_select_guardabot, 0, false)
            clasif_tab = _t
            pedir_clasif()
            exit
        }
    // Sin Fin: el botón de la izquierda cambia la dificultad (1 a 4 estrellas)
    if (clasif_tab == 1 && dentro(mx, my, 0, 93, 29, 35))
    {
        snd3dw_play(snd_select_guardabot, 0, false)
        dificultad = (dificultad + 1) mod 4
        pedir_clasif()
        exit
    }
    if dentro(mx, my, 5, 185, 23, 23)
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

// --- Cabecera, pestañas y columna izquierda (lista, búsqueda y ficha) ---
if (keyboard_check_pressed(vk_escape))
{
    snd3dw_play(snd_back, 0, false)
    foco = ""
    if (pantalla == "detalle") pantalla = volver_a
    else fundido(function() { pantalla = "hub" })   // al volver al menú también hay fundido
    exit
}
var rueda = mouse_wheel_down() - mouse_wheel_up()
if (pantalla == "busqueda" && rueda != 0)
    form_scroll = clamp(form_scroll + rueda * 20, 0, form_scroll_max)
if (pantalla == "lista" && rueda != 0)
    scroll = clamp(scroll + rueda * 27, 0, max(0, array_length(niveles) * card_paso - 160))
// Barra de desplazamiento: se puede arrastrar la barrita (o pulsar en el carril para saltar)
if ((pantalla == "lista" || pantalla == "busqueda") && clic && dentro(mx, my, 370, 56, 12, 154))
    arrastrando_barra = true
if (!mouse_check_button(mb_left))
    arrastrando_barra = false
if (arrastrando_barra)
{
    var _f = clamp((my - 58 - 8) / 134, 0, 1)
    if (pantalla == "lista")
        scroll = _f * max(0, array_length(niveles) * card_paso - 160)
    else if (pantalla == "busqueda")
        form_scroll = _f * form_scroll_max
    exit
}

if (!clic) exit

if dentro(mx, my, 361, 4, 21, 22) { snd3dw_play(snd_abrir_menu, 0, false); instance_create(cx, cy, obj_edit_menu); exit }
// Volver
if dentro(mx, my, 5, 185, 23, 23)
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
if (_pest_bloq && (dentro(mx, my, 0, 30, 384, 18) || dentro(mx, my, 4, 5, 20, 20)))
    exit
for (var t = 0; t < 4; t++)
{
    if dentro(mx, my, t * 86, 30, 85, 18)
    {
        // Como en 3.5.1, las pestañas no suenan al pulsarlas
        foco = ""
        cambiar_pestana(t)
        exit
    }
}
if dentro(mx, my, 344, 30, 40, 18)
{
    if online_logged_in() cambiar_pestana(4)
    exit
}
// Tu icono: tus niveles publicados (se ve como la pestaña de la estrella)
if dentro(mx, my, 4, 5, 20, 20)
{
    snd3dw_play(snd_select_guardabot, 0, false)
    if online_logged_in() cambiar_pestana(5)
    exit
}
// Paginación
if (pantalla == "lista")
{
    if dentro(mx, my, 258, 9, 21, 12) && pagina > 0 { pagina = 0; pedir_lista(); exit }
    if dentro(mx, my, 279, 9, 21, 12) && pagina > 0 { pagina -= 1; pedir_lista(); exit }
    if dentro(mx, my, 321, 9, 21, 12) && pagina < paginas - 1 { pagina += 1; pedir_lista(); exit }
}
// Columna izquierda: ID y recargar / buscar
if dentro(mx, my, 0, 96, 29, 34)
{
    snd3dw_play(snd_abrir_menu, 0, false)
    popup_id = true
    id_texto = ""
    foco = "id"
    keyboard_string = ""
    exit
}
if dentro(mx, my, 0, 136, 29, 34)
{
    snd3dw_play(snd_select_guardabot, 0, false)
    foco = ""
    if (pantalla == "busqueda") { pagina = 0; pantalla = "lista"; pedir_lista() }
    else if (pantalla == "lista") pedir_lista()
    exit
}

// --- Lista: abrir un nivel ---
if (pantalla == "lista")
{
    // Sin resultados: botón Reintentar (se activa tras la cuenta atrás de 3 s, como en el original)
    if (!cargando && array_length(niveles) == 0 && current_time >= reintentar_t && dentro(mx, my, 136, 126, 112, 22))
    {
        snd3dw_play(snd_aceptar, 0, false)
        pedir_lista()
        exit
    }
    for (var i = 0; i < array_length(niveles); i++)
    {
        var yy = card_y0 + i * card_paso - scroll
        if (yy + 51 > 48 && dentro(mx, my, card_x, yy, 252, 51) && my > 48)
        {
            snd3dw_play(snd_aceptar, 0, false)
            sel = niveles[i]
            volver_a = "lista"
            pantalla = "detalle"
            exit
        }
    }
    exit
}

// --- Búsqueda: campos, selectores y etiquetas (todo se desplaza con form_scroll) ---
if (pantalla == "busqueda")
{
    foco = ""
    if (my < 48) exit
    var sc = form_scroll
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
if (pantalla == "detalle" && is_struct(sel))
{
    var dx = det_x, dy = det_y
    if dentro(mx, my, dx + 233, dy + 89, 12, 12)
    {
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
