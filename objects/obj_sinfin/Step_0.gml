var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx, my = mouse_y - cy
var clic = mouse_check_button_pressed(mb_left)
for (var n = 0; n < array_length(nubes); n++)
{
    nubes[n][0] -= nubes[n][2]
    if (nubes[n][0] < -30) nubes[n][0] += 414
}
if (instance_exists(obj_edit_menu) || instance_exists(obj_settings_panel) || instance_exists(obj_iname_control))
    exit

hover = ""
if (pantalla == "menu")
{
    for (var i = 0; i < 4; i++)
        if (dentro(mx, my, 13 + i * 91, 29, 89, 16)) hover = "d" + string(i)
    if (dentro(mx, my, 285, 195, 87, 16)) hover = "nueva"
    if (hay_partida(global.sf_estrellas) && dentro(mx, my, 197, 195, 87, 16)) hover = "continuar"
    if (dentro(mx, my, 4, 190, 23, 23)) hover = "volver"
    if (dentro(mx, my, 361, 4, 21, 22)) hover = "menu"
}
else if (!cargando && andando == 0 && !entrando && espera_jugar < 0)
{
    if (dentro(mx, my, 11, 192, 40, 16)) hover = "salir"
    if (listo && (dentro(mx, my, mario_x - 22, camino_y - 43, 44, 17) || dentro(mx, my, mario_x - 9, camino_y - 18, 18, 22))) hover = "jugar"
}
if (hover != hover_antes && hover != "")
{
    audio_stop_sound(snd_paloma_move)
    audio_play_sound(snd_paloma_move, 0, false)
}
hover_antes = hover

// --- Pestañas de dificultad ---
if (pantalla == "menu")
{
    if (keyboard_check_pressed(vk_escape) || (clic && hover == "volver"))
    {
        audio_play_sound(snd_back, 0, false)
        parar_musica()
        audio_play_sound(snd_super_experto, 99, true)
        with (obj_online_mundo)
            fundido(function() { pantalla = "hub"; with (obj_sinfin) instance_destroy() })
        exit
    }
    if (!clic) exit
    if (hover == "menu")
    {
        audio_play_sound(snd_abrir_menu, 0, false)
        instance_create(cx, cy, obj_edit_menu)
    }
    else if (string_char_at(hover, 1) == "d")
    {
        var _nd = real(string_delete(hover, 1, 1))
        if (_nd != global.sf_estrellas)
        {
            audio_play_sound(snd_select_guardabot, 0, false)
            global.sf_estrellas = _nd
            record = 0
            pedir_record()
            poner_musica()
        }
    }
    else if (hover == "nueva" || hover == "continuar")
    {
        audio_play_sound(snd_aceptar, 0, false)
        if (hover == "continuar")
            cargar_partida()
        else
        {
            // Las vidas no se recuperan empezando otra partida: solo vuelven a 10 tras un Game Over
            if (hay_partida(global.sf_estrellas))
                cargar_partida()
            else
                global.lives = 10
            global.sf_superados = 0
            global.sf_nodo = 0
            global.sf_jugados = ""
        }
        global.sf_activo = 1
        global.sf_resultado = ""
        guardar_partida()
        with (obj_online_mundo)
            fundido(function() {
                with (obj_sinfin)
                {
                    pantalla = "mapa"
                    mario_x = X_SALIDA
                    entrando = true
                    listo = false
                }
            })
    }
    exit
}

// --- Mapa ---
// Empieza la partida: Mario sale del castillo y anda hasta su punto
if (entrando)
{
    mario_x = min(mario_x + 1.15, nodos_x[global.sf_nodo])
    if (mario_x >= nodos_x[global.sf_nodo])
    {
        entrando = false
        listo = true
    }
}
if (andando > 0)
{
    andando--
    mario_x = lerp(nodos_x[max(0, global.sf_nodo - 1)], nodos_x[global.sf_nodo], 1 - andando / 40)
    if (andando == 0)
        listo = true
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
        global.record = "0"
        global.style_course = s.style
        global.nm_voto = 0
        parar_musica()
        room_goto(rm_guardabot_play)
    }
    exit
}
if (!clic) exit
if (hover == "salir")
{
    // Salir guarda la partida (se sigue con "Continuar")
    audio_play_sound(snd_back, 0, false)
    guardar_partida()
    global.sf_activo = 0
    with (obj_online_mundo)
        fundido(function() { with (obj_sinfin) { pantalla = "menu"; pedir_record() } })
}
else if (hover == "jugar")
{
    audio_play_sound(snd_aceptar, 0, false)
    listo = false
    pedir_siguiente()
}
else if (!cargando && mensaje != "")
{
    // Error al buscar nivel: un clic lo reintenta
    pedir_siguiente()
}
