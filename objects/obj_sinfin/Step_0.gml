var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx, my = mouse_y - cy
var clic = mouse_check_button_pressed(mb_left)
for (var n = 0; n < array_length(nubes); n++)
{
    nubes[n][0] -= nubes[n][2]
    if (nubes[n][0] < -30 - global.vdx) nubes[n][0] += 414 + 2 * global.vdx   // de borde a borde de lo que se ve
}
// También el paso en que se cierra un menú: la X del menú amarillo está encima de su botón y ese
// mismo clic lo volvía a abrir (no se podía cerrar)
var _bloqueo = (instance_exists(obj_edit_menu) || instance_exists(obj_settings_panel) || instance_exists(obj_iname_control) || instance_exists(obj_ventana_verificar))
if (_bloqueo || bloqueado_antes)
{
    bloqueado_antes = _bloqueo
    hover = ""   // que no se quede iluminado un botón detrás de la ventana
    exit
}

hover = ""
var _l = floor(global.vdx), _b = floor(global.vdy)   // lo que se ve de más a los lados y arriba y abajo
if (pantalla == "menu")
{
    for (var i = 0; i < 4; i++)
    {
        var _pe = pest(i)
        if (dentro(mx, my, _pe[0], 29 - _b, _pe[1], 16)) hover = "d" + string(i)
    }
    if (dentro(mx, my, 285 + _l, 195 + _b, 87, 16)) hover = "nueva"
    if (hay_partida(global.sf_estrellas) && dentro(mx, my, 197 + _l, 195 + _b, 87, 16)) hover = "continuar"
    if (dentro(mx, my, 4 - _l, 190 + _b, 23, 23)) hover = "volver"
    if (dentro(mx, my, 360 + _l, 4 - _b, 21, 22)) hover = "menu"
}
else if (!cargando && !andando && !saliendo && espera_jugar < 0)
{
    if (dentro(mx, my, 11 - _l, 192 + _b, 40, 16)) hover = "salir"
    var _mm = mapa_x(mario_x)
    if (listo && (dentro(mx, my, _mm - 22, 114, 44, 17) || dentro(mx, my, _mm - 9, 134, 18, 26))) hover = "jugar"
}
if (hover != hover_antes && hover != "")
{
    snd3dw_stop(snd_panel_right_move)
    snd3dw_play(snd_panel_right_move, 0, false)
}
hover_antes = hover

// --- Pestañas de dificultad ---
if (pantalla == "menu")
{
    if (keyboard_check_pressed(vk_escape) || (clic && hover == "volver"))
    {
        snd3dw_play(snd_back, 0, false)
        parar_musica()
        snd3dw_stop(snd_super_experto)
        snd3dw_play(snd_super_experto, 99, true)
        with (obj_online_mundo)
            fundido(function() { pantalla = "hub"; with (obj_sinfin) instance_destroy() })
        exit
    }
    if (!clic) exit
    if (hover == "menu")
    {
        snd3dw_play(snd_abrir_menu, 0, false)
        instance_create(cx, cy, obj_edit_menu)
    }
    else if (string_char_at(hover, 1) == "d")
    {
        var _nd = real(string_delete(hover, 1, 1))
        if (_nd != global.sf_estrellas)
        {
            snd3dw_play(snd_select_guardabot, 0, false)
            global.sf_estrellas = _nd
            record = sinfin_record(_nd)
            pedir_record()
            poner_musica()
        }
    }
    else if (hover == "continuar")
    {
        snd3dw_play(snd_aceptar, 0, false)
        empezar(false)
    }
    else if (hover == "nueva")
    {
        if (hay_partida(global.sf_estrellas))
        {
            // Como en la 3.6.0: solo se pierde la partida de esta dificultad (y el récord se queda)
            snd3dw_play(snd_abrir_menu, 0, false)
            var _v = instance_create_depth(0, 0, depth - 100, obj_ventana_verificar)
            _v.texto = string_hash_to_newline(scr_language(201))
            _v.accion = method(self, function() { empezar(true) })
        }
        else
        {
            snd3dw_play(snd_aceptar, 0, false)
            empezar(true)
        }
    }
    exit
}

// --- Mapa ---
// Tiempos de la 3.6.0: a los 40 pasos encoge el punto viejo, a los 43 sale el nuevo y a los 120 Mario echa a andar
if (sec >= 0)
{
    sec++
    if (sec >= 40 && viejo > 0) viejo = max(0, viejo - 0.05)
    if (punto_fase == 0 && !saliendo && sec >= 43)
    {
        punto_fase = 1
        punto = 0.1
        snd3dw_play(snd_DSM_level_active, 0, false)
    }
    if (sec >= 120)
    {
        sec = -1
        andando = true
    }
}
// El punto sale creciendo de más y se asienta
if (punto_fase == 1) { punto += 0.2; if (punto >= 1.4) punto_fase = 2 }
else if (punto_fase == 2) { punto -= 0.1; if (punto <= 0.9) punto_fase = 3 }
else if (punto_fase == 3) { punto += 0.05; if (punto >= 1) { punto = 1; punto_fase = 4 } }
if (andando)
{
    mario_x += 2
    if (saliendo)
    {
        if (mario_x > 400)
        {
            al_mapa(false)
            global.sf_temas = [-1, -1, -1, -1, -1, -1]
        }
    }
    else if (mario_x >= nodos_x[global.sf_nodo])
    {
        mario_x = nodos_x[global.sf_nodo]
        andando = false
        listo = true
    }
}
// Nivel descargado: tras un momento empieza
if (espera_jugar > 0)
{
    espera_jugar--
    if (espera_jugar == 0)
    {
        var s = siguiente
        global.levelguardabot = ONLINE_TMP_LEVEL
        global.level_g = 1
        global.online_return = 1
        global.nm_play = 1
        global.dsm = 1
        global.level_name = s.name
        global.author = s.author
        global.level_id = s.code
        global.number_like = variable_struct_exists(s, "likes") ? s.likes : 0
        global.intentos = string(s.plays)
        global.tag1_pub = (s.tag1 >= 0 && s.tag1 <= 13) ? scr_language(52 + s.tag1) : "---"
        global.tag2_pub = (s.tag2 >= 0 && s.tag2 <= 13) ? scr_language(52 + s.tag2) : "---"
        global.record = online_tiene_record(s) ? online_tiempo(s.record_ms) : "0"
        global.ms = 0          // el tiempo empieza de cero (quedaba el de la bandera del nivel anterior)
        global.ms_check = 0
        global.style_course = s.style
        global.nm_voto = 0
        parar_musica()
        room_goto(rm_guardabot_play)
    }
    exit
}
if (listo && keyboard_check_pressed(vk_enter)) { hover = "jugar"; clic = true }
if (!clic) exit
if (hover == "salir")
{
    // Salir guarda la partida (se sigue con "Continuar")
    snd3dw_play(snd_back, 0, false)
    guardar_partida()
    global.sf_activo = 0
    with (obj_online_mundo)
        fundido(function() { with (obj_sinfin) { pantalla = "menu"; pedir_record() } })
}
else if (hover == "jugar")
{
    snd3dw_play(snd_letsgo, 0, false)
    listo = false
    pedir_siguiente()
}
else if (!cargando && mensaje != "")
{
    // Error al buscar nivel: un clic lo reintenta
    pedir_siguiente()
}
