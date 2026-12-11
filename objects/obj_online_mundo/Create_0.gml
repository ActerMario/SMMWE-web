/// @description Niveles Mundiales (diseño de SMM:WE 3.5.1, servidor online propio)
online_load_session()
online_apply_session()

es = (global.idioma == 0)
col_oscuro = tex_col("OnlineLevelsColor", make_colour_rgb(89, 15, 16))      // texto de tarjetas
col_gris = make_colour_rgb(160, 120, 110)     // etiquetas grises de la ficha
col_teal = make_colour_rgb(0, 151, 132)       // fondo del explorador
col_teal_txt = make_colour_rgb(0, 150, 130)   // texto de pestañas inactivas

bloqueado_antes = false
pantalla = "hub"          // hub | lista | detalle | busqueda
popup_id = false          // ventana "IDENTIFICADOR"
pestana = 0               // 0 prometedores, 1 populares, 2 novedades, 3 búsqueda, 4 jugados (estrella), 5 creados (tu icono)
pagina = 0
paginas = 1
niveles = []
sel = undefined           // struct del nivel abierto
cargando = false
mensaje = ""
scroll = 0
volver_a = "lista"        // a dónde vuelve la ficha

reintentar_t = 0          // momento en que se puede pulsar "Reintentar" si no hay resultados
req_lista = -1
req_nivel = -1
req_datos = -1
accion_datos = ""

// Formulario de búsqueda
f_nombre = ""
f_creador = ""
foco = ""                 // "nombre" | "creador" | "id"
id_texto = ""

por_pagina = 10
card_x = 67; card_y0 = 56; card_paso = 54
det_x = 63; det_y = 49

estilos = ["SMB", "SMB3", "SMW", "NSMBU"]
temas = [scr_language(52), scr_language(53), scr_language(54), scr_language(55), scr_language(56), scr_language(57), scr_language(58), scr_language(59), scr_language(60), scr_language(61), scr_language(62), scr_language(63), scr_language(64), scr_language(65)]
// Los temas del curso salen siempre en inglés, como en SMM:WE 3.5.1
nombres_tema = ["Overworld", "Underground", "Underwater", "Desert", "Snow", "Sky", "Forest", "Ghost House", "Airship", "Castle", "Autumn", "Beach", "Mountain", "Volcano"]
pestanas_api = ["promising", "popular", "recent"]

txt = {
    explorar: scr_language(108), clasificaciones: scr_language(109), local: scr_language(110), sinfin: scr_language(111),
    prometedores: scr_language(112), populares: scr_language(113), novedades: scr_language(114), busqueda: scr_language(115),
    identificador: scr_language(116), estilo: scr_language(117), tema: scr_language(118), orden: scr_language(123),
    buscar: scr_language(124), cualquiera: scr_language(147), descargar: scr_language(143), id_nivel: scr_language(144),
    sin_record: scr_language(145), victorias: scr_language(146), nombre_nivel: scr_language(148), nombre_creador: scr_language(149),
    sin_desc: scr_language(190), cargando: scr_language(107), descargado: scr_language(178),
    jugar: tr("Jugar", "Play", "Jogar", "Gioca", "游玩"), record: "Record",
    vacio: tr("No se encontró resultados. Código: 029", "No results found. Code: 029", "Nenhum resultado encontrado. Código: 029", "Nessun risultato trovato. Codice: 029", "未找到结果。代码：029"),
    reintentar: tr("Reintentar", "Retry", "Tentar de novo", "Riprova", "重试"),
    pronto: tr("Próximamente", "Coming soon", "Em breve", "Prossimamente", "即将推出"),
    borrar_pregunta: tr("¿Quieres borrar este nivel de los Niveles Mundiales?\nNo se puede deshacer.", "Do you want to delete this course from Course World?\nThis cannot be undone.", "Quer apagar este nível dos Níveis Mundiais?\nIsso não pode ser desfeito.", "Vuoi eliminare questo livello dai Livelli Mondiali?\nNon si può annullare.", "要从世界关卡中删除这个关卡吗？\n此操作无法撤销。"),
    borrado: tr("Nivel borrado", "Course deleted", "Nível apagado", "Livello eliminato", "关卡已删除"),
    copiado: tr("ID copiado", "ID copied", "ID copiado", "ID copiato", "ID已复制")
}

// Ocultamos el fondo de la sala original: lo dibujamos nosotros
var _capas = layer_get_all()
for (var i = 0; i < array_length(_capas); i++)
{
    var _els = layer_get_all_elements(_capas[i])
    for (var j = 0; j < array_length(_els); j++)
        if (layer_get_element_type(_els[j]) == layerelementtype_background)
            layer_set_visible(_capas[i], false)
}

dentro = function(_mx, _my, _x, _y, _w, _h) {
    return (_mx >= _x && _my >= _y && _mx < _x + _w && _my < _y + _h)
}

recortar = function(_s, _ancho) {
    _s = string(_s)
    if (string_width(_s) <= _ancho) return _s
    while (string_length(_s) > 1 && string_width(_s + "...") > _ancho)
        _s = string_copy(_s, 1, string_length(_s) - 1)
    return _s + "..."
}

url_enc = function(_s) {
    var _h = "0123456789ABCDEF", _out = ""
    for (var i = 1; i <= string_length(_s); i++)
    {
        var _c = string_char_at(_s, i), _o = ord(_c)
        if ((_o >= 48 && _o <= 57) || (_o >= 65 && _o <= 90) || (_o >= 97 && _o <= 122) || _c == "-" || _c == "_") _out += _c
        else if (_o < 128) _out += "%" + string_char_at(_h, (_o div 16) + 1) + string_char_at(_h, (_o mod 16) + 1)
        else _out += _c
    }
    return _out
}

fecha = function(_unix) {
    // Las fechas de GameMaker son días desde el 30/12/1899 y el servidor manda segundos desde 1970
    // (date_inc_second en HTML5 sumaba 70 años de más)
    var _d = 25569 + _unix / 86400
    var _dd = date_get_day(_d), _mm = date_get_month(_d)
    return ((_dd < 10) ? "0" : "") + string(_dd) + "/" + ((_mm < 10) ? "0" : "") + string(_mm) + "/" + string(date_get_year(_d))
}

