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
sec = -1                   // pasos desde que se ve el mapa (secuencia de la 3.6.0: encoge el punto viejo, sale el nuevo y Mario anda)
viejo = 0                  // tamaño del punto amarillo que deja Mario
punto = 0                  // tamaño del punto al que va (0: todavía azul)
punto_fase = 0
andando = false            // Mario va hacia su punto
saliendo = false           // ha superado el sexto: sale por la derecha y el camino empieza otra vez
listo = false              // Mario ha llegado: sale el bocadillo "Jugar"
X_SALIDA = 46              // esquina del camino bajo el castillo
mensaje = ""
danados = 0                // niveles dañados seguidos que se han cambiado por otro
record = 0
nodos_x = [110, 156, 202, 248, 294, 340]   // medidos sobre las capturas de 3.5.1
camino_y = 155.3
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
    danado: tr("Ese nivel está dañado: toca otro", "That level is damaged: here is another", "Esse nível está danificado: vai outro", "Quel livello è danneggiato: eccone un altro", "该关卡已损坏，换一个"),
    nuevo_record: tr("¡Nuevo récord!", "New record!", "Novo recorde!", "Nuovo record!", "新纪录！")
}

// Si se ve más de los 384x216 (opciones de Pantalla) todo se reparte hasta los bordes. mario_x y nodos_x siguen en las
// medidas de siempre; mapa_x dice dónde caen: el castillo pegado a la izquierda y el camino estirado
mapa_x = function(_v) {
    var _l = floor(global.vdx)
    if (_v <= X_SALIDA) return _v - _l
    return round(X_SALIDA - _l + (_v - X_SALIDA) * (384 - X_SALIDA + 2 * _l) / (384 - X_SALIDA))
}
// Pestañas de dificultad: [x, ancho]
pest = function(_i) {
    var _l = floor(global.vdx), _p = (364 + 2 * _l) / 4, _a = round(_i * _p)
    return [13 - _l + _a, round((_i + 1) * _p) - _a - 2]
}
// Una pestaña más ancha se estira solo por el centro (las esquinas, igual)
pest_dibujar = function(_spr, _sub, _x, _y, _w, _alfa) {
    var _sw = sprite_get_width(_spr), _sh = sprite_get_height(_spr)
    draw_sprite_part_ext(_spr, _sub, 0, 0, 4, _sh, _x, _y, 1, 1, c_white, _alfa)
    draw_sprite_part_ext(_spr, _sub, 4, 0, _sw - 8, _sh, _x + 4, _y, (_w - 8) / (_sw - 8), 1, c_white, _alfa)
    draw_sprite_part_ext(_spr, _sub, _sw - 4, 0, 4, _sh, _x + _w - 4, _y, 1, 1, c_white, _alfa)
}

dentro = function(_mx, _my, _x, _y, _w, _h) {
    return (_mx >= _x && _my >= _y && _mx < _x + _w && _my < _y + _h)
}

