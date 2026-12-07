/// @description Desafío de Mario Sin Fin (= Desafío Super Mario) como en SMM:WE 3.5.1.
/// "menu": pestañas de dificultad, récord, mapa de fondo y Continuar / Nueva Partida.
/// "mapa": partida en marcha (vidas, niveles superados, récord, Mario en el camino, "Jugar" y Salir).
/// Los niveles salen al azar de Niveles Mundiales; la partida de cada dificultad se guarda.
pantalla = global.sf_activo ? "mapa" : "menu"
anim = 0
hover = ""
hover_antes = ""
req_record = -1
req_siguiente = -1
req_datos = -1
req_fin = -1
cargando = false
siguiente = undefined      // struct del nivel que toca
espera_jugar = -1          // pasos hasta empezar el nivel ya descargado
andando = 0                // pasos que le quedan a Mario andando hasta el siguiente punto
listo = false              // Mario ha llegado: sale el bocadillo "Jugar"
entrando = false           // al empezar la partida Mario sale del castillo andando hasta su punto
X_SALIDA = 46              // esquina del camino bajo el castillo
mensaje = ""
record = 0
nodos_x = [110, 156, 202, 248, 294, 340]   // medidos sobre las capturas de 3.5.1
camino_y = 155
mario_x = nodos_x[0]
nubes = [[40, 6, 0.6], [110, 26, 0.5], [230, 16, 0.55], [330, 5, 0.6], [180, 40, 0.45]]   // x, y, velocidad (hacia la izquierda)

col_oscuro = tex_col("OnlineLevelsColor", make_colour_rgb(89, 15, 16))
txt = {
    titulo: scr_language(111),
    dificultad: [tr("Fácil", "Easy", "Fácil", "Facile", "简单"), tr("Normal", "Normal", "Normal", "Normale", "普通"),
                 tr("Difícil", "Expert", "Difícil", "Difficile", "困难"), tr("Experto", "Super Expert", "Especialista", "Esperto", "专家")],
    continuar: tr("Continuar", "Continue", "Continuar", "Continua", "继续"),
    nueva: tr("Nueva Partida", "New Game", "Novo Jogo", "Nuova partita", "新游戏"),
    jugar: tr("Jugar", "Play", "Jogar", "Gioca", "游玩"),
    salir: tr("Salir", "Exit", "Sair", "Esci", "退出"),
    record: "Record",
    fin: tr("Fin del desafío. Niveles superados: ", "Challenge over. Courses cleared: ", "Fim do desafio. Níveis superados: ", "Fine della sfida. Livelli superati: ", "挑战结束。通过关卡数："),
    nuevo_record: tr("¡Nuevo récord!", "New record!", "Novo recorde!", "Nuovo record!", "新纪录！")
}

dentro = function(_mx, _my, _x, _y, _w, _h) {
    return (_mx >= _x && _my >= _y && _mx < _x + _w && _my < _y + _h)
}

// ---- Partidas guardadas (una por dificultad) ----
archivo_partida = function(_d) { return sinfin_archivo(_d); }
hay_partida = function(_d) { return file_exists(archivo_partida(_d)); }
guardar_partida = function() { sinfin_guardar(); }
cargar_partida = function() {
    var _f = file_text_open_read(archivo_partida(global.sf_estrellas))
    var _t = file_text_read_string(_f)
    file_text_close(_f)
    var _p = {}
    try { _p = json_parse(_t) } catch (_e) { _p = {} }
    global.lives = variable_struct_exists(_p, "vidas") ? _p.vidas : 10
    global.sf_superados = variable_struct_exists(_p, "superados") ? _p.superados : 0
    global.sf_nodo = variable_struct_exists(_p, "nodo") ? clamp(_p.nodo, 0, 5) : 0
    global.sf_jugados = variable_struct_exists(_p, "jugados") ? _p.jugados : ""
}
borrar_partida = function() {
    if (hay_partida(global.sf_estrellas))
        sinfin_game_over()
}

// Entra en la partida de la dificultad elegida; con _nueva empieza desde el principio del camino
empezar = function(_nueva) {
    if (!_nueva)
        cargar_partida()
    else
    {
        // Las vidas no se recuperan empezando otra partida: solo vuelven a 10 tras un Game Over
        if (hay_partida(global.sf_estrellas))
            cargar_partida()
        else
            global.lives = 10
        sinfin_borrar_otras()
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

pedir_record = function() {
    req_record = online_request("GET", "/api/endless/record?stars=" + string(global.sf_estrellas + 1), undefined)
}
// El récord se guarda en el servidor cada vez que superas un nivel (se queda con el mejor)
enviar_record = function() {
    req_fin = online_request("POST", "/api/endless/record", { stars: global.sf_estrellas + 1, record: global.sf_superados })
}

// Pide el siguiente nivel al azar de la dificultad elegida (sin repetir los ya jugados)
pedir_siguiente = function() {
    cargando = true
    listo = false
    mensaje = ""
    siguiente = undefined
    var _j = global.sf_jugados
    // Solo los últimos 40 para no hacer la petición enorme
    while (string_count(",", _j) >= 40)
        _j = string_delete(_j, 1, string_pos(",", _j))
    req_siguiente = online_request("GET", "/api/endless/next?stars=" + string(global.sf_estrellas + 1) + "&partida=" + string(sinfin_num_partida()) + "&exclude=" + _j, undefined)
}

// Game Over: se borra la partida y se vuelve a las pestañas
terminar = function() {
    scr_toast(0, txt.fin + string(global.sf_superados))
    borrar_partida()
    global.sf_activo = 0
    global.dsm = 0
    pantalla = "menu"
    pedir_record()
}

bloqueado_antes = false
// Música del modo: snd_DSM_1..4, una por dificultad
musica = -1
parar_musica = function() {
    audio_stop_sound(snd_DSM_1); audio_stop_sound(snd_DSM_2); audio_stop_sound(snd_DSM_3); audio_stop_sound(snd_DSM_4)
}
poner_musica = function() {
    var _m = [snd_DSM_1, snd_DSM_2, snd_DSM_3, snd_DSM_4][global.sf_estrellas]
    if (_m == musica && audio_is_playing(musica))
        return;
    parar_musica()
    musica = _m
    audio_play_sound(musica, 1, true)
}
audio_stop_sound(snd_super_experto)
poner_musica()
pedir_record()

if (pantalla == "mapa")
{
    // Vuelta de un nivel
    var _res = global.sf_resultado
    global.sf_resultado = ""
    mario_x = nodos_x[global.sf_nodo]
    if (_res == "gameover")
        terminar()
    else
    {
        if (_res == "superado")
        {
            global.sf_superados++
            enviar_record()
            // Mario avanza; al final del camino vuelve a empezar desde el castillo
            if (global.sf_nodo < 5)
            {
                global.sf_nodo++
                andando = 40
            }
            else
            {
                global.sf_nodo = 0
                mario_x = X_SALIDA
                entrando = true
            }
        }
        else
            listo = true
        guardar_partida()
    }
}

// Esquinas animadas al pasar el ratón (como scr_anim_hover del 3.5.1, igual que en Niveles Mundiales)
anim_hover = 0
esquinas = function(_x, _y, _w, _h) {
    anim_hover += 0.3
    draw_sprite_ext(spr_nm_buttons_hover, anim_hover, _x, _y, 1, 1, 0, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim_hover, _x + _w, _y, 1, 1, 270, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim_hover, _x, _y + _h, 1, 1, 90, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim_hover, _x + _w, _y + _h, 1, 1, 180, c_white, 1)
}