// Archivo donde se guarda un nivel descargado: "Nombre (CÓDIGO).swe"
ruta_descarga = function(_n) {
    var _nombre = ""
    for (var i = 1; i <= string_length(_n.name); i++)
    {
        var _c = string_char_at(_n.name, i)
        _nombre += (string_pos(_c, "\/:*?\"<>|") > 0) ? "_" : _c
    }
    return global.directorio + _nombre + " (" + _n.code + ").swe"
}

nombre_etiqueta = function(_t) {
    if (_t >= 0 && _t <= 13) return scr_language(52 + _t)
    if (_t == 14) return "Link"
    return "---"
}

pedir_lista = function() {
    cargando = true
    mensaje = ""
    niveles = []
    scroll = 0
    var _q = "/api/levels?page=" + string(pagina) + "&size=" + string(por_pagina)
    if (pestana <= 2)
        _q += "&sort=" + pestanas_api[pestana]
    else if (pestana == 4)
        _q += "&played=1"                                         // estrella: niveles que has jugado
    else if (pestana == 5)
        _q += "&sort=recent&author=" + url_enc(global.online_user) // tu icono: niveles que has creado
    else
    {
        _q += "&sort=" + ((filtros[6].valor == 0) ? "recent" : "oldest")
        if (f_nombre != "") _q += "&q=" + url_enc(f_nombre)
        if (f_creador != "") _q += "&author=" + url_enc(f_creador)
        if (filtros[0].valor > 0) _q += "&style=" + string(filtros[0].valor - 1)
        if (filtros[1].valor > 0) _q += "&theme=" + string(filtros[1].valor - 1)
        if (filtros[3].valor > 0) _q += "&days=" + string(dias_filtro[filtros[3].valor])
        if (filtros[7].valor > 0) _q += "&popularity=" + ((filtros[7].valor == 1) ? "most" : "least")
        if (filtros[2].valor > 0) _q += "&difficulty=" + string(filtros[2].valor)
        if (filtros[4].valor > 0) _q += "&cleared=" + ((filtros[4].valor == 1) ? "1" : "0")
        if (filtros[5].valor > 0) _q += "&reaction=" + ((filtros[5].valor == 1) ? "1" : "-1")
        if (filtros[8].valor > 0) _q += "&lang=" + string(filtros[8].valor - 1)
        if (filtros[9].valor > 0) _q += "&promising=" + ((filtros[9].valor == 1) ? "1" : "0")
        if (array_length(etiquetas_sel) > 0)
        {
            _q += "&tags=" + string(etiquetas_sel[0])
            if (array_length(etiquetas_sel) > 1) _q += "," + string(etiquetas_sel[1])
        }
    }
    req_lista = online_request("GET", _q, undefined)
}

abrir_por_id = function(_code) {
    _code = string_upper(string_trim(_code))
    if (_code == "") return;
    cargando = true
    mensaje = ""
    req_nivel = online_request("GET", "/api/levels/" + url_enc(_code), undefined)
}

cambiar_pestana = function(_p) {
    pestana = _p
    pagina = 0
    if (_p == 3)
    {
        pantalla = "busqueda"
        niveles = []
    }
    else
    {
        pantalla = "lista"
        pedir_lista()
    }
}

// Fundido como al entrar en Niveles Mundiales (lo dibuja obj_persistent): se oscurece, se hace
// el cambio de pantalla (_accion) y vuelve a aparecer desde negro
fundido_pend = undefined
fundido = function(_accion) {
    fundido_pend = _accion
    with (obj_persistent) { mode = 1; done = 0 }
}

// Barra de desplazamiento (igual en todas las pantallas, como en 3.5.1): carril fino y barrita
// de tamaño fijo; _f va de 0 (arriba) a 1 (abajo)
barra = function(_cx, _cy, _f, _c_carril = make_colour_rgb(0, 128, 112), _c_barrita = make_colour_rgb(52, 96, 100)) {
    draw_set_color(_c_carril)
    draw_rectangle(_cx + 374, _cy + 58, _cx + 377, _cy + 208, false)
    var _ty = _cy + 58 + round(134 * clamp(_f, 0, 1))
    draw_set_color(_c_barrita)
    draw_rectangle(_cx + 373, _ty, _cx + 378, _ty + 15, false)
    draw_rectangle(_cx + 372, _ty + 1, _cx + 379, _ty + 14, false)
}

// Esquinas animadas al pasar el ratón (las mismas que scr_anim_hover, para cualquier tamaño)
anim_hover = 0
esquinas = function(_x, _y, _w, _h) {
    anim_hover += 0.3
    draw_sprite_ext(spr_nm_buttons_hover, anim_hover, _x, _y, 1, 1, 0, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim_hover, _x + _w, _y, 1, 1, 270, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim_hover, _x, _y + _h, 1, 1, 90, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim_hover, _x + _w, _y + _h, 1, 1, 180, c_white, 1)
}


// Música de Niveles Mundiales (en SMM:WE 3.5.1 rm_course_world usa bg_super_experto y esta pista)
audio_stop_sound(snd_titlemusic)
audio_stop_sound(snd_titlemusic_modern)
audio_stop_sound(snd_titlemusic_night)
audio_stop_sound(snd_titlemusic_smw)
audio_stop_sound(snd_titlemusic_navidad)
if (!audio_is_playing(snd_super_experto))
    audio_play_sound(snd_super_experto, 99, true)

// ---- Formulario de búsqueda (mismas filas que SMM:WE 3.5.1) ----
// Historial y Reacción usan la cuenta (superados, jugados sin superar, votos); Idioma etiquetas es
// el idioma del juego de quien publicó el nivel; Prometedores son los niveles de la última semana
var _cual = txt.cualquiera
var _temas = [_cual]
for (var i = 0; i < 14; i++) array_push(_temas, nombres_tema[i])
var _idiomas = [_cual, tr("Español", "Spanish", "Espanhol", "Spagnolo", "西班牙语"), tr("Ingles", "English", "Inglês", "Inglese", "英语"),
                tr("Portugues", "Portuguese", "Português", "Portoghese", "葡萄牙语"), tr("Italiano", "Italian", "Italiano", "Italiano", "意大利语"), tr("Chino", "Chinese", "Chinês", "Cinese", "中文")]