// ---- Partidas guardadas (una por dificultad) ----
archivo_partida = function(_d) { return sinfin_archivo(_d); }
hay_partida = function(_d) { return sinfin_hay(_d); }
guardar_partida = function() { sinfin_guardar(); }
cargar_partida = function() {
    var _p = sinfin_leer(global.sf_estrellas)
    if (!is_struct(_p)) _p = { vidas: 10, superados: 0, nodo: 0, jugados: "", saltados: 0, temas: [-1, -1, -1, -1, -1, -1], ultimo: undefined }
    global.lives = _p.vidas
    global.sf_superados = _p.superados
    global.sf_nodo = clamp(_p.nodo, 0, 5)
    global.sf_jugados = _p.jugados
    global.sf_saltados = _p.saltados
    global.sf_temas = _p.temas
    global.sf_ultimo = _p.ultimo
}
// Mario empieza en el punto anterior (o en el castillo; o entra por la izquierda si ya no se ve) y anda hasta el suyo
al_mapa = function(_ganado) {
    pantalla = "mapa"
    listo = false
    andando = false
    saliendo = false
    viejo = 0
    punto = 0
    punto_fase = 0
    sec = 0
    if (_ganado && global.sf_nodo == 0)
    {
        saliendo = true
        mario_x = nodos_x[5]
        viejo = 1
    }
    else if (global.sf_nodo > 0)
    {
        mario_x = nodos_x[global.sf_nodo - 1]
        if (_ganado) viejo = 1
    }
    else
        mario_x = (global.sf_superados < 6) ? X_SALIDA : -16
    if (!_ganado) sec = 100   // (sin la espera de después de superar uno)
}
// Camino, castillo, puntos superados (azules, con el dibujo de su tema) y los que faltan
camino = function(_cx, _cy, _hechos, _temas, _castillo) {
    var _l = floor(global.vdx), _y = _cy + 152.6, _x0
    if (_castillo)
    {
        draw_sprite_ext(spr_DSM_castle_peach, anim * 0.3, _cx + 27 - _l, _cy + 86, 0.5, 0.5, 0, c_white, 1)
        draw_sprite_part_ext(spr_DSM_line1, 0, 0, 0, 24, 53, _cx + 44 - _l, _cy + 130, 0.5, 0.5, c_white, 0.5)
        _x0 = 56 - _l
    }
    else _x0 = -_l
    for (var k = 0; k <= 6; k++)
    {
        var _x1 = (k < 6) ? mapa_x(nodos_x[k]) - 2.5 : 384 + _l
        draw_sprite_part_ext(spr_DSM_line2, 0, 20, 0, 40, 11, _cx + _x0, _y, (_x1 - _x0) / 40, 0.5, c_white, 0.5)
        if (k < 6) draw_sprite_part_ext(spr_DSM_line2, 0, 0, 0, 10, 11, _cx + _x1, _y, 0.5, 0.5, c_white, 0.5)
        _x0 = _x1 + 5
    }
    for (var k = 0; k < _hechos; k++)
    {
        var _x = _cx + mapa_x(nodos_x[k])
        if (is_array(_temas) && k < array_length(_temas) && _temas[k] >= 0)
            draw_sprite_ext(spr_DSM_gametheme, min(online_theme_imagen(_temas[k]), 12), _x, _cy + 148, 0.5, 0.5, 0, c_white, 1)
        draw_sprite_ext(spr_DSM_level, 0, _x, _cy + camino_y, 0.5, 0.5, 0, c_white, 1)
    }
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
        global.sf_saltados = 0
        global.sf_superados = 0
        global.sf_nodo = 0
        global.sf_jugados = ""
        global.sf_temas = [-1, -1, -1, -1, -1, -1]
        global.sf_ultimo = undefined
    }
    global.sf_activo = 1
    global.sf_resultado = ""
    guardar_partida()
    with (obj_online_mundo)
        fundido(function() {
            with (obj_sinfin)
            {
                al_mapa(false)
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
    // Como en la 3.6.0: si se dejó un nivel a medias, toca ese mismo
    if (is_struct(global.sf_ultimo))
    {
        siguiente = global.sf_ultimo
        req_datos = online_request("GET", "/api/levels/" + siguiente.code + "/data", undefined)
        exit
    }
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
    snd3dw_stop(snd_DSM_1); snd3dw_stop(snd_DSM_2); snd3dw_stop(snd_DSM_3); snd3dw_stop(snd_DSM_4)
}
poner_musica = function() {
    var _m = [snd_DSM_1, snd_DSM_2, snd_DSM_3, snd_DSM_4][global.sf_estrellas]
    if (_m == musica && snd3dw_playing(musica))
        return;
    parar_musica()
    musica = _m
    snd3dw_play(musica, 1, true)
}
snd3dw_stop(snd_super_experto)
poner_musica()
record = sinfin_record(global.sf_estrellas)
pedir_record()

if (pantalla == "mapa")
{
    // Vuelta de un nivel
    var _res = global.sf_resultado
    global.sf_resultado = ""
    if (_res == "gameover")
        terminar()
    else
    {
        if (_res == "superado")
        {
            var _t = -1
            if (is_struct(global.sf_ultimo))
                if (variable_struct_exists(global.sf_ultimo, "theme")) _t = global.sf_ultimo.theme
            if (!is_array(global.sf_temas)) global.sf_temas = [-1, -1, -1, -1, -1, -1]
            if (global.sf_nodo == 0) global.sf_temas = [-1, -1, -1, -1, -1, -1]
            array_set(global.sf_temas, global.sf_nodo, _t)
            global.sf_ultimo = undefined
            global.sf_superados++
            enviar_record()
            // Tras el sexto, Mario sale por la derecha y el camino empieza otra vez
            global.sf_nodo = (global.sf_nodo < 5) ? global.sf_nodo + 1 : 0
            al_mapa(true)
        }
        else
        {
            if (_res == "skip")
            {
                global.sf_saltados++
                global.sf_ultimo = undefined
            }
            al_mapa(false)
        }
        guardar_partida()
    }
}

// Esquinas animadas al pasar el ratón (como scr_anim_hover del 3.5.1, igual que en Niveles Mundiales)
anim_hover = 0
esquinas = function(_x, _y, _w, _h) {
    anim_hover += 0.3
    esquina_hover(spr_nm_buttons_hover, anim_hover, _x, _y, 1, 1, 0, c_white, 1)
    esquina_hover(spr_nm_buttons_hover, anim_hover, _x + _w, _y, 1, 1, 270, c_white, 1)
    esquina_hover(spr_nm_buttons_hover, anim_hover, _x, _y + _h, 1, 1, 90, c_white, 1)
    esquina_hover(spr_nm_buttons_hover, anim_hover, _x + _w, _y + _h, 1, 1, 180, c_white, 1)
}