filtros = [
    { x: 42,  y: 99,  titulo: scr_language(117), opciones: [_cual, "SMB", "SMB3", "SMW", "NSMBU"], valor: 0 },
    { x: 208, y: 99,  titulo: scr_language(118), opciones: _temas, valor: 0 },
    { x: 42,  y: 130, titulo: scr_language(119), opciones: [_cual, scr_language(125), scr_language(126), scr_language(127), scr_language(128)], valor: 0 },
    { x: 208, y: 130, titulo: scr_language(120), opciones: [_cual, scr_language(129), scr_language(130), scr_language(131), scr_language(132), scr_language(133), scr_language(134), scr_language(135), scr_language(136)], valor: 0 },
    { x: 42,  y: 160, titulo: scr_language(121), opciones: [_cual, scr_language(137), scr_language(138)], valor: 0 },
    { x: 208, y: 160, titulo: scr_language(122), opciones: [_cual, scr_language(139), scr_language(140)], valor: 0 },
    { x: 42,  y: 190, titulo: scr_language(123), opciones: [scr_language(141), scr_language(142)], valor: 0 },
    { x: 208, y: 190, titulo: scr_language(193), opciones: [_cual, scr_language(192), scr_language(195)], valor: 0 },
    { x: 42,  y: 220, titulo: scr_language(199), opciones: _idiomas, valor: 0 },
    { x: 208, y: 220, titulo: scr_language(198), opciones: [_cual, scr_language(197), scr_language(196)], valor: 0 }
]
dias_filtro = [0, 1, 2, 3, 4, 5, 6, 7, 30]
etiquetas_sel = []         // etiquetas elegidas en la sección ETIQUETAS (máximo 2, como en el original)
form_scroll = 0
arrastrando_barra = false

// ---- Clasificaciones (como en SMM:WE 3.5.1) ----
clasif_tab = 0            // 0 prometedores (creadores con más ¡Genial!), 1 Desafío de Mario Sin Fin
dificultad = 0            // Sin Fin: 0-3 = de 1 a 4 estrellas
clasif = []
clasif_hov = []
clasif_scroll = 0
req_clasif = -1
req_borrar = -1
reintentos_datos = 0
// Si el último nivel mundial no se pudo cargar, se avisa
if (variable_global_exists("nm_fallo_carga") && global.nm_fallo_carga)
{
    global.nm_fallo_carga = 0
    scr_toast(1, scr_language(96))
}
pedir_clasif = function() {
    cargando = true
    mensaje = ""
    clasif = []
    clasif_hov = []
    clasif_scroll = 0
    var _q = (clasif_tab == 0) ? "/api/rankings?type=creators" : "/api/rankings?type=endless&stars=" + string(dificultad + 1)
    req_clasif = online_request("GET", _q, undefined)
}
form_scroll_max = 155

// Vuelta de un nivel del Desafío de Mario Sin Fin, o se entra desde el menú principal
if (global.sf_activo || (variable_global_exists("sf_abrir") && global.sf_abrir))
{
    global.sf_abrir = 0
    pantalla = "sinfin"
    audio_stop_sound(snd_super_experto)
    instance_create_depth(0, 0, depth - 1, obj_sinfin)
}

hub_hover = ""   // botón del menú de Niveles Mundiales bajo el ratón (para el sonido)

// ================= MENÚ MULTIJUGADOR (1.2.0) =================
// De momento solo el diseño: los botones de juego todavía no hacen nada ("Próximamente")
mj = {
    titulo: tr("Multijugador", "Multiplayer", "Multijogador", "Multigiocatore", "多人游戏"),
    local_t: tr("Local", "Local", "Local", "Locale", "本地"),
    red_t: tr("En red", "Online", "Online", "Online", "联机"),
    local_b: tr("Multijugador local", "Local Multiplayer", "Multijogador local", "Multigiocatore locale", "本地多人"),
    red_b: tr("Multijugador en red", "Online Multiplayer", "Multijogador online", "Multigiocatore online", "联机多人"),
    red_titulo: tr("Juego en red", "Network Play", "Jogo em rede", "Gioco in rete", "网络游戏"),
    mundial: tr("Partida rápida", "Quick Match", "Partida rápida", "Partita rapida", "快速匹配"),
    amigos: tr("Con amigos", "With Friends", "Com amigos", "Con amici", "与好友"),
    coop: tr("Cooperativo", "Co-op", "Cooperativo", "Cooperativa", "合作"),
    comp: tr("Competitivo", "Versus", "Competitivo", "Sfida", "对战"),
    crear: tr("Crear sala", "Make a Room", "Criar sala", "Crea stanza", "创建房间"),
    buscar: tr("Buscar sala", "Find a Room", "Procurar sala", "Cerca stanza", "寻找房间")
}
mj_hover = ""
mj_aviso_t = 0                                  // hasta cuándo se ve el aviso "Próximamente"
mj_naranja = make_colour_rgb(222, 124, 0)
mj_marron = make_colour_rgb(92, 34, 18)
mj_pantalla_c = make_colour_rgb(150, 205, 255)

// Botones amarillos de cada pantalla: [x, y, acción, texto]
mj_botones = function() {
    if (pantalla == "multi")
        return [[64, 150, "local", mj.local_b], [208, 150, "red", mj.red_b]]
    return [[64, 93, "coop", mj.coop], [64, 162, "comp", mj.comp], [208, 93, "crear", mj.crear], [208, 162, "buscar", mj.buscar]]
}

// Arco grueso (para el símbolo de red)
mj_arco = function(_x, _y, _r, _g, _a1, _a2) {
    draw_primitive_begin(pr_trianglestrip)
    for (var i = 0; i <= 12; i++)
    {
        var _a = lerp(_a1, _a2, i / 12)
        draw_vertex(_x + lengthdir_x(_r, _a), _y + lengthdir_y(_r, _a))
        draw_vertex(_x + lengthdir_x(_r + _g, _a), _y + lengthdir_y(_r + _g, _a))
    }
    draw_primitive_end()
}

// Símbolo de red dibujado píxel a píxel (con curvas salía deforme a este tamaño);
// (_x, _y) es el centro de la base del punto; _s >= 13 usa el grande
mj_wifi_g = [
    "....#######....",
    "..###########..",
    ".###.......###.",
    "##...#####...##",
    "....#######....",
    "...###...###...",
    "...............",
    "......###......",
    "......###......"]
mj_wifi_p = [
    "..#######..",
    ".##.....##.",
    "##..###..##",
    "...#####...",
    "..##...##..",
    "...........",
    "....###....",
    "....###...."]
mj_wifi = function(_x, _y, _s, _c) {
    var _p = (_s >= 13) ? mj_wifi_g : mj_wifi_p
    var _h = array_length(_p), _w = string_length(_p[0])
    var _x0 = round(_x - _w / 2), _y0 = round(_y - _h)
    draw_set_colour(_c)
    for (var j = 0; j < _h; j++)
        for (var i = 0; i < _w; i++)
            if (string_char_at(_p[j], i + 1) == "#")
                draw_rectangle(_x0 + i, _y0 + j, _x0 + i, _y0 + j, false)   // el rectángulo relleno ya incluye el último píxel
}

// Rectángulo relleno en píxeles enteros (para que los dibujos salgan pixelados)
mj_px = function(_x1, _y1, _x2, _y2) {
    draw_rectangle(round(_x1), round(_y1), round(_x2), round(_y2), false)
}

// Rectángulo con las esquinas recortadas en escalón (_r píxeles)
mj_caja = function(_x1, _y1, _x2, _y2, _r) {
    for (var k = 0; k < _r; k++)
        mj_px(_x1 + _r - k, _y1 + k, _x2 - _r + k, _y1 + k)
    mj_px(_x1, _y1 + _r, _x2, _y2 - _r)
    for (var k = 0; k < _r; k++)
        mj_px(_x1 + k + 1, _y2 - _r + 1 + k, _x2 - k - 1, _y2 - _r + 1 + k)
}

// Botón "Jugar" pixelado (multijugador local y partida rápida); _hs: el ratón está encima
mj_boton_jugar = function(_bx, _by, _hs) {
    // Botón pixelado: borde marrón, relleno crema, círculo naranja con el triángulo de "jugar"
    draw_set_colour(mj_marron)
    mj_caja(_bx, _by, _bx + 43, _by + 15, 4)
    draw_set_colour(_hs ? c_white : make_colour_rgb(255, 236, 190))
    mj_caja(_bx + 1, _by + 1, _bx + 42, _by + 14, 3)
    draw_set_colour(mj_naranja)
    mj_caja(_bx + 3, _by + 3, _bx + 12, _by + 12, 3)
    draw_set_colour(c_white)
    for (var i = 0; i < 3; i++)
        mj_px(_bx + 6 + i, _by + 5 + i, _bx + 6 + i, _by + 10 - i)
    draw_set_halign(fa_left); draw_set_valign(fa_middle); draw_set_colour(mj_marron)
    draw_text(_bx + 16, _by + 7, mj_txt.start)
    if (_hs) esquinas(_bx, _by, 44, 16)
}

// Monitor de ordenador pixelado: marco oscuro, pantalla azul con brillo y pie
mj_monitor = function(_x, _y, _w, _h) {
    _x = round(_x); _y = round(_y)
    var _x1 = _x - _w div 2, _x2 = _x1 + _w - 1, _y2 = _y + _h - 1
    draw_set_colour(mj_marron)
    mj_caja(_x1, _y, _x2, _y2, 1)
    mj_px(_x - 2, _y2 + 1, _x + 1, _y2 + 4)
    mj_px(_x - 10, _y2 + 5, _x + 9, _y2 + 6)
    mj_cristal(_x1 + 2, _y + 2, _x2 - 2, _y2 - 2)
}

// Consola portátil pixelada: cuerpo oscuro con los extremos redondeados en escalón,
// pantalla azul con brillo y dos botoncitos
mj_consola = function(_x, _y, _w, _h) {
    _x = round(_x); _y = round(_y)
    var _x1 = _x - _w div 2, _x2 = _x1 + _w - 1, _y2 = _y + _h - 1
    draw_set_colour(make_colour_rgb(60, 60, 70))
    mj_caja(_x1, _y, _x2, _y2, 2)
    var _m = round(_w * 0.2)
    mj_cristal(_x1 + _m, _y + 2, _x2 - _m, _y2 - 2)
    draw_set_colour(make_colour_rgb(150, 150, 160))
    mj_px(_x1 + _m div 2 - 1, _y + _h div 3, _x1 + _m div 2, _y + _h div 3 + 1)
    mj_px(_x2 - _m div 2, _y2 - _h div 3 - 1, _x2 - _m div 2 + 1, _y2 - _h div 3)
}

// Pantalla azul con una franja de brillo en diagonal, en escalones de píxel
mj_cristal = function(_x1, _y1, _x2, _y2) {
    draw_set_colour(mj_pantalla_c)
    mj_px(_x1, _y1, _x2, _y2)
    var _w = _x2 - _x1, _h = _y2 - _y1
    draw_set_colour(make_colour_rgb(205, 232, 255))
    var _gr = max(1, round(_w * 0.12))
    for (var j = 0; j <= _h; j++)
    {
        var _bx = _x1 + round(_w * 0.62 - j * _w * 0.3 / max(1, _h))
        mj_px(_bx, _y1 + j, min(_x2, _bx + _gr - 1), _y1 + j)
    }
}

// Línea discontinua
mj_puntos = function(_x1, _y1, _x2, _y2) {
    draw_set_colour(mj_marron)
    var _l = point_distance(_x1, _y1, _x2, _y2), _d = point_direction(_x1, _y1, _x2, _y2)
    for (var i = 0; i < _l; i += 4)
    {
        var _e = min(i + 2, _l)
        draw_line(_x1 + lengthdir_x(i, _d), _y1 + lengthdir_y(i, _d), _x1 + lengthdir_x(_e, _d), _y1 + lengthdir_y(_e, _d))
    }
}

// Personaje pequeño de SMB (0 Mario, 1 Luigi, 2 Toad, 3 Toadette) con los pies en (_x, _suelo); sin animar
mj_pj = function(_n, _x, _suelo, _accion, _dir) {
    // Referencias directas: si se buscan por nombre, la exportación HTML5 los quita por no usarse
    var _spr
    if (_accion == "jump") _spr = [spr_SMB_mario_small_jump, spr_SMB_luigi_small_jump, spr_SMB_toad_small_jump, spr_SMB_toadette_small_jump][_n]
    else if (_accion == "walk") _spr = [spr_SMB_mario_small_walk, spr_SMB_luigi_small_walk, spr_SMB_toad_small_walk, spr_SMB_toadette_small_walk][_n]
    else _spr = [spr_SMB_mario_small_idle, spr_SMB_luigi_small_idle, spr_SMB_toad_small_idle, spr_SMB_toadette_small_idle][_n]
    draw_sprite_ext(_spr, 0, _x, _suelo - 24, 0.75 * _dir, 0.75, 0, c_white, 1)   // a 3/4, como en la referencia
}

// Bandera de meta: mástil gris con bola amarilla, base y bandera roja de SMB; (_x) es el mástil
mj_bandera = function(_x, _suelo) {
    var _gris = make_colour_rgb(120, 120, 130)
    draw_set_colour(_gris)
    draw_rectangle(_x, _suelo - 34, _x + 1, _suelo - 2, false)
    draw_roundrect_ext(_x - 4, _suelo - 3, _x + 5, _suelo, 2, 2, false)
    draw_set_colour(make_colour_rgb(255, 200, 0))
    draw_circle(_x + 0.5, _suelo - 36, 2, false)
    draw_sprite_ext(spr_SMB_flags, 1, _x + 18, _suelo - 33, -1, 1, 0, c_white, 1)
}

// Fondo naranja y cabecera (perfil, icono, título y botón del menú)
// Texto centrado con puntos suspensivos que van saliendo: el texto se queda quieto y solo cambian los puntos
texto_puntos = function(_x, _y, _t) {
    var _p = string_copy("...", 1, 1 + (current_time div 400) mod 3)
    draw_set_halign(fa_center)
    draw_text(_x, _y, _t)
    draw_set_halign(fa_left)
    draw_text(_x + ceil(string_width(_t) / 2), _y, _p)
    draw_set_halign(fa_center)
}
mj_cabecera = function(_cx, _cy, _mx, _my, _titulo, _fondo = true, _cabezas = []) {
    draw_sprite(spr_nm_bg, 0, _cx, _cy)
    if (_fondo)
    {
        draw_set_colour(mj_naranja)
        draw_rectangle(_cx, _cy + 28, _cx + 384, _cy + 216, false)
    }
    // Recuadro del perfil: con jugadores conectados se alarga a la derecha y, tras una rayita,
    // salen las cabezas de sus personajes
    var _n = array_length(_cabezas)
    var _w = (_n > 0) ? 26 + _n * 19 : 20
    var _px = _cx + 4, _py = _cy + 5
    draw_sprite_part(spr_nm_profile, 0, 0, 0, 10, 20, _px, _py)
    if (_w > 20) draw_sprite_part_ext(spr_nm_profile, 0, 10, 0, 1, 20, _px + 10, _py, _w - 20, 1, c_white, 1)
    draw_sprite_part(spr_nm_profile, 0, 10, 0, 10, 20, _px + _w - 10, _py)
    draw_sprite(spr_nm_player, clamp(global.jugador, 0, 3), _px, _py)
    if (_n > 0)
    {
        draw_set_colour(make_colour_rgb(200, 200, 200))
        draw_rectangle(_px + 22, _py + 4, _px + 22, _py + 15, false)
        for (var i = 0; i < _n; i++)
            draw_sprite(spr_nm_player, _cabezas[i], _px + 24 + i * 19, _py)
    }
    // Icono de red y título, a continuación del recuadro
    var _ix = _px + _w + 15
    mj_wifi(_ix, _cy + 21, 15, c_white)
    draw_set_colour(c_white); draw_set_halign(fa_left); draw_set_valign(fa_middle)
    draw_text(_ix + 13, _cy + 16, _titulo)
    draw_set_valign(fa_top)
    draw_sprite(spr_menu, 0, _cx + 361, _cy + 4)
    if (dentro(_mx, _my, 361, 4, 21, 22) && !instance_exists(obj_edit_menu)) esquinas(_cx + 361, _cy + 4, 21, 22)
}

// ================= MULTIJUGADOR LOCAL: SALA Y ELECCIÓN DE NIVEL =================
mj_cols = [make_colour_rgb(228, 32, 32), make_colour_rgb(20, 176, 30), make_colour_rgb(24, 84, 222), make_colour_rgb(238, 84, 160)]
mj_cols_osc = [make_colour_rgb(110, 10, 10), make_colour_rgb(8, 78, 12), make_colour_rgb(10, 30, 110), make_colour_rgb(125, 25, 75)]
mj_nombres_pj = ["MARIO", "LUIGI", "TOAD", "TOADETTE"]
mj_txt = {
    jugador: tr("Jugador", "Player", "Jogador", "Giocatore", "玩家"),
    esperando: tr("Esperando mando", "Waiting for controller", "Aguardando controle", "In attesa del controller", "等待手柄"),
    esperando_tec: tr("Esperando mando o teclado", "Waiting for controller or keyboard", "Aguardando controle ou teclado", "In attesa di controller o tastiera", "等待手柄或键盘"),
    conecta: tr("Pulsa un botón del mando o una tecla", "Press a controller button or a key", "Aperte um botão do controle ou uma tecla", "Premi un pulsante del controller o un tasto", "按手柄按钮或键盘按键"),
    elige: tr("Elegid personaje con las flechas", "Choose your character with the arrows", "Escolham o personagem com as setas", "Scegliete il personaggio con le frecce", "用方向键选择角色"),
    teclado: tr("Teclado", "Keyboard", "Teclado", "Tastiera", "键盘"),
    mando: tr("Mando", "Controller", "Controle", "Controller", "手柄"),
    start: "Start",
    niveles_t: tr("Elige un nivel", "Choose a course", "Escolha um nível", "Scegli un livello", "选择关卡"),
    mundiales: tr("Niveles Mundiales", "Course World", "Níveis Mundiais", "Livelli Mondiali", "世界关卡"),
    guardabot: tr("Guardabot", "Coursebot", "Guardabot", "Guardabot", "关卡机器人"),
    nivel_guardado: tr("Nivel guardado", "Saved course", "Nível salvo", "Livello salvato", "已保存的关卡"),
    buscar: tr("Buscar nivel...", "Search course...", "Procurar nível...", "Cerca livello...", "搜索关卡..."),
    ayuda_nivel: tr("Elige el nivel con el ratón", "Choose the course with the mouse", "Escolha o nível com o mouse", "Scegli il livello con il mouse", "用鼠标选择关卡"),
    // En el móvil la pantalla táctil hace de teclado
    pantalla: tr("Pantalla", "Screen", "Tela", "Schermo", "屏幕"),
    esperando_pan: tr("Esperando mando o pantalla", "Waiting for controller or screen", "Aguardando controle ou tela", "In attesa di controller o schermo", "等待手柄或屏幕"),
    conecta_pan: tr("Pulsa un botón del mando o toca una tarjeta", "Press a controller button or tap a card", "Aperte um botão do controle ou toque num cartão", "Premi un pulsante del controller o tocca una scheda", "按手柄按钮或点击卡片"),
    ayuda_nivel_pan: tr("Toca el nivel para jugarlo", "Tap a course to play it", "Toque no nível para jogar", "Tocca un livello per giocarlo", "点击关卡开始游戏"),
    sin_locales: tr("No tienes niveles guardados", "You have no saved courses", "Você não tem níveis salvos", "Non hai livelli salvati", "你没有保存的关卡")
}
mj_slots = []
mj_ejes = array_create(16, 0)
mj_pend_jug = undefined   // jugadores de la partida que empieza cuando llegue el nivel mundial
mj_reset_sala = function() {
    mj_slots = []
    for (var k = 0; k < 4; k++) mj_slots[k] = { pad: -1, pj: k }
    // Los mandos que ya estaban conectados entran al llegar a la sala sin volver a sonar
    mj_entrada_t = current_time + 600
}
mj_reset_sala()

mj_jugadores = function() {
    var _n = 0
    for (var k = 0; k < 4; k++) if (mj_slots[k].pad >= 0) _n++
    return _n
}

// Cabezas de los personajes elegidos (para la cabecera)
mj_cabezas = function() {
    var _c = []
    for (var k = 0; k < 4; k++) if (mj_slots[k].pad >= 0) array_push(_c, mj_slots[k].pj)
    return _c
}

// Siguiente personaje que no tenga otro jugador, empezando por _desde y avanzando en _dir
mj_pj_libre = function(_desde, _dir, _yo) {
    var _p = _desde
    repeat (4)
    {
        var _libre = true
        for (var k = 0; k < 4; k++)
            if (k != _yo && mj_slots[k].pad >= 0 && mj_slots[k].pj == _p) _libre = false
        if (_libre) return _p
        _p = (_p + _dir + 4) mod 4
    }
    return _desde
}

// Mandos: cada uno que se conecta ocupa el primer hueco libre; con las flechas (o el stick)
// cambia de personaje
mj_sala_step = function() {
    // Teclado: con cualquier tecla entra en el primer hueco libre (Jugador 1 si está libre,
    // si no el 2, etc.) y cambia de personaje con izquierda/derecha
    var _kb = -1
    for (var k = 0; k < 4; k++) if (mj_slots[k].pad == MJ_TECLADO) _kb = k
    if (_kb < 0)
    {
        if (foco == "" && keyboard_check_pressed(vk_anykey) && !keyboard_check_pressed(vk_escape) && !keyboard_check_pressed(vk_enter))
        {
            for (var k = 0; k < 4; k++) if (mj_slots[k].pad < 0) { _kb = k; break }
            if (_kb >= 0)
            {
                mj_slots[_kb].pad = MJ_TECLADO
                mj_slots[_kb].pj = mj_pj_libre(mj_slots[_kb].pj, 1, _kb)
                audio_play_sound(snd_aceptar, 0, false)
            }
        }
    }
    // Táctil/ratón: en el móvil se entra tocando una tarjeta libre; las flechas de la tarjeta del
    // jugador de teclado/pantalla cambian de personaje
    var _tq = -1, _tdir = 0
    if (pantalla == "mj_local" && mouse_check_button_pressed(mb_left) && !instance_exists(obj_edit_menu))
    {
        var _mx = mouse_x - camera_get_view_x(view_get_camera(0)), _my = mouse_y - camera_get_view_y(view_get_camera(0))
        for (var k = 0; k < 4; k++)
        {
            var _x0 = 7 + k * 94
            if (_mx >= _x0 && _mx <= _x0 + 87 && _my >= 48 && _my <= 179)
            {
                _tq = k
                if (_my >= 30 + 48 && _my <= 66 + 48) _tdir = (_mx < _x0 + 22) ? -1 : ((_mx > _x0 + 65) ? 1 : 0)
            }
        }
    }
    if (_kb < 0 && _tq >= 0 && obj_persistent.modo_android == 1 && mj_slots[_tq].pad < 0)
    {
        for (var k = 0; k < 4; k++) if (mj_slots[k].pad < 0) { _kb = k; break }
        mj_slots[_kb].pad = MJ_TECLADO
        mj_slots[_kb].pj = mj_pj_libre(mj_slots[_kb].pj, 1, _kb)
        audio_play_sound(snd_aceptar, 0, false)
    }
    else if (_kb >= 0 && _tq == _kb && _tdir != 0)
    {
        mj_slots[_kb].pj = mj_pj_libre((mj_slots[_kb].pj + _tdir + 4) mod 4, _tdir, _kb)
        audio_stop_sound(snd_panel_right_move)
        audio_play_sound(snd_panel_right_move, 0, false)
    }
    else if (_kb >= 0)
    {
        var _hk = (foco != "") ? 0 : (keyboard_check_pressed(vk_right) || keyboard_check_pressed(global.derecha)) - (keyboard_check_pressed(vk_left) || keyboard_check_pressed(global.izquierda))
        if (_hk != 0)
        {
            mj_slots[_kb].pj = mj_pj_libre((mj_slots[_kb].pj + _hk + 4) mod 4, _hk, _kb)
            audio_stop_sound(snd_panel_right_move)
            audio_play_sound(snd_panel_right_move, 0, false)
        }
    }
    for (var k = 0; k < 4; k++)
        if (mj_slots[k].pad >= 0 && mj_slots[k].pad != MJ_TECLADO && !gamepad_is_connected(mj_slots[k].pad))
        {
            mj_slots[k].pad = -1
            audio_play_sound(snd_back, 0, false)
        }
    // Se recorren todos los huecos: en el navegador los mandos pueden no estar seguidos (0, 2...)
    for (var g = 0; g < 16; g++)
    {
        if (!gamepad_is_connected(g)) continue
        var _k = -1
        for (var k = 0; k < 4; k++) if (mj_slots[k].pad == g) _k = k
        if (_k < 0)
        {
            for (var k = 0; k < 4; k++) if (mj_slots[k].pad < 0) { _k = k; break }
            if (_k < 0) continue
            mj_slots[_k].pad = g
            mj_slots[_k].pj = mj_pj_libre(mj_slots[_k].pj, 1, _k)
            mj_ejes[g] = 0
            if (current_time > mj_entrada_t) audio_play_sound(snd_aceptar, 0, false)
            continue
        }
        var _h = gamepad_button_check_pressed(g, gp_padr) - gamepad_button_check_pressed(g, gp_padl)
        var _ax = gamepad_axis_value(g, gp_axislh)
        var _est = (_ax > 0.5) - (_ax < -0.5)
        if (_est != mj_ejes[g])
        {
            if (_est != 0 && _h == 0) _h = _est
            mj_ejes[g] = _est
        }
        if (_h != 0)
        {
            mj_slots[_k].pj = mj_pj_libre((mj_slots[_k].pj + _h + 4) mod 4, _h, _k)
            audio_stop_sound(snd_panel_right_move)
            audio_play_sound(snd_panel_right_move, 0, false)
        }
    }
}

// Algún jugador conectado ha pulsado Start en su mando
mj_start_mando = function() {
    for (var k = 0; k < 4; k++)
        if (mj_slots[k].pad >= 0 && mj_slots[k].pad != MJ_TECLADO && gamepad_button_check_pressed(mj_slots[k].pad, gp_start)) return true
    return false
}

// Elección de nivel: pestaña 0 Niveles Mundiales (populares del servidor), 1 Guardabot (guardados)
mj_tab = 0
mj_mundo = []
mj_locales = []
mj_busca = ""         // buscador de la elección de nivel
mj_busca_t = 0        // cuándo se escribió por última vez (se busca al dejar de escribir)
mj_busca_env = ""     // lo último que se buscó en el servidor
// Lista que se enseña: los mundiales ya vienen buscados del servidor; los de Guardabot se filtran aquí
mj_lista = function() {
    if (mj_tab == 0) return mj_mundo
    if (mj_busca == "") return mj_locales
    var _r = [], _b = string_lower(mj_busca)
    for (var i = 0; i < array_length(mj_locales); i++)
        if (string_pos(_b, string_lower(mj_locales[i])) > 0) array_push(_r, mj_locales[i])
    return _r
}
mj_scroll = 0
mj_hov_n = []
mj_cargando = false
mj_msg = ""
req_mj = -1
mj_pedir_mundo = function() {
    mj_cargando = true
    mj_msg = ""
    mj_mundo = []
    mj_busca_env = mj_busca
    req_mj = online_request("GET", "/api/levels?page=0&size=20&sort=popular" + ((mj_busca != "") ? "&q=" + url_enc(mj_busca) : ""), undefined)
}
mj_leer_locales = function() {
    mj_locales = []
    var _l = ds_list_create()
    if IS_WEB
        web_index_list(global.directorio, _l)
    else
        for (var _f = file_find_first(global.directorio + "*.swe", 0); _f != ""; _f = file_find_next())
            ds_list_add(_l, _f)
    file_find_close()
    for (var i = 0; i < ds_list_size(_l); i++)
        if (_l[| i] != "_online_tmp.swe") array_push(mj_locales, _l[| i])
    ds_list_destroy(_l)
}
mj_abrir_niveles = function() {
    pantalla = "mj_niveles"
    mj_scroll = 0
    mj_leer_locales()
    if (mj_tab == 0) mj_pedir_mundo()
}

// Botón Start (diseño del botón Salir de una partida del Desafío Sin Fin)
mj_start_x = 330
mj_start_y = 190

// ================= MULTIJUGADOR EN RED =================
// Partida rápida (Cooperativo / Competitivo) y Con amigos (Crear sala con código, Buscar sala:
// públicas o por código). La conexión y los mensajes están en scr_multijugador (mp_*).
rt = {
    buscar_t: tr("Buscar sala", "Find a Room", "Procurar sala", "Cerca stanza", "寻找房间"),
    sala: tr("Sala", "Room", "Sala", "Stanza", "房间"),
    codigo: tr("Código de sala", "Room code", "Código da sala", "Codice stanza", "房间代码"),
    unirse: tr("Unirse", "Join", "Entrar", "Entra", "加入"),
    elegir: tr("Elegir nivel", "Choose level", "Escolher nível", "Scegli livello", "选择关卡"),
    editor: tr("Editor", "Editor", "Editor", "Editor", "编辑器"),
    editar: tr("Editar", "Edit", "Editar", "Modifica", "编辑"),
    esperando_ed: tr("Esperando a que el anfitrión empiece a editar", "Waiting for the host to start editing", "Esperando o anfitrião começar a editar", "In attesa che l'host inizi a modificare", "等待房主开始编辑"),
    publica: tr("Pública", "Public", "Pública", "Pubblica", "公开"),
    privada: tr("Privada", "Private", "Privada", "Privata", "私密"),
    conectando: tr("Conectando", "Connecting", "Conectando", "Connessione", "连接中"),
    buscando: tr("Buscando jugadores", "Looking for players", "Procurando jogadores", "Ricerca giocatori", "正在寻找玩家"),
    esperando: tr("Esperando jugadores", "Waiting for players", "Esperando jogadores", "In attesa di giocatori", "等待玩家"),
    esperando_host: tr("Esperando a que el anfitrión elija nivel", "Waiting for the host to choose a level", "Esperando o anfitrião escolher o nível", "In attesa che l'host scelga il livello", "等待房主选择关卡"),
    cargando: tr("Cargando nivel", "Loading level", "Carregando nível", "Caricamento livello", "正在加载关卡"),
    sin_salas: tr("No hay salas públicas. ¡Crea una!", "No public rooms. Make one!", "Não há salas públicas. Crie uma!", "Nessuna stanza pubblica. Creane una!", "没有公开房间，创建一个吧！"),
    anfitrion: tr("Anfitrión", "Host", "Anfitrião", "Host", "房主"),
    tu: tr("Tú", "You", "Você", "Tu", "你"),
    faltan: tr("Hacen falta 2 jugadores", "You need 2 players", "São precisos 2 jogadores", "Servono 2 giocatori", "需要 2 名玩家"),
    busca_coop: tr("Buscando jugadores para el modo cooperativo.", "Looking for players for co-op mode.", "Procurando jogadores para o modo cooperativo.", "Ricerca giocatori per la modalità cooperativa.", "正在寻找合作模式的玩家。"),
    busca_comp: tr("Buscando jugadores para el modo competitivo.", "Looking for players for versus mode.", "Procurando jogadores para o modo competitivo.", "Ricerca giocatori per la modalità competitiva.", "正在寻找对战模式的玩家。"),
    espera: tr("Espera un momento", "Please wait", "Espere um momento", "Attendi un momento", "请稍候"),
    encontrados: tr("¡Jugadores encontrados! Cargando nivel", "Players found! Loading level", "Jogadores encontrados! Carregando nível", "Giocatori trovati! Caricamento livello", "已找到玩家！正在加载关卡"),
    lenta: tr("La conexión a internet no es lo suficientemente rápida\ny podrían producirse dificultades durante la partida.", "Your internet connection is not fast enough\nand there may be problems during the game.", "A conexão à internet não é rápida o suficiente\ne podem ocorrer problemas durante a partida.", "La connessione a internet non è abbastanza veloce\ne potrebbero esserci problemi durante la partita.", "网络连接速度不够快，\n游戏中可能会出现问题。"),
    cambiar: tr("Izquierda/derecha: cambiar personaje", "Left/right: change character", "Esquerda/direita: trocar personagem", "Sinistra/destra: cambia personaggio", "左/右：更换角色"),
}
red_error_txt = function(_e) {
    switch (_e)
    {
        case "sala_llena": return tr("La sala está llena", "The room is full", "A sala está cheia", "La stanza è piena", "房间已满")
        case "sala_jugando": return tr("Esa sala ya está jugando", "That room is already playing", "Essa sala já está jogando", "Quella stanza sta già giocando", "该房间正在游戏中")
        case "sala_no_existe": return tr("No existe ninguna sala con ese código", "There is no room with that code", "Não existe sala com esse código", "Nessuna stanza con quel codice", "没有该代码的房间")
        case "faltan_jugadores": return rt.faltan
        case "desconectado": return tr("Se ha perdido la conexión", "Connection lost", "A conexão caiu", "Connessione persa", "连接已断开")
    }
    return _e
}
red_codigo = ""        // código escrito en Buscar sala
red_busca_modo = "coop"// partida rápida: modo que se busca
red_busca_t = 0        // cuándo hubo por primera vez 2 jugadores (el anfitrión empieza al rato)
red_lista_t = 0        // cuándo se vuelve a pedir la lista de salas públicas
red_cargando = false   // descargando el nivel que ha elegido el anfitrión
mj_pend_red = undefined// mensaje "empezar" del nivel que se está descargando

// Usa el nivel descargado: jugarlo (también en multijugador) o guardarlo en Descargas
usar_datos = function(r)
{
if (!IS_WEB && !directory_exists(global.directorio))
    directory_create(global.directorio)
if (accion_datos == "jugar")
{
    online_write_level(global.directorio + ONLINE_TMP_LEVEL, r.data)
    global.levelguardabot = ONLINE_TMP_LEVEL
    global.level_g = 1
    global.online_return = 1
    // Modo Niveles Mundiales de OpenWE: obj_mariostart muestra la presentación y la pausa los datos
    global.nm_play = 1
    global.level_name = sel.name
    global.author = sel.author
    global.level_id = sel.code
    global.number_like = variable_struct_exists(sel, "likes") ? sel.likes : 0
    global.nm_voto = variable_struct_exists(r, "vote") ? r.vote : 0   // 1 ¡Genial!, -1 ¡Así no!, 0 sin votar
    global.intentos = string(sel.plays)
    global.tag1_pub = nombre_etiqueta(sel.tag1)
    global.tag2_pub = nombre_etiqueta(sel.tag2)
    global.record = "0"
    global.style_course = sel.style
    // Multijugador local: empieza la partida con los jugadores de la sala
    if (!is_undefined(mj_pend_jug)) { mj_empezar(mj_pend_jug); mj_pend_jug = undefined }
    // Multijugador en red: con los jugadores de la sala, la semilla y el retraso del servidor
    if (!is_undefined(mj_pend_red)) { var _e = mj_pend_red; mj_pend_red = undefined; red_cargando = false; mp_empezar_partida(mp_jugadores(), _e.semilla, _e.retraso) }
    room_goto(rm_guardabot_play)
}
else
{
    SaveStringToFile(ruta_descarga(sel), r.data)
    audio_play_sound(snd_1up, 0, false)
    scr_toast(0, txt.descargado)
}
}
red_presenta_t = 0      // multijugador en red: cuándo empezó la presentación de los jugadores (0 = no hay)
red_datos_pend = undefined // nivel ya descargado que espera a que acabe la presentación
red_busca_n = 0         // partida rápida: cuántos jugadores había la última vez (para ver si cambia)
red_cuenta_t = 0        // partida rápida con 4: cuándo empezó la cuenta atrás (0 = no hay)
red_quiere = false      // partida rápida: alguien ha pulsado Jugar y se espera a la lista de niveles
red_presenta_jug = []   // jugadores que se presentan antes de empezar
mj_red_niv = false     // la elección de nivel es para la sala en red
// Al volver de un nivel en red se vuelve a la sala
if (!is_undefined(global.mp_sala))
{
    // Volviendo de un nivel en red: a la sala, o a buscar otra vez si era partida rápida
    if (variable_struct_exists(global.mp_sala, "rapida") && global.mp_sala.rapida)
    {
        pantalla = "red_busca"
        red_busca_modo = global.mp_sala.modo
        mj_pedir_mundo()
    }
    else pantalla = "red_sala"
}

// Nombre del modo de una sala: cooperativo, competitivo o editor
function red_modo_txt(_m) {
    if (_m == "comp") return mj.comp
    if (_m == "edit") return rt.editor
    return mj.coop
}
