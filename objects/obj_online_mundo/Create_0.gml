/// @description Niveles Mundiales (diseño de SMM:WE 3.5.1, servidor online propio)
online_load_session()
online_apply_session()
est_envia()   // lo jugado, para la ficha

es = (global.idioma == 0)
col_oscuro = tex_col("OnlineLevelsColor", make_colour_rgb(89, 15, 16))      // texto de tarjetas
col_gris = make_colour_rgb(160, 120, 110)     // etiquetas grises de la ficha
col_teal = make_colour_rgb(0, 151, 132)       // fondo del explorador
col_teal_txt = make_colour_rgb(0, 150, 130)   // texto de pestañas inactivas

bloqueado_antes = false
pantalla = "hub"          // hub | lista | detalle | busqueda
if (global.apk_red) pantalla = "red"   // web dentro de la APK: solo el multijugador en red
popup_id = false          // ventana "IDENTIFICADOR"
pestana = 0               // 0 prometedores, 1 populares, 2 novedades, 3 búsqueda, 4 jugados (estrella), 5 creados (tu icono), 8 kaizo
pest_orden = [0, 8, 1, 2]  // las pestañas de izquierda a derecha, como en la 3.6.0 (la lupa pequeña es la 3)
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
    // Android TV: mientras se dibuja, cada zona que se comprueba con el ratón es un botón; se
    // apunta para que el mando pueda ir saltando entre ellas (obj_persistent)
    if (tv_grabando && _mx == tv_gmx && _my == tv_gmy) array_push(tv_zonas_nuevas, [_x, _y, _w, _h])
    return (_mx >= _x && _my >= _y && _mx < _x + _w && _my < _y + _h)
}
// Android TV: guardar las zonas de botón vistas en el último dibujado (sin las que están dentro de otra,
// como el perfil dentro de la tarjeta de un nivel: ese solo se elige al abrir el nivel)
tv_guardar_zonas = function(cx, cy)
{
    if (!tv_grabando) exit
    tv_grabando = false
    var _z = tv_zonas_nuevas, _n = array_length(_z), _r = []
    for (var _i = 0; _i < _n; _i++)
    {
        var _a = _z[_i]
        if (_a[2] < 4 || _a[3] < 4 || _a[2] > 300 || _a[3] > 150) continue
        var _fuera = false
        for (var _j = 0; _j < _n; _j++)
        {
            var _b = _z[_j]
            if (_j == _i || (_b[0] == _a[0] && _b[1] == _a[1] && _b[2] == _a[2] && _b[3] == _a[3])) continue
            if (_b[2] > 300 || _b[3] > 150) continue
            if (_a[0] >= _b[0] && _a[1] >= _b[1] && _a[0] + _a[2] <= _b[0] + _b[2] && _a[1] + _a[3] <= _b[1] + _b[3]) { _fuera = true; break }
        }
        if (_fuera) continue
        var _rep = false
        for (var _j = 0; _j < array_length(_r); _j++) if (_r[_j][0] == cx + _a[0] && _r[_j][1] == cy + _a[1]) _rep = true
        if (!_rep) array_push(_r, [cx + _a[0], cy + _a[1], cx + _a[0] + _a[2], cy + _a[1] + _a[3]])
    }
    tv_zonas = _r
}
tv_grabando = false
tv_gmx = 0
tv_gmy = 0
tv_zonas_nuevas = []
tv_zonas = []        // zonas del último dibujado, en coordenadas de la sala: [x1, y1, x2, y2]
tv_rueda = 0         // rueda simulada por el mando (para bajar en las listas)
tv_rueda_pend = 0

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

pedir_lista = function(_anadir = false) {
    cargando = true
    mensaje = ""
    lista_anadir = _anadir
    if (!_anadir)
    {
        niveles = []
        scroll = 0
        lis_cierra()
    }
    var _q = "/api/levels?page=" + string(pagina) + "&size=" + string(por_pagina)
    if (pestana <= 2)
        _q += "&sort=" + pestanas_api[pestana]
    else if (pestana == 8)
        _q += "&sort=kaizo"
    else if (pestana == 4)
        _q += "&played=1" + ((perfil_de != "") ? "&of=" + url_enc(perfil_de) : "")                                         // estrella: niveles que has jugado
    else if (pestana == 5)
        _q += "&sort=recent&author=" + url_enc((perfil_de != "") ? perfil_de : global.online_user) // tu icono: niveles que has creado
    else if (pestana == 6)
        _q += "&sort=recent&reaction=1" + ((perfil_de != "") ? "&of=" + url_enc(perfil_de) : "")                          // ficha: niveles que te han gustado
    else if (pestana == 7)
        _q += "&sort=recent&first=1" + ((perfil_de != "") ? "&of=" + url_enc(perfil_de) : "")                             // ficha: los que superaste el primero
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
        if (filtros[8].valor > 0) _q += "&kaizo=" + ((filtros[8].valor == 1) ? "1" : "0")
        if (filtros[9].valor > 0) _q += "&promising=" + ((filtros[9].valor == 1) ? "1" : "0")
        if (array_length(etiquetas_sel) > 0)
        {
            _q += "&tags=" + string(etiquetas_sel[0])
            if (array_length(etiquetas_sel) > 1) _q += "," + string(etiquetas_sel[1])
        }
    }
    req_lista = online_request("GET", _q, undefined)
}

abrir_por_id_ultimo = ""
abrir_por_id = function(_code) {
    _code = string_upper(string_trim(_code))
    if (_code == "") return;
    cargando = true
    mensaje = ""
    abrir_por_id_ultimo = _code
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
capa_hub = 0          // qué parte del menú se dibuja (Draw)
fundido = function(_accion) {
    fundido_pend = _accion
    with (obj_persistent) { mode = 1; done = 0 }
}

// Barra de desplazamiento (igual en todas las pantallas, como en 3.5.1): carril fino y barrita
// de tamaño fijo; _f va de 0 (arriba) a 1 (abajo)
barra = function(_cx, _cy, _f, _c_carril = make_colour_rgb(0, 128, 112), _c_barrita = make_colour_rgb(52, 96, 100)) {
    _cx += floor(global.vdx)   // pegada al borde de lo que se ve
    draw_set_color(_c_carril)
    var _vb = floor(global.vdy)
    draw_rectangle(_cx + 374, _cy + 58 - _vb, _cx + 377, _cy + 208 + _vb, false)
    var _ty = _cy + 58 - _vb + round((134 + 2 * _vb) * clamp(_f, 0, 1))
    draw_set_color(_c_barrita)
    draw_rectangle(_cx + 373, _ty, _cx + 378, _ty + 15, false)
    draw_rectangle(_cx + 372, _ty + 1, _cx + 379, _ty + 14, false)
}

// Pestañas de arriba: si la pantalla es más ancha se reparten de lado a lado. pest_x: dónde cae ahí una posición de
// los 384 de siempre; pest_dibujar: la pestaña estirada solo por el centro, con sus esquinas igual
pest_x = function(_v) {
    return round(_v * (384 + 2 * global.vdx) / 384 - global.vdx)
}
pest_dibujar = function(_spr, _sub, _x, _y, _w, _esc, _col) {
    var _sw = sprite_get_width(_spr), _sh = sprite_get_height(_spr), _b = 4
    draw_sprite_part_ext(_spr, _sub, 0, 0, _b, _sh, _x, _y, _esc, _esc, _col, 1)
    draw_sprite_part_ext(_spr, _sub, _b, 0, _sw - 2 * _b, _sh, _x + _b * _esc, _y, (_w - 2 * _b * _esc) / (_sw - 2 * _b), _esc, _col, 1)
    draw_sprite_part_ext(_spr, _sub, _sw - _b, 0, _b, _sh, _x + _w - _b * _esc, _y, _esc, _esc, _col, 1)
}
// Fondo de dibujitos que se mueve: hasta los bordes de lo que se ve (si no, desaparecían de golpe antes de llegar)
vb_antes = floor(global.vdy)
// Menú de Niveles Mundiales: cuánto se separan los botones de arriba y los de abajo si se ve más alto
hub_sep = function() { return round(0.35 * floor(global.vdy)) }
mosaico = function(_spr, _cx, _cy, _w, _h, _alfa = 1, _esc = 1) {
    var _d = current_time / 35, _dx = _w - (_d mod _w), _dy = _h - (_d mod _h)
    var _nx = ceil(global.vdx / _w) + 1, _ny = ceil(global.vdy / _h) + 1
    for (var _i = -_nx; _i * _w < 384 + global.vdx; _i++)
        for (var _j = -_ny; _j * _h < 216 + global.vdy; _j++)
        {
            // En HD, a píxeles enteros de la pantalla: a medias los dibujitos cambiaban de forma al moverse
            var _px = _cx + _i * _w + _dx, _py = _cy + _j * _h + _dy
            if (global.hd)
            {
                _px = vista_x() + round((_px - vista_x()) * global.pantalla_k) / global.pantalla_k
                _py = vista_y() + round((_py - vista_y()) * global.pantalla_ky) / global.pantalla_ky
            }
            draw_sprite_ext(_spr, 0, _px, _py, _esc, _esc, 0, c_white, _alfa)
        }
}

// Esquinas animadas al pasar el ratón (las mismas que scr_anim_hover, para cualquier tamaño)
anim_hover = 0
esquinas = function(_x, _y, _w, _h) {
    anim_hover += 0.3
    esquina_hover(spr_nm_buttons_hover, anim_hover, _x, _y, 1, 1, 0, c_white, 1)
    esquina_hover(spr_nm_buttons_hover, anim_hover, _x + _w, _y, 1, 1, 270, c_white, 1)
    esquina_hover(spr_nm_buttons_hover, anim_hover, _x, _y + _h, 1, 1, 90, c_white, 1)
    esquina_hover(spr_nm_buttons_hover, anim_hover, _x + _w, _y + _h, 1, 1, 180, c_white, 1)
}


// Música de Niveles Mundiales (en SMM:WE 3.5.1 rm_course_world usa bg_super_experto y esta pista)
snd3dw_stop(snd_titlemusic)
snd3dw_stop(snd_titlemusic_modern)
snd3dw_stop(snd_titlemusic_night)
snd3dw_stop(snd_titlemusic_night_normal)
snd3dw_stop(snd_titlemusic_smw)
snd3dw_stop(snd_titlemusic_navidad)
if (global.hist_activo || global.hist_abrir) snd3dw_stop(snd_super_experto)   // el Modo Historia usa esta sala, pero no es de Niveles Mundiales
else if (!snd3dw_playing(snd_super_experto))
    snd3dw_play(snd_super_experto, 99, true)

// ---- Formulario de búsqueda (mismas filas que SMM:WE 3.5.1) ----
// Historial y Reacción usan la cuenta (superados, jugados sin superar, votos); Kaizo (en la
// 3.6.0, donde antes estaba Idioma etiquetas) y Prometedores son los que llevan la calavera o la estrella
var _cual = txt.cualquiera
var _temas = [_cual]
for (var i = 0; i < 14; i++) array_push(_temas, nombres_tema[i])
filtros = [
    { x: 42,  y: 99,  titulo: scr_language(117), opciones: [_cual, "SMB", "SMB3", "SMW", "NSMBU", "SM3DW", "NEWER"], valor: 0 },
    { x: 208, y: 99,  titulo: scr_language(118), opciones: _temas, valor: 0 },
    { x: 42,  y: 130, titulo: scr_language(119), opciones: [_cual, scr_language(125), scr_language(126), scr_language(127), scr_language(128)], valor: 0 },
    { x: 208, y: 130, titulo: scr_language(120), opciones: [_cual, scr_language(129), scr_language(130), scr_language(131), scr_language(132), scr_language(133), scr_language(134), scr_language(135), scr_language(136)], valor: 0 },
    { x: 42,  y: 160, titulo: scr_language(121), opciones: [_cual, scr_language(137), scr_language(138)], valor: 0 },
    { x: 208, y: 160, titulo: scr_language(122), opciones: [_cual, scr_language(139), scr_language(140)], valor: 0 },
    { x: 42,  y: 190, titulo: scr_language(123), opciones: [scr_language(141), scr_language(142)], valor: 0 },
    { x: 208, y: 190, titulo: scr_language(193), opciones: [_cual, scr_language(192), scr_language(195)], valor: 0 },
    { x: 42,  y: 220, titulo: "KAIZO", opciones: [_cual, "Kaizo", tr("No Kaizo", "Not Kaizo", "Não Kaizo", "Non Kaizo", "非Kaizo")], valor: 0 },
    { x: 208, y: 220, titulo: scr_language(198), opciones: [_cual, scr_language(197), scr_language(196)], valor: 0 }
]
dias_filtro = [0, 1, 2, 3, 4, 5, 6, 7, 30]
etiquetas_sel = []         // etiquetas elegidas en la sección ETIQUETAS (máximo 2, como en el original)
form_scroll = 0
arrastrando_barra = false

// ---- Clasificaciones (como en SMM:WE 3.5.1) ----
clasif_tab = 0            // 0 prometedores (creadores con más ¡Genial!), 1 Desafío de Mario Sin Fin, 2 Kaizo (récords en sus niveles)
clasif_pest = [[0, 0, 95], [2, 97, 191], [1, 193, 384]]   // pestañas de izquierda a derecha, como en la 3.6.0: [cuál, desde, hasta]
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
    // Si es un nivel de la lista, se ofrece arreglarlo y volver a entrar
    if (global.levelguardabot == ONLINE_TMP_LEVEL && file_exists(global.directorio + ONLINE_TMP_LEVEL) && is_undefined(global.mp_sala) && !global.mj_activo && global.sf_activo == 0 && global.hist_activo == 0)
    {
        repara_v = variable_global_exists("nm_vuelta") ? global.nm_vuelta : undefined
        repara_pregunta(function() {
            var _c = nivel_repara(global.directorio + ONLINE_TMP_LEVEL, global.directorio + ONLINE_TMP_LEVEL)
            if (!_c.ok) { snd3dw_play(snd_wrong, 0, false); scr_toast(1, repara_texto_no()); exit }
            global.nm_vuelta = repara_v
            global.level_g = 1
            global.online_return = 1
            global.ms = 0
            global.ms_check = 0
            global.nm_play = 1
            room_goto(rm_guardabot_play)
        })
    }
    else scr_toast(1, scr_language(96))
}
pedir_clasif = function() {
    cargando = true
    mensaje = ""
    clasif = []
    clasif_hov = []
    clasif_scroll = 0
    var _q = "/api/rankings?type=creators"
    if (clasif_tab == 1) _q = "/api/rankings?type=endless&stars=" + string(dificultad + 1)
    if (clasif_tab == 2) _q = "/api/rankings?type=kaizo"
    req_clasif = online_request("GET", _q, undefined)
}
form_scroll_max = 155

// Vuelta de un nivel del Desafío de Mario Sin Fin, o se entra desde el menú principal
if (global.sf_activo || (variable_global_exists("sf_abrir") && global.sf_abrir))
{
    global.sf_abrir = 0
    pantalla = "sinfin"
    snd3dw_stop(snd_super_experto)
    if (global.sf_activo || !online_logged_in())
        instance_create_depth(0, 0, depth - 1, obj_sinfin)
    else
    {
        // Desde el menú principal también se espera a la partida de la nube (carga roja)
        sinfin_nube_pedir()
        fundido_pend = function() { instance_create_depth(0, 0, depth - 1, obj_sinfin) }
    }
}

// Modo Historia (obj_historia): se entra desde el menú principal o se vuelve de un encargo
if (global.hist_activo || global.hist_abrir)
{
    pantalla = "supermundo"
    instance_create_depth(0, 0, depth - 1, obj_historia)
}
// Vuelta de un nivel de un supermundo, o se entra desde el menú principal (Crear un mundo, Mundobot)
else if (global.sm_activo || global.sm_abrir != "")
{
    pantalla = "supermundo"
    instance_create_depth(0, 0, depth - 1, obj_supermundo)
}
// Vuelta de una contrarreloj Ninji
else if (global.nj_activo)
{
    pantalla = "supermundo"
    instance_create_depth(0, 0, depth - 1, obj_nj_menu)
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
    px_roundrect(_x - 4, _suelo - 3, _x + 5, _suelo, 2, 2, false)
    draw_set_colour(make_colour_rgb(255, 200, 0))
    px_circulo(_x + 0.5, _suelo - 36, 2, false)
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
    _cy -= floor(global.vdy)   // pegada arriba del todo
    vista_cabecera(_cx, _cy)
    draw_sprite_ext(spr_nm_robot, 0, _cx + 198, _cy + (global.hd ? 10.5 : 13) + sin(current_time / 400) * 2, 1, 1, 360 - ((current_time * (global.hd ? 0.06 : 0.08)) mod 360), c_white, 1)   // el robot, como en las demás
    if (_fondo)
    {
        draw_set_colour(mj_naranja)
        draw_rectangle(_cx - global.vdx, _cy + 28, _cx + 384 + global.vdx, _cy + 216 + 2 * global.vdy + 1, false)
    }
    // Recuadro del perfil: con jugadores conectados se alarga a la derecha y, tras una rayita,
    // salen las cabezas de sus personajes
    var _n = array_length(_cabezas)
    var _w = (_n > 0) ? 26 + _n * 19 : 20
    var _px = _cx + 4 - floor(global.vdx), _py = _cy + 5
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
    draw_sprite(spr_menu, 0, _cx + 361 + global.vdx, _cy + 4)
    if (dentro(_mx, _my, 361 + global.vdx, 4 - floor(global.vdy), 21, 22) && !instance_exists(obj_edit_menu)) esquinas(_cx + 361 + global.vdx, _cy + 4, 21, 22)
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
                snd3dw_play(snd_aceptar, 0, false)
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
        snd3dw_play(snd_aceptar, 0, false)
    }
    else if (_kb >= 0 && _tq == _kb && _tdir != 0)
    {
        mj_slots[_kb].pj = mj_pj_libre((mj_slots[_kb].pj + _tdir + 4) mod 4, _tdir, _kb)
        snd3dw_stop(snd_panel_right_move)
        snd3dw_play(snd_panel_right_move, 0, false)
    }
    else if (_kb >= 0)
    {
        var _hk = (foco != "") ? 0 : (keyboard_check_pressed(vk_right) || keyboard_check_pressed(global.derecha)) - (keyboard_check_pressed(vk_left) || keyboard_check_pressed(global.izquierda))
        if (_hk != 0)
        {
            mj_slots[_kb].pj = mj_pj_libre((mj_slots[_kb].pj + _hk + 4) mod 4, _hk, _kb)
            snd3dw_stop(snd_panel_right_move)
            snd3dw_play(snd_panel_right_move, 0, false)
        }
    }
    for (var k = 0; k < 4; k++)
        if (mj_slots[k].pad >= 0 && mj_slots[k].pad != MJ_TECLADO && !gamepad_is_connected(mj_slots[k].pad))
        {
            mj_slots[k].pad = -1
            snd3dw_play(snd_back, 0, false)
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
            if (current_time > mj_entrada_t) snd3dw_play(snd_aceptar, 0, false)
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
            snd3dw_stop(snd_panel_right_move)
            snd3dw_play(snd_panel_right_move, 0, false)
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
    carpeta_niveles()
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
    lis_cierra()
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
carpeta_niveles()
if (!IS_WEB && !directory_exists(global.directorio))
    directory_create(global.directorio)
if (accion_datos == "jugar")
{
    online_write_level(global.directorio + ONLINE_TMP_LEVEL, r.data)
    global.levelguardabot = ONLINE_TMP_LEVEL
    global.level_g = 1
    global.online_return = 1
    // Modo Niveles Mundiales de OpenWE: obj_mariostart muestra la presentación y la pausa los datos
    global.ms = 0          // el tiempo empieza de cero (quedaba el de la bandera del nivel anterior)
    global.ms_check = 0
    global.nm_play = 1
    global.level_name = sel.name
    global.author = sel.author
    global.level_id = sel.code
    global.number_like = variable_struct_exists(sel, "likes") ? sel.likes : 0
    global.nm_voto = variable_struct_exists(r, "vote") ? r.vote : 0   // 1 ¡Genial!, -1 ¡Así no!, 0 sin votar
    global.intentos = string(sel.plays)
    global.tag1_pub = nombre_etiqueta(sel.tag1)
    global.tag2_pub = nombre_etiqueta(sel.tag2)
    global.record = online_tiene_record(sel) ? online_tiempo(sel.record_ms) : "0"
    global.style_course = sel.style
    // Al salir del nivel se vuelve aquí mismo: la pestaña, la página y la ficha del nivel
    global.nm_vuelta = undefined
    if (((pantalla == "detalle" && (volver_a == "lista" || volver_a == "busqueda")) || (pantalla == "lista" && ab_i >= 0)) && is_undefined(mj_pend_jug) && is_undefined(mj_pend_red))
        global.nm_vuelta = { pestana: pestana, pagina: pagina, paginas: paginas, niveles: niveles, sel: sel, scroll: scroll, volver_a: volver_a, ab: (pantalla == "lista") ? ab_i : -1,
            f_nombre: f_nombre, f_creador: f_creador, filtros: filtros, etiquetas_sel: etiquetas_sel, perfil_de: perfil_de }
    // Multijugador local: empieza la partida con los jugadores de la sala
    if (!is_undefined(mj_pend_jug)) { mj_empezar(mj_pend_jug); mj_pend_jug = undefined }
    // Multijugador en red: con los jugadores de la sala, la semilla y el retraso del servidor
    if (!is_undefined(mj_pend_red)) { var _e = mj_pend_red; mj_pend_red = undefined; red_cargando = false; mp_empezar_partida(mp_jugadores(), _e.semilla, _e.retraso) }
    room_goto(rm_guardabot_play)
}
else
{
    SaveStringToFile(ruta_descarga(sel), r.data)
    snd3dw_play(snd_1up, 0, false)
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

// ── Menú de Niveles Mundiales como en Mario Maker 2 ─────────────────────────────────────────────
// Tu icono (arriba a la izquierda): ficha del creador (resumen, subidos, me gusta, jugados).
// Panel "Maker" (a la derecha): personalizar a tu personaje (traje, personaje y nombre).
perfil = undefined        // datos de /api/profile
req_perfil = -1
req_perfil_id = -1   // búsqueda de un jugador por su ID (si no hay un nivel con ese ID)
req_outfit = -1
perfil_desde_hub = true   // la ficha se abrió encima del menú (sin fundido)
perfil_volver = "hub"      // adónde se vuelve al cerrarla sin fundido: "hub" o "amigos"
perfil_de = ""       // ficha abierta: "" la tuya, o el nombre de otro jugador
req_nombre = -1
perfil_tab = 0            // 0 resumen, 1 subidos, 2 me gusta, 3 jugados
perfil_scroll = 0
precarga_mw = 0
perfil_arr_y0 = 0
perfil_arrastrado = false
lista_anadir = false      // la página pedida se añade a la lista (ficha: se carga más al bajar)
maker_sel = ""            // "" | "ropa" | "cara": editor abierto a la derecha
maker_pest = 0            // pestaña del editor
m3_ini()
mii_ini()
mii_pag = 0               // página de opciones del editor de Mii
mii_sucio = false         // hay cambios del Mii sin guardar
mii_peticion = -1
nombre_nuevo = ""
mm_hover = ""
mm = {
    maker: tr("Creador", "Maker", "Criador", "Creatore", "创作者"),
    resumen: tr("Resumen", "Overview", "Resumo", "Riepilogo", "概况"),
    subidos: tr("Niveles subidos", "Uploaded Courses", "Níveis enviados", "Livelli caricati", "已上传关卡"),
    megusta: tr("Me gusta", "Liked Courses", "Curtidos", "Mi piace", "喜欢的关卡"),
    primeros: tr("Primero en superarlos", "First clears", "Primeiro a superar", "Primo a superarli", "首次通关"),
    jugados: tr("Jugados", "Played Courses", "Jogados", "Giocati", "玩过的关卡"),
    puntos: tr("Puntos de creador", "Maker Points", "Pontos de criador", "Punti creatore", "创作者积分"),
    medallas: tr("Medallas", "Medals", "Medalhas", "Medaglie", "奖章"),
    sinfin: tr("Desafío sin fin", "Endless Challenge", "Desafio sem fim", "Sfida infinita", "无尽挑战"),
    ropa: tr("Cambiar ropa", "Change Outfit", "Mudar roupa", "Cambia vestiti", "更换服装"),
    cara: tr("Cambiar cara", "Change Face", "Mudar rosto", "Cambia viso", "更换脸"),
    mii_si: tr("Usarlo: Sí", "Use it: On", "Usar: Sim", "Usalo: Sì", "使用：开"),
    mii_no: tr("Usarlo: No", "Use it: Off", "Usar: Não", "Usalo: No", "使用：关"),
    mii_azar: tr("Al azar", "Random", "Aleatório", "A caso", "随机"),
    mii_codigo: tr("Código", "Code", "Código", "Codice", "代码"),
    mii_pega: tr("Pega el código de tu Mii (Mii Studio, CharInfo o FFSD)", "Paste your Mii code (Mii Studio, CharInfo or FFSD)", "Cole o código do seu Mii (Mii Studio, CharInfo ou FFSD)", "Incolla il codice del tuo Mii (Mii Studio, CharInfo o FFSD)", "粘贴你的 Mii 代码（Mii Studio、CharInfo 或 FFSD）"),
    mii_mal: tr("Ese código no es de un Mii", "That is not a Mii code", "Esse código não é de um Mii", "Quel codice non è di un Mii", "这不是 Mii 代码"),
    importar: tr("Importar personaje", "Import character", "Importar personagem", "Importa personaggio", "导入角色"),
    borrar_pj: tr("Borrar personaje", "Delete character", "Apagar personagem", "Elimina personaggio", "删除角色"),
    nombre: tr("Cambiar nombre", "Change Name", "Mudar nome", "Cambia nome", "更改名称"),
    jugar_si: tr("Al jugar: Sí", "In courses: On", "Ao jogar: Sim", "In gioco: Sì", "游戏中：开"),
    jugar_no: tr("Al jugar: No", "In courses: Off", "Ao jogar: Não", "In gioco: No", "游戏中：关"),
    tamano: tr("Tamaño", "Height", "Altura", "Altezza", "身高"),
    gordura: tr("Gordura", "Weight", "Peso", "Peso", "体型"),
    quitar: tr("Quitar", "Remove", "Tirar", "Togli", "脱下"),
    manga_izq: tr("En la manga izquierda", "On the left sleeve", "Na manga esquerda", "Sulla manica sinistra", "左袖"),
    manga_der: tr("En la manga derecha", "On the right sleeve", "Na manga direita", "Sulla manica destra", "右袖"),
    pest_ropa: [tr("Gorra", "Cap", "Boné", "Cappello", "帽子"), tr("Camiseta", "Shirt", "Camiseta", "Maglietta", "上衣"), tr("Peto", "Overalls", "Macacão", "Salopette", "背带裤"),
        tr("Zapatos", "Shoes", "Sapatos", "Scarpe", "鞋子"), tr("Estampado", "Print", "Estampa", "Stampa", "图案"), tr("Accesorios", "Accessories", "Acessórios", "Accessori", "配饰")],
    pest_cara: [tr("Personaje", "Character", "Personagem", "Personaggio", "角色"), tr("Piel", "Skin", "Pele", "Pelle", "肤色")],
    de_siempre: tr("El de siempre", "Original", "O de sempre", "Originale", "原来的"),
    sin: tr("Nada", "None", "Nada", "Niente", "无"),
    logo: tr("Logo Noentiendo", "Noentiendo logo", "Logo Noentiendo", "Logo Noentiendo", "Noentiendo 标志"),
    centro: tr("En el centro", "In the middle", "No centro", "Al centro", "中间"),
    mangas: tr("En las mangas", "On the sleeves", "Nas mangas", "Sulle maniche", "袖子上"),
    escribe: tr("Escribe el nombre y pulsa Intro", "Type the name and press Enter", "Escreva o nome e aperte Enter", "Scrivi il nome e premi Invio", "输入名称后按回车"),
    nombre_ok: tr("Nombre cambiado", "Name changed", "Nome alterado", "Nome cambiato", "名称已更改"),
    medalla: [
        tr("Top 10 de creadores", "Top 10 makers", "Top 10 criadores", "Top 10 creatori", "创作者前10名"),
        tr("Top 50 de creadores", "Top 50 makers", "Top 50 criadores", "Top 50 creatori", "创作者前50名"),
        tr("10 niveles subidos", "10 courses uploaded", "10 níveis enviados", "10 livelli caricati", "上传10个关卡"),
        tr("50 niveles superados", "50 courses cleared", "50 níveis superados", "50 livelli superati", "通关50个关卡"),
        tr("100 niveles jugados", "100 courses played", "100 níveis jogados", "100 livelli giocati", "玩过100个关卡"),
        tr("Sin fin fácil: top 50", "Endless Easy: top 50", "Sem fim fácil: top 50", "Infinita facile: top 50", "无尽简单前50"),
        tr("Sin fin normal: top 50", "Endless Normal: top 50", "Sem fim normal: top 50", "Infinita normale: top 50", "无尽普通前50"),
        tr("Sin fin experto: top 50", "Endless Expert: top 50", "Sem fim especialista: top 50", "Infinita esperto: top 50", "无尽专家前50"),
        tr("Sin fin súper experto: top 50", "Endless Super Expert: top 50", "Sem fim superespecialista: top 50", "Infinita super esperto: top 50", "无尽超级专家前50"),
        tr("Superar un nivel en el Sin fin", "Clear an Endless course", "Superar um nível no Sem fim", "Superare un livello nell'Infinita", "无尽挑战通关一次")
    ]
}
// Personalización del personaje (pantalla del creador), como la ropa del Mii en Mario Maker 2 pero
// con Mario, Luigi, Toad o Toadette: cada prenda se elige por separado.
// global.nm_ropa = [gorra, camiseta, peto, pantalón, zapatos, estampado, accesorio del centro,
//                   accesorio de la manga izquierda, de la derecha, altura de cada uno (3), tamaño, gordura]
//   prendas 0-4: 0 = el color de siempre, 1-12 un color de nm_cols, 13 = quitársela (camiseta y peto)
//   el peto tapa el pantalón (en Mario y Luigi): el pantalón solo se ve si te quitas el peto
//   estampado: 0 nada, k = nm_estampados[k - 1] en el pecho (-1 = logo de Noentiendo)
//   posición del estampado (arriba/abajo y a los lados) y de los accesorios a los lados: índices 14-18 (nm_el_idx)
//   accesorios: 0 nada, k = chapa nm_chapas[k - 1]; se pueden llevar los tres a la vez
//   altura de los accesorios: píxeles hacia abajo (+) o arriba (-), sin salirse de la camiseta (nm_acc_lim)
//   tamaño y gordura: 0-4 (2 = normal)
//   tamaño del estampado y de los tres accesorios: índices 19-22, 0-6 (4 = normal, nm_tam)
// global.nm_piel: 0 la de siempre, 1-4 otros tonos. Se guarda en un archivo
pj_funciones()   // tu personaje: ropa, piel y dibujo (scr_web; también lo usa obj_profile)
pedir_perfil = function() {
    perfil = undefined
    req_perfil = online_request("GET", "/api/profile" + ((perfil_de != "") ? "?user=" + url_enc(perfil_de) : ""), undefined)
}
// Ficha de otro jugador (al pulsar su personaje en un nivel o en las clasificaciones); la tuya si es tu nombre
abrir_perfil_de = function(_nombre) {
    perfil_de = (online_logged_in() && string_lower(_nombre) == string_lower(global.online_user)) ? "" : _nombre
    snd3dw_play(snd_aceptar, 0, false)
    foco = ""
    // Desde el menú o desde amigos se abre encima, sin fundido (y al cerrarla se vuelve allí)
    perfil_volver = "hub"
    if (pantalla == "amigos" || pantalla == "chat") perfil_volver = "amigos"
    perfil_desde_hub = (pantalla == "hub" || perfil_volver == "amigos")
    if (perfil_desde_hub) { pantalla = "perfil"; perfil = undefined; perfil_pestana(0) }
    else fundido(function() { pantalla = "perfil"; perfil = undefined; perfil_pestana(0) })
}
// Ropa de otro jugador (texto del servidor: los valores de nm_ropa y la piel, separados por comas) →
// [ropa, piel]; sin datos, la de siempre
ropa_de = function(_s) {
    if (is_string(_s) && _s != "")
    {
        var _lr = ropa_leer(_s)
        if (!is_undefined(_lr)) return _lr
    }
    return [nm_ropa_def(), 0]
}
// Personaje de un jugador: [personaje, ropa, piel] (el tuyo, con lo que tienes puesto ahora)
pj_de = function(_nombre, _pj, _outfit) {
    if (online_logged_in() && string_lower(_nombre) == string_lower(global.online_user)) return [global.jugador, global.nm_ropa, global.nm_piel]
    var _o = ropa_de(_outfit)
    return [clamp(is_real(_pj) ? _pj : 0, 0, 3), _o[0], _o[1]]
}
// Personaje del creador de un nivel (o de una fila de las clasificaciones)
pj_struct = function(_n, _nombre) {
    var _c = variable_struct_exists(_n, "author_character") ? _n.author_character : (variable_struct_exists(_n, "character") ? _n.character : 0)
    var _o = variable_struct_exists(_n, "author_outfit") ? _n.author_outfit : (variable_struct_exists(_n, "outfit") ? _n.outfit : "")
    return pj_de(_nombre, _c, _o)
}
// Foto de un jugador: recuadro blanco de 22x22 con su busto, esquina en (_x, _y)
dibujar_foto = function(_d, _x, _y, _hov) {
    draw_set_colour(_hov ? make_colour_rgb(255, 246, 200) : c_white); px_roundrect(_x, _y, _x + 21, _y + 21, 4, 4, false)
    draw_set_colour(make_colour_rgb(222, 214, 200)); px_roundrect(_x, _y, _x + 21, _y + 21, 4, 4, true)
    dibujar_cabeza(_d[0], _x + 3, _y + 6, _d[1], _d[2])
    if (_hov) esquinas(_x, _y, 22, 22)
}
// Lista de niveles de la ficha (se dibuja aparte y se recorta: ver recorte en scr_supermundo)
perfil_pinta = [0, 0, 0, 0, false]
perfil_lista = function() {
    var _q = perfil_pinta
    for (var i = 0; i < array_length(niveles); i++)
    {
        var _y0 = 46 + i * card_paso - perfil_scroll
        if (_y0 > 208 || _y0 + 51 < 40) continue
        tarjeta(niveles[i], _q[0] + card_x, _q[1] + _y0, dentro(_q[2], _q[3], card_x, _y0, 252, 51) && _q[3] > 40 && _q[3] < 208 && !_q[4])
    }
}
// Ninji durmiendo del botón de Contrarrelojes (la animación de SMM2: 220 fotogramas)
ninji_duerme = function(_x, _y, _k) {
    var _f = (current_time * 0.06) mod 220, _u = _k / 0.7   // _u: lo que mide una unidad de su pantalla
    var _i = (_f < 24 || _f >= 120) ? 2 : ((_f < 70 || _f >= 117) ? 0 : 1)
    draw_sprite_ext(spr_nj_duerme, _i, _x, _y, _k, _k, 0, c_white, 1)
    var _bu = [[-28, 20, 10, 25, 0.4, 45, 0], [-35, 26, 10, 39, 0.6, 69, 0], [-42, 34, 10, 56, 0.8, 119, 1]]
    for (var b = 0; b < 3; b++)
    {
        var _p = _bu[b], _e = (_f < _p[3]) ? _p[4] * clamp((_f - _p[2]) / (_p[3] - _p[2]), 0, 1) : lerp(_p[4], _p[6], clamp((_f - _p[3]) / (_p[5] - _p[3]), 0, 1))
        if (_f >= 120) _e = 0
        if (_e > 0) draw_sprite_ext(spr_nj_duerme, 4, _x + (3 + _p[0] * 0.9) * _u, _y - (-3 + _p[1] * 0.9) * _u, _e * 0.225 * _u, _e * 0.225 * _u, 0, c_white, 1)
    }
    if (_f >= 120 && _f < 130) draw_sprite_ext(spr_nj_duerme, 3, _x + (3 - 37.8) * _u, _y - (-3 + 30.6) * _u, 0.68 * _u, 0.68 * _u, 0, c_white, 1)
}
// ---- Resumen de la ficha, como en SMM2 (Nwk_PlayInfo_00): al tocar el recuadro de tu personaje se agranda y salen los detalles ----
perfil_mas = false        // se ven los detalles
perfil_t = 0              // de 0 a 8 fotogramas
pf_num = function(_k) { return (is_struct(perfil) && variable_struct_exists(perfil, _k) && is_real(perfil[$ _k])) ? perfil[$ _k] : 0; }
pf_txt = {
    detalles: tr("Detalles", "More Info", "Detalhes", "Dettagli", "详细"),
    genial: tr("«¡Genial!» recibidos", "Likes Received", "«Fixe!» recebidos", "«Bello!» ricevuti", "收到的赞"),
    puntos: tr("Puntos de creador", "Maker Points", "Pontos de criador", "Punti creatore", "创作者积分"),
    valora: tr("Valoración", "Versus Rating", "Classificação", "Valutazione", "对战等级"),
    medallas: tr("Medallas obtenidas", "Medals", "Medalhas obtidas", "Medaglie ottenute", "获得的奖章"),
    sinfin: tr("Desafío de Mario sin fin", "Endless Challenge", "Desafio sem fim", "Sfida infinita", "无尽挑战"),
    sf: [tr("Récord en modo fácil", "Easy High Score", "Recorde no modo fácil", "Record in modalità facile", "简单纪录"), tr("Récord en modo normal", "Normal High Score", "Recorde no modo normal", "Record in modalità normale", "普通纪录"),
        tr("Récord en modo difícil", "Expert High Score", "Recorde no modo difícil", "Record in modalità difficile", "困难纪录"), tr("Récord en modo muy difícil", "Super Expert High Score", "Recorde no modo muito difícil", "Record in modalità molto difficile", "超难纪录")],
    vs: tr("Competitivo", "Multiplayer Versus", "Competitivo", "Competitiva", "对战"),
    vs_f: [tr("Victorias", "Wins", "Vitórias", "Vittorie", "胜利"), tr("Partidas", "Plays", "Partidas", "Partite", "场次")],
    co: tr("Cooperativo", "Multiplayer Co-op", "Cooperativo", "Cooperativa", "合作"),
    co_f: [tr("Superados", "Clears", "Superados", "Superati", "通关"), tr("Partidas", "Plays", "Partidas", "Partite", "场次")],
    hist: tr("Historial de juego", "Play History", "Histórico de jogo", "Cronologia di gioco", "游戏记录"),
    hist_f: [tr("Niveles jugados", "Courses Played", "Níveis jogados", "Livelli giocati", "玩过的关卡"), tr("Niveles superados", "Courses Cleared", "Níveis superados", "Livelli superati", "通关的关卡"),
        tr("Intentos", "Attempts", "Tentativas", "Tentativi", "尝试次数"), tr("Vidas perdidas", "Lives Lost", "Vidas perdidas", "Vite perse", "失去的生命")],
    sin_mundo: tr("No se ha publicado\nningún mundo.", "No uploaded\nSuper World.", "Nenhum mundo\npublicado.", "Nessun mondo\npubblicato.", "没有上传\n的世界。"),
    mundos: tr("Mundos:", "Worlds:", "Mundos:", "Mondi:", "世界："),
    niveles: tr("Niveles:", "Courses:", "Níveis:", "Livelli:", "关卡："),
    jugar: tr("Jugar", "Play", "Jogar", "Gioca", "游玩"),
    med: [tr("Puntos de creador (periodo sin límite)", "Maker Points (All-Time)", "Pontos de criador (sempre)", "Punti creatore (sempre)", "创作者积分（总计）"),
        tr("Puntos de creador (última semana)", "Maker Points (Weekly)", "Pontos de criador (semana)", "Punti creatore (settimana)", "创作者积分（每周）"),
        tr("Superados", "Number of Clears", "Superados", "Livelli superati", "通关数"), tr("Superados en primer lugar", "Number of First Clears", "Superados em primeiro lugar", "Superati per primo", "首次通关数"),
        tr("Récords en posesión", "Number of World Records", "Recordes atuais", "Record detenuti", "世界纪录数"), tr("Contrarrelojes Ninji superadas", "Ninji Speedruns cleared", "Contrarrelógios Ninji superados", "Gare Ninji superate", "忍者竞速通关数"),
        tr("Desafío de Mario sin fin (fácil)", "Endless Challenge (Easy)", "Desafio sem fim (fácil)", "Sfida infinita (facile)", "无尽挑战（简单）"), tr("Desafío de Mario sin fin (normal)", "Endless Challenge (Normal)", "Desafio sem fim (normal)", "Sfida infinita (normale)", "无尽挑战（普通）"),
        tr("Desafío de Mario sin fin (difícil)", "Endless Challenge (Expert)", "Desafio sem fim (difícil)", "Sfida infinita (difficile)", "无尽挑战（困难）"), tr("Desafío de Mario sin fin (muy difícil)", "Endless Challenge (Super Expert)", "Desafio sem fim (muito difícil)", "Sfida infinita (molto difficile)", "无尽挑战（超难）")]
}
// Recuadro del personaje en este momento: [centro x, centro y, ancho, alto]
pf_caja = function() {
    var _u = sm_curva(perfil_t, 0, 8), _v = sm_curva(perfil_t, 2, 6)
    return [lerp(75, 113, _u), lerp(124.5, 87.5, _v), lerp(101, 185, _u), lerp(156, 86, _v)];
}
pf_valor = function() {   // letra de la valoración y lo que llevas para la siguiente
    var _v = pf_num("rating"), _c = [0, 1000, 2000, 3000, 4000, 6000], _l = ["D", "C", "B", "A", "S", "S+"], _i = 5
    while (_i > 0 && _v < _c[_i]) _i--
    return [_l[_i], (_i == 5) ? 1 : (_v - _c[_i]) / (_c[_i + 1] - _c[_i])];
}
pf_filas = function(_x, _y, _w, _h, _titulo, _filas, _val, _a) {
    var _n = array_length(_filas), _p = (_h - 2) / _n
    draw_set_alpha(_a); draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(col_oscuro)
    draw_text(_x + _w / 2, _y - 8, _titulo)
    draw_set_alpha(_a * 0.75); draw_set_colour(c_white); px_roundrect(_x, _y, _x + _w, _y + _h, 5, 5, false); draw_set_alpha(_a)
    for (var i = 0; i < _n; i++)
    {
        var _yy = _y + 1 + _p * (i + 0.5)
        if (i > 0) { draw_set_colour(make_colour_rgb(222, 214, 200)); px_caja(_x + 4, _yy - _p / 2, _w - 8, 1) }
        draw_set_colour(col_oscuro); draw_set_halign(fa_left)
        texto_cabe(_x + 7, _yy, _filas[i], _w - 48)
        draw_set_halign(fa_right); draw_text(_x + _w - 7, _yy, string(_val[i]))
    }
    draw_set_alpha(1)
}
perfil_resumen = function(cx, cy, mx, my, _bloq) {
    var _q = pf_caja(), _a0 = 1 - sm_curva(perfil_t, 0, 3), _a1 = sm_curva(perfil_t, 5, 8), _cl = c_white
    // El recuadro del personaje
    var _x0 = _q[0] - _q[2] / 2, _y0 = _q[1] - _q[3] / 2, _hv = (dentro(mx, my, _x0, _y0, _q[2], _q[3]) && !_bloq)
    draw_set_colour(c_white); px_roundrect(cx + _x0, cy + _y0, cx + _x0 + _q[2], cy + _y0 + _q[3], 6, 6, false)
    draw_rectangle_colour(cx + _x0 + 2, cy + _y0 + 2, cx + _x0 + _q[2] - 2, cy + _y0 + _q[3] - 2, make_colour_rgb(196, 200, 206), make_colour_rgb(196, 200, 206), make_colour_rgb(228, 230, 232), make_colour_rgb(228, 230, 232), false)
    var _dp = (perfil_de == "") ? [global.jugador, global.nm_ropa, global.nm_piel] : pj_de(perfil.name, perfil.character, variable_struct_exists(perfil, "outfit") ? perfil.outfit : "")
    var _e = lerp(4, 2.05, sm_curva(perfil_t, 0, 8))
    dibujar_pj(_dp[0], cx + _q[0], cy + _q[1] - 16.5 * _e, _e, _dp[1], _dp[2])
    draw_set_valign(fa_middle)
    // El signo de la esquina: cuatro cuadraditos (y «Detalles»), o cuatro flechas para volver
    draw_sprite_ext(spr_pf_iconos, (perfil_t < 4) ? 4 : 5, cx + _x0 + _q[2] - 9, cy + _y0 + _q[3] - 9, 0.15, 0.15, 0, c_white, 1)
    if (_a0 > 0)
    {
        draw_set_alpha(_a0); draw_set_halign(fa_right); draw_set_colour(col_oscuro)
        draw_text(cx + _x0 + _q[2] - 18, cy + _y0 + _q[3] - 9, pf_txt.detalles); draw_set_alpha(1)
    }
    if (_hv) esquinas(cx + _x0, cy + _y0, _q[2], _q[3])
    if (_a1 > 0)   // ---- Detalles ----
    {
        var _va = pf_valor()
        draw_sprite_ext(spr_pf_iconos, 0, cx + 31, cy + 54, 0.15, 0.15, 0, col_oscuro, _a1)
        draw_set_alpha(_a1); draw_set_colour(col_oscuro); draw_set_halign(fa_left)
        draw_text(cx + 39, cy + 54, string(pf_num("maker_points")))
        if (variable_struct_exists(perfil, "maker_id")) { draw_set_colour(make_colour_rgb(100, 96, 92)); draw_text(cx + 27, cy + 122, "ID: " + perfil.maker_id) }
        draw_set_colour(col_oscuro); draw_set_halign(fa_right); draw_text_transformed(cx + 200, cy + 55, _va[0], 1.4, 1.4, 0)
        draw_text(cx + 186, cy + 55, string(pf_num("rating")))
        draw_set_alpha(1)
        pf_filas(cx + 22, cy + 148, 181, 56, pf_txt.sinfin, pf_txt.sf, is_array(perfil.endless) ? perfil.endless : [0, 0, 0, 0], _a1)
        pf_filas(cx + 212, cy + 60, 149, 27, pf_txt.vs, pf_txt.vs_f, [pf_num("vs_wins"), pf_num("vs_plays")], _a1)
        pf_filas(cx + 212, cy + 104, 149, 27, pf_txt.co, pf_txt.co_f, [pf_num("co_clears"), pf_num("co_plays")], _a1)
        pf_filas(cx + 212, cy + 148, 149, 56, pf_txt.hist, pf_txt.hist_f, [pf_num("played"), pf_num("cleared"), pf_num("tries"), pf_num("deaths")], _a1)
    }
    if (_a0 > 0)   // ---- Lo de siempre ----
    {
        draw_set_alpha(_a0 * 0.75); draw_set_colour(c_white)
        px_roundrect(cx + 130, cy + 61, cx + 254, cy + 84, 5, 5, false); px_roundrect(cx + 130, cy + 104, cx + 190, cy + 130, 5, 5, false); px_roundrect(cx + 194, cy + 104, cx + 254, cy + 130, 5, 5, false)
        draw_set_alpha(_a0); draw_set_colour(col_oscuro); draw_set_halign(fa_center)
        texto_cabe(cx + 192, cy + 53, pf_txt.genial, 122); texto_cabe(cx + 160, cy + 96, pf_txt.puntos, 62); texto_cabe(cx + 224, cy + 96, pf_txt.valora, 60)
        draw_text(cx + 192, cy + 143, pf_txt.medallas)
        var _lk = string(pf_num("maker_points")), _va = pf_valor()
        draw_sprite_ext(spr_pf_iconos, 0, cx + 148, cy + 72.5, 0.24, 0.24, 0, col_oscuro, _a0)
        draw_text_transformed(cx + 192, cy + 73, _lk, 2, 2, 0)
        draw_sprite_ext(spr_pf_iconos, 1, cx + 138, cy + 117.5, 0.18, 0.18, 0, col_oscuro, _a0)
        draw_text(cx + 163, cy + 118, _lk)
        draw_text(cx + 213, cy + 114, string(pf_num("rating"))); draw_text_transformed(cx + 238, cy + 114, _va[0], 2, 2, 0)
        draw_set_colour(make_colour_rgb(200, 192, 180)); px_caja(cx + 207, cy + 124, 34, 2.5)
        draw_set_colour(make_colour_rgb(255, 160, 0)); px_caja(cx + 207, cy + 124, 34 * _va[1], 2.5)
        // Medallas, con los dibujos de SMM2: de oro con lazo a bronce según tu puesto entre todos los jugadores
        var _r = (variable_struct_exists(perfil, "ranks") && is_array(perfil.ranks)) ? perfil.ranks : [pf_num("maker_rank"), 0, 0, 0, 0, 0], _er = perfil.endless_rank, _mh = -1
        for (var k = 0; k < 10; k++)
        {
            var _mx0 = 144 + (k mod 5) * 24, _my0 = 162 + (k div 5) * 24, _p = (k < 6) ? _r[k] : _er[k - 6]
            var _gr = (_p <= 0) ? 6 : ((_p <= 3) ? _p - 1 : ((_p <= 10) ? 3 : ((_p <= 50) ? 4 : ((_p <= 100) ? 5 : 6))))
            draw_set_alpha(_a0 * 0.6); draw_set_colour(c_white); px_roundrect(cx + _mx0 - 11, cy + _my0 - 11, cx + _mx0 + 11, cy + _my0 + 11, 4, 4, false); draw_set_alpha(1)
            draw_sprite_ext(spr_pf_medallas, k * 7 + _gr, cx + _mx0, cy + _my0, 0.27, 0.27, 0, c_white, (_gr == 6) ? _a0 * 0.35 : _a0)
            if (perfil_t == 0 && dentro(mx, my, _mx0 - 11, _my0 - 11, 23, 23) && !_bloq) _mh = k
        }
        // Tu supermundo
        var _w = (variable_struct_exists(perfil, "world") && is_struct(perfil.world)) ? perfil.world : undefined, _hj = (is_struct(_w) && perfil_t == 0 && dentro(mx, my, 268, 146, 83, 22) && !_bloq)
        draw_set_alpha(_a0 * 0.75); draw_set_colour(c_white); px_roundrect(cx + 258, cy + 47, cx + 360, cy + 202, 6, 6, false); draw_set_alpha(_a0)
        draw_set_colour(is_struct(_w) ? c_black : make_colour_rgb(150, 154, 160)); draw_rectangle(cx + 266, cy + 53, cx + 352, cy + 101.5, false)
        if (is_struct(_w))
        {
            if (variable_struct_exists(_w, "map") && is_struct(_w.map)) sm_dibuja(_w.map, cx + 266, cy + 53, 86.4 / 336, [0, 0], undefined)
            if (_a0 < 1) { draw_set_alpha(1 - _a0); draw_set_colour(make_colour_rgb(238, 236, 226)); draw_rectangle(cx + 266, cy + 53, cx + 353, cy + 102, false); draw_set_alpha(_a0) }
            var _fi = [[2, 112, pf_txt.mundos, _w.worlds], [3, 126, pf_txt.niveles, _w.courses]]
            for (var i = 0; i < 2; i++)
            {
                draw_sprite_ext(spr_pf_iconos, _fi[i][0], cx + 274, cy + _fi[i][1], 0.15, 0.15, 0, col_oscuro, _a0)
                draw_set_colour(col_oscuro); draw_set_halign(fa_left); draw_text(cx + 283, cy + _fi[i][1], _fi[i][2])
                draw_set_halign(fa_right); draw_text(cx + 350, cy + _fi[i][1], string(_fi[i][3]))
                draw_set_colour(make_colour_rgb(222, 214, 200)); px_caja(cx + 267, cy + _fi[i][1] + 6, 84, 1)
            }
        }
        else { draw_set_colour(c_white); draw_set_halign(fa_center); draw_text(cx + 309, cy + 77, pf_txt.sin_mundo) }
        draw_set_halign(fa_center)
        draw_set_colour(is_struct(_w) ? (_hj ? col_oscuro : make_colour_rgb(255, 206, 0)) : make_colour_rgb(196, 192, 186)); px_roundrect(cx + 268, cy + 146, cx + 350, cy + 167, 5, 5, false)
        draw_set_colour(is_struct(_w) ? (_hj ? make_colour_rgb(255, 206, 0) : col_oscuro) : make_colour_rgb(140, 136, 130)); draw_text(cx + 309, cy + 157, pf_txt.jugar)
        if (_hj) esquinas(cx + 268, cy + 146, 82, 21)
        if (is_struct(_w)) { draw_set_colour(make_colour_rgb(130, 115, 100)); draw_text(cx + 309, cy + 180, _w.code) }
        draw_set_alpha(1)
        // Nombre de la medalla, en su globito
        if (_mh >= 0)
        {
            var _g = cx + 144 + (_mh mod 5) * 24, _gy = cy + 162 + (_mh div 5) * 24 - 13, _an = string_width(pf_txt.med[_mh]) + 14, _gx = clamp(_g - _an / 2, cx + 16, cx + 368 - _an)
            draw_set_colour(col_oscuro); px_roundrect(_gx, _gy - 16, _gx + _an, _gy - 3, 8, 8, false)
            draw_triangle(_g - 4, _gy - 4, _g + 4, _gy - 4, _g, _gy + 1, false)
            draw_set_colour(c_white); draw_text(_gx + _an / 2, _gy - 9, pf_txt.med[_mh])
        }
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
}
// Abre una pestaña de la ficha: 0 resumen; 1-3 listas de niveles (con la misma petición que el explorador)
perfil_pestana = function(_t) {
    perfil_tab = _t
    perfil_scroll = 0
    perfil_mas = false; perfil_t = 0
    if (_t == 0) { if (is_undefined(perfil)) pedir_perfil(); exit }
    pestana = [0, 5, 6, 4, 7][_t]
    pagina = 0
    pedir_lista()
}
// Una tarjeta de nivel (la del explorador): _x0/_y0 esquina de arriba a la izquierda
tarjeta = function(n, x0, y0, _hov) {
    if (!variable_struct_exists(n, "hov")) n.hov = 0
    n.hov = clamp(n.hov + (_hov ? 0.25 : -0.25), 0, 1)   // como la 3.6.0: 0.005 por paso hasta 1.02, y para en seco
    draw_sprite_ext(spr_nm_card, 0, x0 + 126, y0, 1 + 0.02 * n.hov, 1, 0, c_white, 1)
    draw_sprite(spr_carteles_small, clamp(n.style, 0, 5), x0 + 2, y0 + 1)
    draw_set_valign(fa_middle)
    draw_set_color(col_oscuro)
    // Clasificación del nivel, como en la 3.6.0: estrella naranja (prometedor) y calavera (kaizo)
    var _kz = variable_struct_exists(n, "kaizo") && n.kaizo == 1, _pr = variable_struct_exists(n, "promising") && n.promising == 1
    if (_pr) draw_sprite(spr_nm_icons, 8, x0 + 235, y0 + 2)
    if (_kz) draw_sprite(spr_nm_icons, 12, x0 + (_pr ? 219 : 235), y0 + 2)
    draw_text(x0 + 31, y0 + 5, recortar(n.name, 205 - 17 * _pr - 17 * _kz))
    online_tema_dibujar(n, x0 + 2, y0 + 13)
    draw_sprite(spr_nm_card_image_fade, 0, x0 + 2, y0 + 13)
    draw_set_color(c_white)
    draw_text(x0 + 4, y0 + 45, fecha(n.created_at))
    draw_set_color(col_oscuro)
    draw_sprite(spr_nm_icons, 0, x0 + 81, y0 + 18)
    var _lk = string(variable_struct_exists(n, "likes") ? n.likes : 0)
    draw_text(x0 + 95, y0 + 20, _lk)
    var _px = x0 + 102 + string_width(_lk)   // las pisadas van pegadas a los corazones, como en la 3.6.0
    draw_sprite(spr_nm_icons, 1, _px, y0 + 18)
    draw_text(_px + 14, y0 + 20, string(n.plays))
    draw_sprite(spr_nm_icons, 3, x0 + 81, y0 + 36)
    draw_text(x0 + 95, y0 + 38, nombre_etiqueta(n.tag1))
    // El creador: su foto (se pulsa para ver su ficha) y su nombre debajo
    var _cx = camera_get_view_x(view_get_camera(0)), _cy = camera_get_view_y(view_get_camera(0))
    var _hf = _hov && point_in_rectangle(mouse_x, mouse_y, x0 + 223, y0 + 11, x0 + 245, y0 + 33)
    dibujar_foto(pj_struct(n, n.author), x0 + 224, y0 + 12, _hf)
    draw_set_halign(fa_right); draw_set_valign(fa_middle); draw_set_colour(col_oscuro)
    draw_text(x0 + 246, y0 + 43, recortar(n.author, 90))
    draw_set_halign(fa_left)
    draw_set_valign(fa_top)
}
// Si se ha pulsado la foto del creador en una tarjeta con la esquina en (x0, y0) (coordenadas de pantalla)
tarjeta_foto = function(x0, y0, mx, my) { return dentro(mx, my, x0 + 223, y0 + 11, 23, 23) }
// Botón redondeado de color con texto centrado (y esquinas animadas si el cursor está encima)
boton_mm = function(_x, _y, _w, _h, _col, _txt, _col_txt, _hov) {
    draw_set_colour(_col)
    px_roundrect(_x, _y, _x + _w, _y + _h, 6, 6, false)
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(_col_txt)
    draw_text(_x + _w / 2, _y + _h / 2 + 1, _txt)
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    if (_hov) esquinas(_x, _y, _w, _h)
}
// Lupa (pestaña ID del menú)
lupa = function(_x, _y) {
    draw_set_colour(c_white)
    px_circulo(_x, _y, 5, true); px_circulo(_x, _y, 4, true)
    px_linea(_x + 3, _y + 3, _x + 7, _y + 7)
}
// Editor de la pantalla del creador: cuántas opciones tiene la pestaña abierta y cuál está puesta
maker_n_opciones = function() {
    if (maker_sel == "cara") return (maker_pest == 0) ? 4 : 5   // personaje 4; piel, tamaño y gordura 5
    if (maker_pest == 1 || maker_pest == 2) return 14     // el de siempre, 12 colores y quitárselo
    if (maker_pest < 5) return 13                          // el de siempre y 12 colores
    if (maker_pest == 5) return array_length(nm_estampados) + (nm_es_acter() ? 1 : 0)   // nada o cada estampado (el último, solo Acter_Mario)
    return 1 + array_length(nm_chapas)                     // nada o cada chapa
}
nm_es_acter = function() { return online_logged_in() && string_lower(global.online_user) == "acter_mario" }
maker_valor = function() {
    if (maker_sel == "cara") return [global.jugador, global.nm_piel, global.nm_ropa[12], global.nm_ropa[13]][maker_pest]
    return global.nm_ropa[maker_pest]
}
// Pestañas del editor: iconos de spr_nm_pest
maker_pest_iconos = function() { return (maker_sel == "ropa") ? [0, 1, 2, 3, 4, 5, 11, 12, 13] : [7, 8, 9, 10] }
// ---- Editor de Mii (maker_sel == "mii"): las opciones, los colores, los ajustes y las páginas. Los datos, en scr_mii ----
mii_color_x = function(_n, _i) { return (_n > 12) ? 207 + _i * 12.6 : 289 - _n * 6.5 + _i * 13 }
mii_pest_x = function(_i) { return 203 + round(_i * 12.3) }
mii_ajuste_x = function(_n, _i) { return round(289 - (_n * 34 - 2) / 2 + (_i div 2) * 34 + (_i mod 2) * 16) }
mii_abrir = function() {
    mii_editor_ini()
    if (is_undefined(global.mii)) { global.mii = mii_defecto(); global.mii_usar = 1; mii_sucio = true }
    maker_sel = "mii"
    mii_ir(0)
}
// Abre una pestaña por la página donde está lo que llevas
mii_ir = function(_t) {
    maker_pest = _t; mii_pag = 0
    var _pg = mii_paginas(_t)
    if (array_length(global.mii_pest[_t].p) > 1) exit
    for (var i = 0; i < array_length(_pg); i++)
    {
        var _q = _pg[i], _v = global.mii[_q[0][0]]
        if (_v >= _q[1] && _v < _q[1] + _q[2]) mii_pag = i
    }
}
// La música del Canal Mii mientras se edita; al salir, vuelve la de Niveles Mundiales
mii_musica = function(_si) {
    if (_si == snd3dw_playing(snd_mii_editar)) exit
    if (_si) { snd3dw_stop(snd_super_experto); snd3dw_play(snd_mii_editar, 99, true) }
    else { snd3dw_stop(snd_mii_editar); snd3dw_stop(snd_super_experto); snd3dw_play(snd_super_experto, 99, true) }
}
mii_guardar = function() { if (mii_sucio) { mii_sucio = false; guardar_ropa() } }
mii_ed_encima = function(mx, my) {
    var _t = global.mii_pest[maker_pest], _pgs = mii_paginas(maker_pest), _pg = _pgs[mii_pag]
    for (var i = 0; i < 14; i++) if dentro(mx, my, mii_pest_x(i), 33, 12, 16) return "t" + string(i)
    for (var i = 0; i < _pg[2]; i++) if dentro(mx, my, 210 + (i mod 4) * 40, 53 + (i div 4) * 30, 38, 28) return "o" + string(i)
    var _n = mii_pest_col(maker_pest)
    for (var i = 0; i < _n; i++) if dentro(mx, my, mii_color_x(_n, i), 144, 12, 11) return "c" + string(i)
    _n = array_length(_t.a)
    for (var i = 0; i < _n * 2; i++) if dentro(mx, my, mii_ajuste_x(_n, i), 158, 15, 14) return "a" + string(i)
    if (array_length(_pgs) > 1)
    {
        if dentro(mx, my, 246, 174, 15, 13) return "<"
        if dentro(mx, my, 317, 174, 15, 13) return ">"
    }
    for (var i = 0; i < 3; i++) if dentro(mx, my, 207 + i * 55, 189, 53, 15) return "b" + string(i)
    return ""
}
mii_ed_clic = function(_h) {
    if (_h == "") exit
    var _t = global.mii_pest[maker_pest], _pgs = mii_paginas(maker_pest), _pg = _pgs[mii_pag], _l = string_char_at(_h, 1)
    var _i = (string_length(_h) > 1) ? real(string_delete(_h, 1, 1)) : 0
    snd3dw_play(snd_select_guardabot, 0, false)
    if (_l == "t") { mii_ir(_i); exit }
    if (_l == "<") { mii_pag = (mii_pag + array_length(_pgs) - 1) mod array_length(_pgs); exit }
    if (_l == ">") { mii_pag = (mii_pag + 1) mod array_length(_pgs); exit }
    if (_h == "b2") { mii_peticion = get_string_async(mm.mii_pega, ""); exit }
    if (_l == "o")
    {
        var _q = _pg[0][0]
        global.mii[_q] = _pg[1] + _i
        // El traje entero va en lugar de la camiseta y el pantalón, y al revés
        if (_q == MII_TRAJE && global.mii[_q] > 0) { global.mii[MII_CAMISA] = 0; global.mii[MII_PANTALON] = 0 }
        else if (_q == MII_CAMISA || _q == MII_PANTALON) global.mii[MII_TRAJE] = 0
    }
    else if (_l == "c")
    {
        var _q = _t.c[0], _v = _t.l[_i], _a = global.mii[_q]
        // Las cejas y la barba que iban del color del pelo, con él
        if (_q == MII_PELO_C)
        {
            if (global.mii[MII_CEJA_C] == _a) global.mii[MII_CEJA_C] = _v
            if (global.mii[MII_BARBA_C] == _a) global.mii[MII_BARBA_C] = _v
        }
        global.mii[_q] = _v
    }
    else if (_l == "a")
    {
        var _aj = _t.a[_i div 2], _q = _aj[0], _paso = (_q == MII_ALTO || _q == MII_PESO) ? 8 : 1
        if (_q == MII_PELO_GIRO) global.mii[_q] = _i mod 2
        else global.mii[_q] = clamp(global.mii[_q] + ((_i mod 2 == 0) ? -_paso : _paso), (_q == MII_CEJA_Y) ? 3 : 0, global.mii_max[_q])
    }
    else if (_h == "b0") global.mii_usar = 1 - global.mii_usar
    else if (_h == "b1") { global.mii = mii_azar(); mii_ir(maker_pest) }
    mii_sucio = true
}
// Tu Mii a la izquierda, siempre entero: en 3D y animado, se gira arrastrándolo
mii_ed_figura = function(_cx, _cy) { global.m3_zoom = true; mii_dibujar_cuerpo(mii_codigo(global.mii), _cx + 97, _cy + 177, 142) }
mii_ed_dibujar = function(_cx, _cy, _bloq) {
    var _osc = make_colour_rgb(60, 40, 30), _cl = make_colour_rgb(255, 240, 120), _roj = make_colour_rgb(230, 0, 18)
    var _t = global.mii_pest[maker_pest], _pgs = mii_paginas(maker_pest), _pg = _pgs[mii_pag], _n, _x, _y
    draw_set_colour(make_colour_rgb(255, 228, 0)); px_roundrect(_cx + 200, _cy + 30, _cx + 378, _cy + 210, 6, 6, false)
    for (var i = 0; i < 14; i++)
    {
        _x = _cx + mii_pest_x(i)
        draw_set_colour((maker_pest == i) ? col_oscuro : _cl)
        draw_rectangle(_x, _cy + 33, _x + 11, _cy + 48, false)
        draw_sprite_ext(spr_mii_pest, i, _x - 1, _cy + 34, 1, 1, 0, (maker_pest == i) ? c_white : _osc, 1)
    }
    draw_set_colour(make_colour_rgb(250, 246, 222)); draw_rectangle(_cx + 206, _cy + 50, _cx + 372, _cy + 206, false)
    // Opciones
    var _sel = global.mii[_pg[0][0]] - _pg[1], _op = m3_opciones(global.mii, _pg[0][0], _pg[1], _pg[2], 36, 26), _dd = global.hd ? 2 : 1
    for (var i = 0; i < _pg[2]; i++)
    {
        _x = _cx + 210 + (i mod 4) * 40; _y = _cy + 53 + (i div 4) * 30
        draw_set_colour((_sel == i) ? make_colour_rgb(255, 244, 190) : c_white); draw_rectangle(_x, _y, _x + 37, _y + 27, false)
        if (_op != -1) draw_surface_part_ext(_op, (i mod 4) * 36 * _dd, (i div 4) * 26 * _dd, 36 * _dd, 26 * _dd, _x + 1, _y + 1, 1 / _dd, 1 / _dd, c_white, 1)
        if (_pg[0][0] == MII_GORRO && _pg[1] + i == 0) draw_sprite_ext(spr_button_close, 0, _x + 25, _y + 2, 0.5, 0.5, 0, c_white, 1)
        draw_set_colour(make_colour_rgb(225, 215, 170)); px_borde(_x, _y, _x + 37, _y + 27)
    }
    if (_sel >= 0 && _sel < _pg[2])
    {
        _x = _cx + 210 + (_sel mod 4) * 40; _y = _cy + 53 + (_sel div 4) * 30
        draw_set_colour(_roj)
        for (var g = 0; g < 2; g++) px_borde(_x - 1 + g, _y - 1 + g, _x + 38 - g, _y + 28 - g)
    }
    // Colores
    _n = mii_pest_col(maker_pest)
    for (var i = 0; i < _n; i++)
    {
        _x = _cx + floor(mii_color_x(_n, i)); _y = _cy + 144
        draw_set_colour(mii_color(_t.c[0], _t.l[i])); draw_rectangle(_x, _y, _x + 11, _y + 10, false)
        var _el = (global.mii[_t.c[0]] == _t.l[i])
        draw_set_colour(_el ? _roj : make_colour_rgb(150, 140, 110)); px_borde(_x, _y, _x + 11, _y + 10)
        if (_el) { draw_set_colour(c_white); px_borde(_x + 1, _y + 1, _x + 10, _y + 9) }
    }
    // Ajustes: subir, separar, agrandar, girar, estirar...
    _n = array_length(_t.a)
    for (var i = 0; i < _n * 2; i++)
    {
        _x = _cx + mii_ajuste_x(_n, i); _y = _cy + 158
        draw_set_colour(_cl); draw_rectangle(_x, _y, _x + 14, _y + 13, false)
        draw_set_colour(make_colour_rgb(225, 190, 0)); px_borde(_x, _y, _x + 14, _y + 13)
        var _aj = _t.a[i div 2]
        draw_sprite_ext(spr_mii_ajustes, _aj[1 + i mod 2], _x + 2, _y + 1, 1, 1, 0, _osc, 1)
    }
    // Páginas
    if (array_length(_pgs) > 1)
    {
        draw_set_colour(_osc); draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_text(_cx + 289, _cy + 181, string(mii_pag + 1) + "/" + string(array_length(_pgs)))
        draw_set_halign(fa_left); draw_set_valign(fa_top)
        draw_sprite_ext(spr_mii_ajustes, 12, _cx + 248, _cy + 174, 1, 1, 0, _osc, 1)
        draw_sprite_ext(spr_mii_ajustes, 13, _cx + 319, _cy + 174, 1, 1, 0, _osc, 1)
    }
    var _am = make_colour_rgb(255, 228, 0), _us = (global.mii_usar == 1)
    boton_mm(_cx + 207, _cy + 189, 53, 15, _us ? make_colour_rgb(80, 200, 90) : make_colour_rgb(200, 200, 206), _us ? mm.mii_si : mm.mii_no, _osc, false)
    boton_mm(_cx + 262, _cy + 189, 53, 15, _am, mm.mii_azar, _osc, false)
    boton_mm(_cx + 317, _cy + 189, 53, 15, _am, mm.mii_codigo, _osc, false)
    // Las esquinas de lo que tiene el ratón encima, después de todo
    if (_bloq || mm_hover == "") exit
    var _l = string_char_at(mm_hover, 1), _i = (string_digits(mm_hover) != "") ? real(string_digits(mm_hover)) : 0
    if (_l == "t") esquinas(_cx + mii_pest_x(_i), _cy + 33, 12, 16)
    else if (_l == "o") esquinas(_cx + 210 + (_i mod 4) * 40, _cy + 53 + (_i div 4) * 30, 38, 28)
    else if (_l == "c") esquinas(_cx + floor(mii_color_x(mii_pest_col(maker_pest), _i)), _cy + 144, 12, 11)
    else if (_l == "a") esquinas(_cx + mii_ajuste_x(_n, _i), _cy + 158, 15, 14)
    else if (_l == "<") esquinas(_cx + 246, _cy + 174, 15, 13)
    else if (_l == ">") esquinas(_cx + 317, _cy + 174, 15, 13)
    else if (_l == "b") esquinas(_cx + 207 + _i * 55, _cy + 189, 53, 15)
}
acc_arrastrando = ""   // barra que se está moviendo: "v" (arriba/abajo), "h" (a los lados) o ""
// Barra de altura del accesorio (al lado del personaje grande, en la pantalla del creador): sale si
// tienes un accesorio puesto y estás en su pestaña. Devuelve [x, y arriba, y abajo, y del tirador]
// Barras para mover el estampado o el accesorio de la pestaña abierta (si lo llevas puesto): la vertical
// al lado del personaje grande y la horizontal encima, a la misma escala que él
acc_barra = function() {
    if (maker_sel != "ropa" || maker_pest < 5 || global.nm_ropa[maker_pest] == 0) return undefined
    var _pj = clamp(global.jugador, 0, 3), _el = maker_pest - 5
    var _b = nm_el_base(_pj, _el), _l = nm_el_lim(_pj, _el), _p = nm_el_pos(_pj, _el, global.nm_ropa)
    var _ey = 4 * nm_esc_alto(global.nm_ropa), _ex = 4 * nm_esc_ancho(global.nm_ropa)
    var _y0 = 46 + 32 * (4 - _ey), _x0 = 97 - 16 * _ex
    // Barra del tamaño: vertical, a la izquierda del personaje (arriba = más grande)
    var _tv = (array_length(global.nm_ropa) > 19 + _el) ? global.nm_ropa[19 + _el] : 4
    return { el: _el, b: _b, l: _l, x0: _x0, y0: _y0, ex: _ex, ey: _ey,
        tx: 16, t1: 70, t2: 150, tk: 150 - _tv * 80 / 6,
        vx: 178, v1: _y0 + (_b[1] + _l[0]) * _ey, v2: _y0 + (_b[1] + _l[1]) * _ey, vk: _y0 + _p[1] * _ey,
        hy: 36, h1: _x0 + (_b[0] + _l[2]) * _ex, h2: _x0 + (_b[0] + _l[3]) * _ex, hk: _x0 + _p[0] * _ex }
}
// Ficha del nivel elegido (sel), en el explorador o encima de tu ficha de creador
// ---- Fichas que se abren dentro de la propia lista, como en SMM2 (Explorar niveles y elegir nivel en Multijugador) ----
ab_i = -1; ab_t = 0       // la abierta y los fotogramas que lleva abriéndose (5 crece, 5 aparece lo de dentro)
ab_j = -1; ab_u = 0       // la que se está cerrando
lis_meta = -1             // adónde se está desplazando sola la lista (-1: a ningún sitio)
lis_flecha = 0            // cuánto ha salido la flecha de subir (0-5)
ficha_linea = false       // el clic es para los botones de la ficha abierta
#macro FICHA_MAS 116
lis_k = function(_i) { return (_i < 0) ? 0 : ((_i == ab_i) ? sm_frena(ab_t, 0, 5) : ((_i == ab_j) ? sm_frena(ab_u, 0, 5) : 0)); }
lis_y = function(_i) {   // dónde empieza una tarjeta, contando desde la primera
    return _i * card_paso + ((ab_i >= 0 && _i > ab_i) ? FICHA_MAS * lis_k(ab_i) : 0) + ((ab_j >= 0 && _i > ab_j) ? FICHA_MAS * lis_k(ab_j) : 0);
}
lis_max = function(_n, _alto) { return max(0, lis_y(_n) - _alto); }
lis_cierra = function() { ab_i = -1; ab_t = 0; ab_j = -1; ab_u = 0; lis_meta = -1 }
lis_toca = function(_i, _scroll, _alto) {   // abre o cierra una
    snd3dw_play((_i == ab_i) ? snd_back : snd_aceptar, 0, false)
    ab_j = ab_i; ab_u = min(ab_t, 5)
    if (_i == ab_i) { ab_i = -1; ab_t = 0; exit }
    ab_i = _i; ab_t = 0
    // que se vea entera
    var _y = _i * card_paso
    lis_meta = max(0, min(_y, max(_scroll, _y + 51 + FICHA_MAS + 4 - _alto)))
}
lis_paso = function() {
    if (ab_i >= 0) ab_t = min(ab_t + 1, 10)
    if (ab_j >= 0) { ab_u--; if (ab_u <= 0) ab_j = -1 }
    var _esta = (pantalla == "lista" || pantalla == "mj_niveles"), _s = (pantalla == "mj_niveles") ? mj_scroll : scroll
    lis_flecha = clamp(lis_flecha + ((_esta && _s > 4) ? 1 : -1), 0, 5)
    if (!_esta || lis_meta < 0) { lis_meta = -1; exit }
    var _d = lis_meta - _s
    _s = (abs(_d) < 1) ? lis_meta : _s + _d * 0.3
    if (abs(_d) < 1 && ab_t != 1) lis_meta = -1
    if (pantalla == "mj_niveles") mj_scroll = _s
    else scroll = _s
}
// Tarjeta que está abierta o moviéndose (n: el nivel; _k: cuánto ha crecido)
lis_dibuja = function(_i, n, x0, y0, mx, my, _hov) {
    var _k = lis_k(_i), _cx = camera_get_view_x(view_get_camera(0)), _cy = camera_get_view_y(view_get_camera(0))
    if (_k <= 0) { tarjeta(n, x0, y0, _hov); exit }
    if (_i == ab_i && ab_t >= 5)
    {
        var _sel = sel, _dx = det_x, _dy = det_y
        sel = n; det_x = x0 - _cx; det_y = y0 - _cy
        dibujar_ficha(mx, my)
        sel = _sel; det_x = _dx; det_y = _dy
        if (ab_t < 10)
        {
            draw_set_alpha(1 - (ab_t - 5) / 5); draw_set_colour(make_colour_rgb(255, 253, 237))
            draw_rectangle(x0 + 4, y0 + 53, x0 + 247, y0 + 163, false)
            draw_set_alpha(1); draw_set_colour(c_white)
        }
        exit
    }
    draw_set_colour(make_colour_rgb(255, 253, 237)); px_roundrect(x0, y0, x0 + 251, y0 + 50 + FICHA_MAS * _k, 6, 6, false); draw_set_colour(c_white)
    tarjeta(n, x0, y0, false)
}
// Flecha de abajo a la derecha: vuelve arriba del todo (_y: su borde de abajo)
flecha_dibuja = function(cx, cy, _y, mx, my) {
    if (lis_flecha <= 0) exit
    var _x = 345 + floor(global.vdx), _yy = _y - 20 * lis_flecha / 5, _h = (lis_flecha == 5 && dentro(mx, my, _x, _y - 20, 21, 20))
    draw_set_alpha(0.25 * lis_flecha / 5); draw_set_colour(c_black); px_roundrect(cx + _x, cy + _yy + 1, cx + _x + 20, cy + _yy + 20, 5, 5, false)
    draw_set_alpha(lis_flecha / 5); draw_set_colour(_h ? col_oscuro : make_colour_rgb(255, 250, 228)); px_roundrect(cx + _x, cy + _yy, cx + _x + 20, cy + _yy + 19, 5, 5, false); draw_set_alpha(1)
    draw_sprite_ext(spr_com_iconos, 0, cx + _x + 10.5, cy + _yy + 10, 0.26, 0.26, 0, _h ? make_colour_rgb(255, 206, 0) : col_oscuro, lis_flecha / 5)
    if (_h) esquinas(cx + _x, cy + _yy, 20, 19)
    draw_set_colour(c_white)
}
flecha_toca = function(_y, mx, my) {
    if (lis_flecha < 5 || !dentro(mx, my, 345 + floor(global.vdx), _y - 20, 21, 20)) return false;
    snd3dw_play(snd_aceptar, 0, false)
    lis_cierra()
    lis_meta = 0
    return true;
}
ficha_mj = false          // la ficha es para elegir nivel en Multijugador: solo el botón de Jugar
dibujar_ficha = function(mx, my) {
    var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
    var n = sel
    var dx = cx + det_x, dy = cy + det_y
    var alterna = (current_time div 2500) mod 2
    draw_sprite(spr_nm_card_expand, 0, dx, dy)
    draw_sprite(spr_carteles_small, clamp(n.style, 0, 5), dx + 3, dy + 1)
    draw_set_color(col_oscuro)
    // En HD, la estrella (prometedor) y la calavera (kaizo) también en la ficha, como en la 5.0.0
    var _fpr = global.hd && variable_struct_exists(n, "promising") && n.promising == 1, _fkz = global.hd && variable_struct_exists(n, "kaizo") && n.kaizo == 1
    if (_fpr) draw_sprite(spr_nm_icons, 8, dx + 233, dy + 2)
    if (_fkz) draw_sprite(spr_nm_icons, 12, dx + (_fpr ? 217 : 233), dy + 2)
    draw_text(dx + 36, dy + 2, recortar(n.name, 205 - 17 * _fpr - 17 * _fkz))
    online_tema_dibujar(n, dx + 3, dy + 14)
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
    // Foto del creador encima de su nombre (abre su ficha)
    dibujar_foto(pj_struct(n, n.author), dx + 216, dy + 17, dentro(mx, my, det_x + 216, det_y + 17, 22, 22) && !instance_exists(obj_edit_menu))
    draw_set_color(col_oscuro)
    texto_en_caja(dx + 14, dy + 57, (n.description != "") ? n.description : txt.sin_desc, 12, 220, 28)
    // Cajas: Record, Victorias, ID
    draw_set_halign(fa_center)
    // La de la ID es un botón (copia la ID): se aclara con el ratón encima, como en la 3.6.0
    draw_set_color((dentro(mx, my, det_x + 138, det_y + 86, 110, 33) && !instance_exists(obj_edit_menu) && !instance_exists(obj_ventana_verificar)) ? make_colour_rgb(254, 248, 227) : make_colour_rgb(255, 243, 211))
    if (global.hd) px_roundrect(dx + 138, dy + 90, dx + 247, dy + 122, 3, 3, false)   // (con las esquinas redondas, a la altura de las otras)
    else draw_rectangle(dx + 138, dy + 86, dx + 247, dy + 118, false)
    draw_set_color(col_gris)
    draw_text(dx + 35, dy + 87, txt.record)
    draw_text(dx + 102, dy + 87, txt.victorias)
    draw_text(dx + 193, dy + 87, txt.id_nivel)
    draw_set_color(col_oscuro)
    // Récord: el mejor tiempo y de quién es
    if (online_tiene_record(n))
    {
        draw_text(dx + 35, dy + 100, online_tiempo(n.record_ms))
        draw_text(dx + 35, dy + 110, recortar(n.record_name, 60))
    }
    else draw_text(dx + 35, dy + 103, txt.sin_record)
    // Victorias: el porcentaje, alternando con cuántos lo han jugado y cuántos lo han superado
    var _vic = variable_struct_exists(n, "clears") ? n.clears : 0
    if (alterna)
    {
        draw_set_halign(fa_left)
        draw_sprite(spr_nm_icons, 1, dx + 88, dy + 100)
        draw_text(dx + 104, dy + 96, string(n.plays))
        draw_rectangle(dx + 80, dy + 109, dx + 124, dy + 109, false)
        draw_sprite(spr_nm_icons, 5, dx + 88, dy + 113)
        draw_text(dx + 104, dy + 110, string(_vic))
        draw_set_halign(fa_center)
    }
    else draw_text(dx + 102, dy + 100, string_format((n.plays > 0) ? min(100, _vic * 100 / n.plays) : 0, 1, 2) + "%")
    draw_text(dx + 193, dy + 105, n.code)
    draw_set_halign(fa_left)
    draw_sprite(spr_nm_icons, 11, dx + 237, dy + (global.hd ? 92 : 87))   // copiar (en HD el recuadro empieza más abajo)
    // Botones
    // Descargar se queda bloqueado (gris) si ya tienes el nivel descargado
    var ya = (req_datos != -1 && accion_datos == "descargar") || file_exists(ruta_descarga(n))
    var hd = !ya && dentro(mx, my, det_x + 80, det_y + 139, 81, 22), hj = dentro(mx, my, det_x + 167, det_y + 139, 81, 22)
    var propio = online_logged_in() && string_lower(n.author) == string_lower(global.online_user)
    if (ficha_mj) ya = true
    else if (propio)
    {
        // Tu nivel: papelera (se pone roja al pasar el ratón) y el de reportar en gris
        var hb = dentro(mx, my, det_x + 5, det_y + 139, 21, 21) && !instance_exists(obj_ventana_verificar)
        draw_sprite(spr_nm_btn_delete, (req_borrar != -1) ? 2 : (hb ? 1 : 0), dx + 5, dy + 139)
        if (hb) esquinas(dx + 5, dy + 139, 21, 21)
        draw_sprite(spr_nm_button_report, 2, dx + 50, dy + 139)
    }
    else
        draw_sprite(spr_nm_button_report, dentro(mx, my, det_x + 50, det_y + 139, 21, 21) ? 1 : 0, dx + 50, dy + 139)
    if (!ficha_mj)
    {
        // Ver los comentarios, con cuántos tiene
        var _hc = dentro(mx, my, det_x + 27, det_y + 139, 21, 21), _nc = variable_struct_exists(n, "comments") ? n.comments : 0
        draw_set_colour(_hc ? col_oscuro : make_colour_rgb(255, 243, 211)); px_roundrect(dx + 27, dy + 139, dx + 47, dy + 159, 4, 4, false)
        draw_sprite_ext(spr_com_iconos, 1, dx + 37.5, dy + 149.5, 0.26, 0.26, 0, _hc ? make_colour_rgb(253, 203, 0) : col_oscuro, 1)
        if (_nc > 0)
        {
            var _tn = (_nc > 99) ? "99+" : string(_nc), _wn = max(11, string_width(_tn) + 5)
            draw_set_colour(make_colour_rgb(62, 170, 120)); px_roundrect(dx + 50 - _wn, dy + 135, dx + 49, dy + 144, 8, 8, false)
            draw_set_colour(c_white); draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_text(dx + 50 - _wn / 2, dy + 139, _tn); draw_set_halign(fa_left); draw_set_valign(fa_top)
        }
        if (_hc) esquinas(dx + 27, dy + 139, 21, 21)
        draw_sprite(spr_nm_button_download, ya ? 2 : (hd ? 1 : 0), dx + 80, dy + 139)
    }
    draw_sprite(spr_nm_button_play, hj ? 1 : 0, dx + 167, dy + 139)
    draw_set_halign(fa_center); draw_set_valign(fa_middle)
    if (!ficha_mj) draw_set_color(ya ? make_colour_rgb(222, 225, 230) : (hd ? make_colour_rgb(253, 203, 0) : col_oscuro))
    if (!ficha_mj) draw_text(dx + 80 + 50, dy + 150, txt.descargar)
    draw_set_color(hj ? make_colour_rgb(253, 203, 0) : col_oscuro); draw_text(dx + 167 + 52, dy + 150, txt.jugar)
    draw_set_halign(fa_left); draw_set_valign(fa_top)
}

// Pestañas de la ficha del creador: [x, ancho]
perfil_tab_rect = function(_p) { return (_p < 4) ? [14 + _p * 78, 77] : [326, 44] }

// ================= AMIGOS, NOTIFICACIONES Y CHAT =================
// Pantalla "amigos" (encima del menú): amigos, solicitudes y notificaciones; se añade a alguien con su
// ID de jugador. Pantalla "chat": mensajes con un amigo. Las notificaciones se consultan cada 30 s
amigos = undefined          // {friends, incoming, outgoing} del servidor (o {error})
notifs = undefined          // {items, unseen, chat_unread}
req_amigos = -1; req_notifs = -1; req_amigo_acc = -1; req_chat = -1; req_chat_env = -1; req_notifs_vistas = -1
amigos_tab = 0              // 0 amigos, 1 solicitudes, 2 notificaciones
amigos_scroll = 0; amigos_arr_y = 0; amigos_arr_y0 = 0; amigos_arrastrado = false
amigo_popup = false         // ventana "Añadir amigo" (escribir su ID)
amigo_id_texto = ""
// Teclado en pantalla de "Añadir amigo": 0-9 y las letras de los ID (las del alfabeto de los códigos)
AMIGO_TECLAS = []
var _filas_t = ["0123456789", "BCDFGHJKLM", "NPQRSTVWXY"]
for (var _f = 0; _f < 3; _f++)
{
    for (var _i = 0; _i < 10; _i++)
        array_push(AMIGO_TECLAS, { c: string_char_at(_filas_t[_f], _i + 1), x: 83 + _i * 22, y: 100 + _f * 22, w: 20 })
}
array_push(AMIGO_TECLAS, { c: "<", x: 159, y: 166, w: 66 })
chat_con = ""; chat_pj = 0; chat_outfit = ""; chat_msgs = []; chat_ult = 0; chat_texto = ""; chat_t = 0; chat_scroll = 0
notifs_t = 0                // cuándo se vuelven a pedir las notificaciones
notifs_antes = -1; chat_antes = -1   // para avisar de las nuevas
am = {
    amigos: tr("Amigos", "Friends", "Amigos", "Amici", "好友"),
    solicitudes: tr("Solicitudes", "Requests", "Pedidos", "Richieste", "好友请求"),
    notificaciones: tr("Notificaciones", "Notifications", "Notificações", "Notifiche", "通知"),
    anadir: tr("Añadir amigo", "Add friend", "Adicionar amigo", "Aggiungi amico", "添加好友"),
    id_jugador: tr("ID del jugador", "Player ID", "ID do jogador", "ID del giocatore", "玩家ID"),
    aceptar: tr("Aceptar", "Accept", "Aceitar", "Accetta", "接受"),
    rechazar: tr("Rechazar", "Decline", "Recusar", "Rifiuta", "拒绝"),
    enviada: tr("Enviada", "Sent", "Enviado", "Inviata", "已发送"),
    cancelar: tr("Cancelar", "Cancel", "Cancelar", "Annulla", "取消"),
    chat: tr("Chat", "Chat", "Chat", "Chat", "聊天"),
    perfil: tr("Perfil", "Profile", "Perfil", "Profilo", "资料"),
    quitar_pregunta: tr("¿Dejar de ser amigos?", "Remove this friend?", "Deixar de ser amigos?", "Rimuovere questo amico?", "删除这位好友？"),
    sin_amigos: tr("Aún no tienes amigos. ¡Añade a alguien con su ID!", "No friends yet. Add someone with their ID!", "Ainda não tens amigos. Adiciona alguém com o ID!", "Nessun amico. Aggiungi qualcuno con il suo ID!", "还没有好友。用ID添加吧！"),
    sin_solicitudes: tr("No hay solicitudes", "No requests", "Sem pedidos", "Nessuna richiesta", "没有请求"),
    sin_notifs: tr("No hay notificaciones", "No notifications", "Sem notificações", "Nessuna notifica", "没有通知"),
    n_solicitud: tr("quiere ser tu amigo", "wants to be your friend", "quer ser teu amigo", "vuole essere tuo amico", "想成为你的好友"),
    n_aceptada: tr("ha aceptado tu solicitud", "accepted your request", "aceitou o teu pedido", "ha accettato la richiesta", "接受了你的请求"),
    n_discord: tr("¿Vincular tu cuenta?", "Link your account?", "Vincular a tua conta?", "Collegare il tuo account?", "要绑定你的账号吗？"),
    discord_ok: tr("¡Cuenta vinculada con Discord!", "Account linked to Discord!", "Conta vinculada ao Discord!", "Account collegato a Discord!", "账号已绑定Discord！"),
    n_nivel: tr("ha subido un nivel:", "uploaded a course:", "publicou um nível:", "ha caricato un livello:", "上传了关卡："),
    n_superado: tr("ha superado tu nivel:", "cleared your course:", "superou o teu nível:", "ha superato il tuo livello:", "通关了你的关卡："),
    escribe: tr("Escribe un mensaje...", "Write a message...", "Escreve uma mensagem...", "Scrivi un messaggio...", "输入消息..."),
    enviar: tr("Enviar", "Send", "Enviar", "Invia", "发送"),
    sin_msgs: tr("Aún no habéis hablado. ¡Saluda!", "No messages yet. Say hi!", "Ainda não falaram. Diz olá!", "Nessun messaggio. Saluta!", "还没有消息。打个招呼吧！"),
    solicitud_ok: tr("Solicitud enviada", "Request sent", "Pedido enviado", "Richiesta inviata", "请求已发送"),
    ya_amigos_ok: tr("¡Ahora sois amigos!", "You are now friends!", "Agora são amigos!", "Ora siete amici!", "你们现在是好友了！"),
    nueva_notif: tr("Tienes una notificación nueva", "You have a new notification", "Tens uma notificação nova", "Hai una nuova notifica", "你有新通知"),
    nuevo_msg: tr("Tienes mensajes nuevos", "You have new messages", "Tens mensagens novas", "Hai nuovi messaggi", "你有新消息"),
    solo_amigos: tr("Solo amigos", "Friends only", "Só amigos", "Solo amici", "仅好友"),
}
pedir_amigos = function() { req_amigos = online_request("GET", "/api/friends", undefined) }
pedir_notifs = function() {
    notifs_t = current_time + 30000
    if (online_logged_in()) req_notifs = online_request("GET", "/api/notifications", undefined)
}
abrir_amigos = function(_tab = 0) {
    pantalla = "amigos"; foco = ""; amigo_popup = false
    amigos_scroll = 0
    amigos_pestana(_tab)
    pedir_amigos(); pedir_notifs()
}
amigos_pestana = function(_t) {
    amigos_tab = _t; amigos_scroll = 0
    // Al ver las notificaciones se marcan como vistas
    if (_t == 2 && is_struct(notifs) && notifs.unseen > 0)
    {
        req_notifs_vistas = online_request("POST", "/api/notifications/seen", {})
        notifs.unseen = 0; notifs_antes = 0
    }
}
abrir_chat = function(_nombre, _pj = 0, _outfit = "") {
    chat_pj = _pj; chat_outfit = _outfit
    chat_con = _nombre; chat_msgs = []; chat_ult = 0; chat_scroll = 0
    chat_texto = ""; keyboard_string = ""; foco = "chat"
    pantalla = "chat"
    pedir_chat()
}
pedir_chat = function() {
    chat_t = current_time + 3000
    req_chat = online_request("GET", "/api/chat?with=" + url_enc(chat_con) + "&after=" + string(chat_ult), undefined)
}
enviar_chat = function() {
    var _t = string_trim(chat_texto)
    if (_t == "" || req_chat_env != -1) return;
    snd3dw_play(snd_aceptar, 0, false)
    req_chat_env = online_request("POST", "/api/chat", { to: chat_con, text: _t })
    chat_texto = ""; keyboard_string = ""
}
// Filas de la pestaña abierta: [{tipo, d (datos)}]
amigos_filas = function() {
    var _f = []
    if (amigos_tab == 2)
    {
        if (is_struct(notifs)) for (var i = 0; i < array_length(notifs.items); i++) array_push(_f, { tipo: (notifs.items[i].type == "discord") ? "discord" : "notif", d: notifs.items[i] })
        return _f
    }
    if (!is_struct(amigos) || variable_struct_exists(amigos, "error")) return _f
    if (amigos_tab == 0) { for (var i = 0; i < array_length(amigos.friends); i++) array_push(_f, { tipo: "amigo", d: amigos.friends[i] }) }
    else
    {
        for (var i = 0; i < array_length(amigos.incoming); i++) array_push(_f, { tipo: "recibida", d: amigos.incoming[i] })
        for (var i = 0; i < array_length(amigos.outgoing); i++) array_push(_f, { tipo: "enviada", d: amigos.outgoing[i] })
    }
    return _f
}
// Texto de una notificación
notif_texto = function(_n) {
    switch (_n.type)
    {
        case "solicitud": return am.n_solicitud
        case "aceptada": return am.n_aceptada
        case "nivel_nuevo": return am.n_nivel + " " + _n.level_name
        case "superado": return am.n_superado + " " + _n.level_name
    }
    return ""
}
// Botones de una fila: [[x, ancho, id, texto]]
amigos_botones = function(_tipo) {
    if (_tipo == "amigo") return [[224, 56, "chat", am.chat], [284, 56, "perfil", am.perfil], [344, 18, "quitar", "x"]]
    if (_tipo == "recibida") return [[244, 56, "aceptar", am.aceptar], [304, 56, "rechazar", am.rechazar]]
    if (_tipo == "discord") return [[244, 56, "discord_si", am.aceptar], [304, 56, "discord_no", am.rechazar]]
    if (_tipo == "enviada") return [[304, 56, "cancelar", am.cancelar]]
    return []
}
// Número de cosas sin ver (el globo rojo del botón Amigos)
amigos_aviso = function() { return is_struct(notifs) ? notifs.unseen + notifs.chat_unread : 0 }
globo = function(_x, _y, _n) {
    if (_n <= 0) return;
    var _ha = draw_get_halign(), _va = draw_get_valign(), _co = draw_get_colour()
    draw_set_colour(make_colour_rgb(230, 0, 18)); px_circulo(_x, _y, 6, false)
    draw_set_colour(c_white); draw_set_halign(fa_center); draw_set_valign(fa_middle)
    draw_text_transformed(_x + 0.5, _y - 1, (_n > 9) ? "9+" : string(_n), 0.8, 0.8, 0)
    draw_set_halign(_ha); draw_set_valign(_va); draw_set_colour(_co)
}
// Pestañas de la pantalla de amigos: [x, ancho]
amigos_tab_rect = function(_p) { return [[14, 118], [132, 118], [250, 120]][_p] }
AMIGOS_FILA = 27
// Pantalla de amigos (encima del menú oscurecido, con el marco amarillo de la ficha)
dibujar_amigos = function(mx, my) {
    var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
    var _bloq = amigo_popup || instance_exists(obj_edit_menu) || instance_exists(obj_ventana_verificar)
    draw_set_alpha(0.45); draw_set_colour(c_black); draw_rectangle(cx - global.vdx, cy - global.vdy, cx + 384 + global.vdx, cy + 216 + global.vdy, false); draw_set_alpha(1)
    var _am = make_colour_rgb(255, 222, 0), _osc = make_colour_rgb(60, 40, 30), _fondo = make_colour_rgb(238, 236, 226)
    draw_set_colour(_am); px_roundrect(cx + 8, cy + 3, cx + 376, cy + 214, 8, 8, false)
    draw_set_colour(_fondo); draw_rectangle(cx + 14, cy + 40, cx + 370, cy + 208, false)
    var _filas = amigos_filas()
    // Filas
    for (var i = 0; i < array_length(_filas); i++)
    {
        var _y0 = 44 + i * AMIGOS_FILA - amigos_scroll
        if (_y0 > 210 || _y0 + 25 < 40) continue
        var _f = _filas[i], _d = _f.d, _x0 = cx + 18, _yy = cy + _y0
        var _nom = (_f.tipo == "notif") ? _d.from : ((_f.tipo == "discord") ? "" : _d.name)
        var _nuevo = ((_f.tipo == "notif" || _f.tipo == "discord") && _d.seen == 0)
        draw_set_colour(_nuevo ? make_colour_rgb(255, 248, 210) : c_white)
        draw_rectangle(_x0, _yy, cx + 366, _yy + 24, false)
        draw_set_colour(make_colour_rgb(222, 214, 200)); px_borde(_x0, _yy, cx + 366, _yy + 24)
        var _hf = dentro(mx, my, 20, _y0 + 1, 22, 22) && my > 40 && my < 208 && !_bloq && _nom != ""
        if (_nom != "") dibujar_foto(pj_de(_nom, _d.character, _d.outfit), _x0 + 2, _yy + 1, _hf)
        draw_set_valign(fa_middle); draw_set_halign(fa_left)
        if (_f.tipo == "notif")
        {
            draw_set_colour(_osc); draw_text(_x0 + 30, _yy + 7, recortar(_nom, 150))
            draw_set_colour(col_gris); draw_text(_x0 + 30, _yy + 18, recortar(notif_texto(_d), 300))
            draw_set_halign(fa_right); draw_text(cx + 362, _yy + 7, fecha(_d.created_at)); draw_set_halign(fa_left)
            if (_d.code != "" && dentro(mx, my, 46, _y0, 320, 24) && my > 40 && my < 208 && !_bloq) esquinas(_x0 + 28, _yy, 320, 25)
        }
        else
        {
            if (_f.tipo == "discord")
            {
                // Alguien quiere vincular esta cuenta con su Discord
                draw_set_colour(_osc); draw_text(_x0 + 6, _yy + 7, recortar("Discord: " + _d.discord, 214))
                draw_set_colour(col_gris); draw_text(_x0 + 6, _yy + 18, recortar(am.n_discord, 214))
            }
            else { draw_set_colour(_osc); draw_text(_x0 + 30, _yy + 12, recortar(_nom, 170)) }
            if (_f.tipo == "enviada") { draw_set_colour(col_gris); draw_set_halign(fa_right); draw_text(cx + 300, _yy + 12, am.enviada); draw_set_halign(fa_left) }
            var _bs = amigos_botones(_f.tipo)
            for (var b = 0; b < array_length(_bs); b++)
            {
                var _bx = cx + _bs[b][0], _by = _yy + 4, _hov = dentro(mx, my, _bs[b][0], _y0 + 4, _bs[b][1], 17) && my > 40 && my < 208 && !_bloq
                var _ok = (_bs[b][2] == "aceptar" || _bs[b][2] == "chat" || _bs[b][2] == "discord_si")
                draw_set_colour(_ok ? make_colour_rgb(255, 210, 0) : make_colour_rgb(228, 226, 218))
                px_roundrect(_bx, _by, _bx + _bs[b][1] - 1, _by + 16, 4, 4, false)
                draw_set_colour(_osc); draw_set_halign(fa_center)
                draw_text(_bx + _bs[b][1] / 2, _by + 8, _bs[b][3])
                draw_set_halign(fa_left)
                if (_hov) esquinas(_bx, _by, _bs[b][1], 17)
                if (_bs[b][2] == "chat") globo(_bx + _bs[b][1] - 2, _by + 1, _d.unread)
            }
        }
    }
    // Vacío o cargando
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(_osc)
    var _cargando = (amigos_tab == 2) ? !is_struct(notifs) : !is_struct(amigos)
    if (_cargando) { draw_sprite_ext(spr_load_image, 1, cx + 192, cy + 118, 1, 1, -current_time * 0.36, make_colour_rgb(150, 140, 120), 1); draw_text(cx + 192, cy + 140, txt.cargando) }
    else if (amigos_tab != 2 && variable_struct_exists(amigos, "error")) draw_text(cx + 192, cy + 124, amigos.error)
    else if (array_length(_filas) == 0) draw_text(cx + 192, cy + 124, [am.sin_amigos, am.sin_solicitudes, am.sin_notifs][amigos_tab])
    // Cabecera y borde de abajo (tapan las filas que se salen)
    draw_set_colour(_am)
    draw_rectangle(cx + 12, cy + 3, cx + 372, cy + 39, false)
    draw_rectangle(cx + 12, cy + 209, cx + 372, cy + 214, false)
    var _def = ropa_de("")
    dibujar_cabeza(0, cx + 18, cy + 5, _def[0], _def[1]); dibujar_cabeza(1, cx + 35, cy + 5, _def[0], _def[1])
    draw_set_halign(fa_left); draw_set_colour(_osc); draw_text(cx + 58, cy + 14, am.amigos)
    // Añadir amigo
    var _ha = dentro(mx, my, 222, 6, 126, 16) && !_bloq
    draw_set_colour(_ha ? make_colour_rgb(255, 250, 228) : c_white); px_roundrect(cx + 222, cy + 6, cx + 348, cy + 21, 6, 6, false)
    draw_set_colour(make_colour_rgb(214, 170, 0)); px_roundrect(cx + 222, cy + 6, cx + 348, cy + 21, 6, 6, true)
    draw_set_colour(_osc); draw_set_halign(fa_center); draw_text(cx + 285, cy + 14, "+ " + am.anadir)
    if (_ha) esquinas(cx + 222, cy + 6, 127, 16)
    // Cerrar
    draw_set_colour(c_black); px_roundrect(cx + 352, cy + 5, cx + 369, cy + 22, 4, 4, false)
    draw_set_colour(c_white); px_equis(cx + 356, cy + 9, 10)
    if (dentro(mx, my, 352, 5, 18, 18) && !_bloq) esquinas(cx + 352, cy + 5, 18, 18)
    // Pestañas (con el número de solicitudes y notificaciones sin ver)
    var _nom_t = [am.amigos, am.solicitudes, am.notificaciones]
    var _n_t = [0, is_struct(amigos) && variable_struct_exists(amigos, "incoming") ? array_length(amigos.incoming) : 0, is_struct(notifs) ? notifs.unseen : 0]
    for (var p = 0; p < 3; p++)
    {
        var _tp = amigos_tab_rect(p), _tx = cx + _tp[0], _act = (amigos_tab == p)
        draw_set_colour(_act ? col_oscuro : make_colour_rgb(255, 236, 80))
        draw_rectangle(_tx, cy + 25, _tx + _tp[1] - 1, cy + 38, false)
        draw_set_halign(fa_center); draw_set_colour(_act ? c_white : _osc)
        draw_text(_tx + _tp[1] / 2, cy + 32, _nom_t[p])
    }
    // Después de todas: si no, la pestaña de al lado tapa las flechitas (y el globo, también encima)
    for (var p = 0; p < 3; p++)
    {
        var _tp = amigos_tab_rect(p)
        if (amigos_tab != p && dentro(mx, my, _tp[0], 25, _tp[1], 14) && !_bloq) esquinas(cx + _tp[0], cy + 25, _tp[1], 14)
        globo(cx + _tp[0] + _tp[1] - 8, cy + 31, _n_t[p])
    }
    // Ventana "Añadir amigo": escribir su ID de jugador
    if (amigo_popup)
    {
        draw_set_alpha(0.6); draw_set_color(make_colour_rgb(0, 20, 60))
        draw_rectangle(cx - global.vdx, cy - global.vdy, cx + 384 + global.vdx, cy + 216 + global.vdy, false)
        draw_set_alpha(1)
        draw_set_color(c_white); draw_set_halign(fa_center); draw_set_valign(fa_top)
        draw_text(cx + 184, cy + 56, am.id_jugador)
        draw_set_halign(fa_left)
        draw_sprite(spr_sid_inputs, 0, cx + 107, cy + 72)
        draw_set_color(c_black)
        if (amigo_id_texto == "") { draw_set_colour(make_colour_rgb(150, 150, 150)); draw_text(cx + 111, cy + 75, "XXX-XXX-XXX") }
        else draw_text(cx + 111, cy + 75, amigo_id_texto + (((current_time div 500) mod 2 == 0) ? "|" : ""))
        draw_sprite(spr_sid_search, dentro(mx, my, 254, 72, 21, 18) ? 1 : 0, cx + 254, cy + 72)
        draw_sprite(spr_button_close, 0, cx + 358, cy + 11)
        // Teclado en pantalla (para móviles y teles sin teclado): los caracteres que pueden salir en un ID
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        for (var _k = 0; _k < array_length(AMIGO_TECLAS); _k++)
        {
            var _t = AMIGO_TECLAS[_k], _enc = dentro(mx, my, _t.x, _t.y, _t.w, 18)
            draw_set_colour(_enc ? make_colour_rgb(255, 222, 0) : c_white)
            px_roundrect(cx + _t.x, cy + _t.y, cx + _t.x + _t.w - 1, cy + _t.y + 17, 6, 6, false)
            draw_set_colour(c_black)
            var _txt = _t.c
            if (_txt == "<") _txt = "<-"
            draw_text(cx + _t.x + _t.w / 2, cy + _t.y + 9, _txt)
        }
        draw_set_valign(fa_top)
    }
    draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
}
// Mensajes del chat ya partidos en líneas: [{mine, lineas, alto}]
CHAT_ANCHO = 190
dibujar_chat = function(mx, my) {
    var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
    draw_set_alpha(0.45); draw_set_colour(c_black); draw_rectangle(cx - global.vdx, cy - global.vdy, cx + 384 + global.vdx, cy + 216 + global.vdy, false); draw_set_alpha(1)
    var _am = make_colour_rgb(255, 222, 0), _osc = make_colour_rgb(60, 40, 30), _fondo = make_colour_rgb(238, 236, 226)
    draw_set_colour(_am); px_roundrect(cx + 8, cy + 3, cx + 376, cy + 214, 8, 8, false)
    draw_set_colour(_fondo); draw_rectangle(cx + 14, cy + 26, cx + 370, cy + 186, false)
    // Mensajes de abajo arriba (el último abajo del todo); la rueda sube
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    var _y = cy + 182 + chat_scroll
    for (var i = array_length(chat_msgs) - 1; i >= 0; i--)
    {
        var _m = chat_msgs[i]
        var _w = min(CHAT_ANCHO, string_width_ext(_m.text, 11, CHAT_ANCHO)) + 10
        var _h = string_height_ext(_m.text, 11, CHAT_ANCHO) + 6
        _y -= _h + 4
        if (_y > cy + 186) continue
        if (_y + _h < cy + 26) break
        var _x0 = _m.mine ? cx + 364 - _w : cx + 20
        draw_set_colour(_m.mine ? make_colour_rgb(255, 222, 80) : c_white)
        px_roundrect(_x0, _y, _x0 + _w, _y + _h, 6, 6, false)
        draw_set_colour(make_colour_rgb(214, 200, 170)); px_roundrect(_x0, _y, _x0 + _w, _y + _h, 6, 6, true)
        draw_set_colour(_osc); draw_text_ext(_x0 + 5, _y + 3, _m.text, 11, CHAT_ANCHO)
    }
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(col_gris)
    if (array_length(chat_msgs) == 0) draw_text(cx + 192, cy + 106, (req_chat != -1 && chat_ult == 0) ? txt.cargando : am.sin_msgs)
    // Cabecera (tapa lo que se sale por arriba) y caja para escribir
    draw_set_colour(_am)
    draw_rectangle(cx + 12, cy + 3, cx + 372, cy + 25, false)
    draw_rectangle(cx + 12, cy + 187, cx + 372, cy + 214, false)
    draw_sprite_ext(spr_back_button_white, 0, cx + 14, cy + 5, 0.8, 0.8, 0, c_white, 1)
    if (dentro(mx, my, 14, 5, 18, 18)) esquinas(cx + 14, cy + 5, 18, 18)
    var _hf = dentro(mx, my, 36, 2, 22, 22)
    dibujar_foto(pj_de(chat_con, chat_pj, chat_outfit), cx + 36, cy + 2, _hf)
    draw_set_halign(fa_left); draw_set_colour(_osc); draw_text(cx + 64, cy + 14, chat_con)
    draw_set_colour(c_black); px_roundrect(cx + 352, cy + 5, cx + 369, cy + 22, 4, 4, false)
    draw_set_colour(c_white); px_equis(cx + 356, cy + 9, 10)
    if (dentro(mx, my, 352, 5, 18, 18)) esquinas(cx + 352, cy + 5, 18, 18)
    draw_set_colour(c_white); px_roundrect(cx + 16, cy + 191, cx + 306, cy + 208, 4, 4, false)
    draw_set_colour(make_colour_rgb(214, 170, 0)); px_roundrect(cx + 16, cy + 191, cx + 306, cy + 208, 4, 4, true)
    var _vis = chat_texto
    while (string_width(_vis) > 280 && string_length(_vis) > 0) _vis = string_delete(_vis, 1, 1)
    if (chat_texto == "" && foco != "chat") { draw_set_colour(make_colour_rgb(150, 150, 150)); draw_text(cx + 21, cy + 200, am.escribe) }
    else { draw_set_colour(_osc); draw_text(cx + 21, cy + 200, _vis + ((foco == "chat" && (current_time div 500) mod 2 == 0) ? "|" : "")) }
    var _he = dentro(mx, my, 310, 191, 58, 18)
    draw_set_colour((chat_texto != "") ? make_colour_rgb(255, 255, 255) : make_colour_rgb(240, 230, 190)); px_roundrect(cx + 310, cy + 191, cx + 367, cy + 208, 4, 4, false)
    draw_set_colour(_osc); draw_set_halign(fa_center); draw_text(cx + 338, cy + 200, am.enviar)
    if (_he) esquinas(cx + 310, cy + 191, 58, 18)
    draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
}

// Lo que se pulsa en las pantallas de amigos y del chat (Step)
paso_amigos = function(mx, my, clic) {
    var _rueda = mouse_wheel_down() - mouse_wheel_up()
    if (pantalla == "chat")
    {
        if (current_time > chat_t && req_chat == -1) pedir_chat()
        chat_scroll = lista_rueda("chat", chat_scroll, -_rueda * 34, 100000)
        if (keyboard_check_pressed(vk_enter)) { enviar_chat(); return; }
        if (keyboard_check_pressed(vk_escape) || (clic && dentro(mx, my, 14, 5, 18, 18)))
        {
            snd3dw_play(snd_back, 0, false)
            foco = ""; pantalla = "amigos"; pedir_amigos()
            return;
        }
        if (!clic) return;
        if (dentro(mx, my, 352, 5, 18, 18)) { snd3dw_play(snd_back, 0, false); foco = ""; pantalla = "hub"; return; }
        if (dentro(mx, my, 36, 2, 22, 22)) { foco = ""; abrir_perfil_de(chat_con); return; }
        if (dentro(mx, my, 310, 191, 58, 18)) { enviar_chat(); return; }
        if (dentro(mx, my, 16, 191, 290, 18)) { foco = "chat"; keyboard_string = chat_texto; return; }
        return;
    }
    // Ventana "Añadir amigo"
    if (amigo_popup)
    {
        var _ok = keyboard_check_pressed(vk_enter)
        if (clic)
        {
            if (dentro(mx, my, 358, 11, 15, 15)) { amigo_popup = false; foco = ""; snd3dw_play(snd_back, 0, false) }
            else if (dentro(mx, my, 254, 72, 21, 18)) _ok = true
            else if (dentro(mx, my, 107, 72, 146, 18)) { foco = "amigo_id"; keyboard_string = amigo_id_texto }
            else
            {
                for (var _k = 0; _k < array_length(AMIGO_TECLAS); _k++)
                {
                    var _t = AMIGO_TECLAS[_k]
                    if (!dentro(mx, my, _t.x, _t.y, _t.w, 18)) continue
                    snd3dw_play(snd_item_select, 0, false)
                    var _s = string_replace_all(amigo_id_texto, "-", "")
                    if (_t.c == "<") _s = string_copy(_s, 1, max(0, string_length(_s) - 1))
                    else if (string_length(_s) < 9) _s += _t.c
                    // con los guiones: XXX-XXX-XXX
                    amigo_id_texto = string_copy(_s, 1, 3)
                    if (string_length(_s) > 3) amigo_id_texto += "-" + string_copy(_s, 4, 3)
                    if (string_length(_s) > 6) amigo_id_texto += "-" + string_copy(_s, 7, 3)
                    // en Android sin foco: si no, cada tecla abriría el cuadro de texto del sistema
                    if (obj_persistent.modo_android == 0) foco = "amigo_id"
                    keyboard_string = amigo_id_texto
                    break
                }
            }
        }
        if (keyboard_check_pressed(vk_escape)) { amigo_popup = false; foco = "" }
        if (_ok && amigo_id_texto != "" && req_amigo_acc == -1)
        {
            snd3dw_play(snd_aceptar, 0, false)
            amigo_acc_tipo = "anadir"
            req_amigo_acc = online_request("POST", "/api/friends/add", { id: amigo_id_texto })
            amigo_popup = false; foco = ""
        }
        return;
    }
    var _filas = amigos_filas()
    amigos_scroll = lista_rueda("amigos", amigos_scroll, _rueda * 34, max(0, array_length(_filas) * AMIGOS_FILA - 160))
    if (keyboard_check_pressed(vk_escape)) { snd3dw_play(snd_back, 0, false); pantalla = "hub"; return; }
    if (!clic) return;
    if (dentro(mx, my, 352, 5, 18, 18)) { snd3dw_play(snd_back, 0, false); pantalla = "hub"; return; }
    if (dentro(mx, my, 222, 6, 126, 16))
    {
        snd3dw_play(snd_abrir_menu, 0, false)
        amigo_popup = true; amigo_id_texto = ""; foco = (obj_persistent.modo_android == 0) ? "amigo_id" : ""; keyboard_string = ""
        return;
    }
    for (var p = 0; p < 3; p++)
    {
        var _tp = amigos_tab_rect(p)
        if (p != amigos_tab && dentro(mx, my, _tp[0], 25, _tp[1], 14)) { snd3dw_play(snd_aceptar, 0, false); amigos_pestana(p); return; }
    }
    if (my < 40 || my > 208) return;
    for (var i = 0; i < array_length(_filas); i++)
    {
        var _y0 = 44 + i * AMIGOS_FILA - amigos_scroll
        if (!dentro(mx, my, 18, _y0, 349, 25)) continue
        var _f = _filas[i], _d = _f.d
        var _nom = (_f.tipo == "notif") ? _d.from : ((_f.tipo == "discord") ? "" : _d.name)
        if (_nom != "" && dentro(mx, my, 20, _y0 + 1, 22, 22)) { abrir_perfil_de(_nom); return; }
        if (_f.tipo == "notif")
        {
            if (_d.code != "")
            {
                snd3dw_play(snd_aceptar, 0, false)
                abrir_por_id(_d.code)
                abrir_por_id_ultimo = ""   // si ya no existe, aviso (no buscar un jugador)
            }
            else if (_d.type == "solicitud") { snd3dw_play(snd_aceptar, 0, false); amigos_pestana(1) }
            return;
        }
        var _bs = amigos_botones(_f.tipo)
        for (var b = 0; b < array_length(_bs); b++)
        {
            if (!dentro(mx, my, _bs[b][0], _y0 + 4, _bs[b][1], 17)) continue
            var _que = _bs[b][2]
            if (_que == "chat") { snd3dw_play(snd_aceptar, 0, false); abrir_chat(_d.name, _d.character, _d.outfit) }
            else if (_que == "perfil") abrir_perfil_de(_d.name)
            else if (_que == "quitar")
            {
                snd3dw_play(snd_abrir_menu, 0, false)
                amigo_quitar = _d.name
                var _v = instance_create_depth(0, 0, depth - 100, obj_ventana_verificar)
                _v.texto = am.quitar_pregunta
                _v.accion = method(self, function() {
                    amigo_acc_tipo = "quitar"
                    req_amigo_acc = online_request("POST", "/api/friends/remove", { name: amigo_quitar })
                })
            }
            else if (req_amigo_acc == -1)
            {
                snd3dw_play(snd_aceptar, 0, false)
                amigo_acc_tipo = _que
                if (_que == "discord_si" || _que == "discord_no") req_amigo_acc = online_request("POST", "/api/discord/answer", { accept: (_que == "discord_si") })
                else if (_que == "cancelar") req_amigo_acc = online_request("POST", "/api/friends/remove", { name: _d.name })
                else req_amigo_acc = online_request("POST", "/api/friends/answer", { name: _d.name, accept: (_que == "aceptar") })
            }
            return;
        }
        return;
    }
}
amigo_acc_tipo = ""; amigo_quitar = ""

// Cuadro de texto del sistema en Android (ver Step y Other_63)
foco_antes = ""
peticion_texto = -1
peticion_foco = ""
titulo_campo = function(_f) {
    switch (_f)
    {
        case "nombre": return tr("Nombre del nivel", "Level name", "Nome do nível", "Nome del livello", "关卡名称")
        case "creador": return tr("Creador", "Creator", "Criador", "Creatore", "创作者")
        case "amigo_id": return tr("ID de jugador", "Player ID", "ID do jogador", "ID giocatore", "玩家ID")
        case "chat": return tr("Mensaje", "Message", "Mensagem", "Messaggio", "消息")
        case "maker_nombre": return tr("Nombre", "Name", "Nome", "Nome", "名称")
        case "mj_busca": return tr("Buscar", "Search", "Procurar", "Cerca", "搜索")
        case "red_codigo": return tr("Código", "Code", "Código", "Codice", "代码")
    }
    return "ID"
}
// Lo escrito (keyboard_string) al campo que tiene el foco
texto_al_campo = function() {
    var _max = 32
    if (foco == "id" || foco == "amigo_id") _max = 16
    if (foco == "chat") _max = 200
    var _t = string_copy(string_replace_all(keyboard_string, "#", ""), 1, _max)
    keyboard_string = _t
    if (foco == "nombre") f_nombre = _t
    else if (foco == "creador") f_creador = _t
    else if (foco == "mj_busca") { if (_t != mj_busca) { mj_busca = _t; mj_busca_t = current_time; mj_scroll = 0 } }
    else if (foco == "maker_nombre") { nombre_nuevo = string_copy(string_replace_all(_t, " ", "_"), 1, 20); keyboard_string = nombre_nuevo }
    else if (foco == "amigo_id") { amigo_id_texto = string_upper(string_copy(_t, 1, 16)); keyboard_string = amigo_id_texto }
    else if (foco == "chat") { chat_texto = _t }
    else if (foco == "red_codigo") { red_codigo = string_upper(string_copy(string_letters(_t), 1, 4)); keyboard_string = red_codigo }
    else id_texto = string_upper(_t)
}

// Paseo del robot y del ovni por el espacio (HD): cada entrada empieza con recorridos distintos
flota_t0 = current_time / 1000
flota_s = current_time mod 9973

// Desde el botón de tu perfil del menú amarillo
if (variable_global_exists("perfil_abrir") && global.perfil_abrir)
{
    global.perfil_abrir = 0
    perfil_de = ""
    perfil_volver = "hub"
    perfil_desde_hub = true
    pantalla = "perfil"
    perfil = undefined
    perfil_pestana(0)
}

// Flor de «Cooperativo»: 11 x 11 píxeles, por filas de cuadraditos (de medio píxel en HD) para que quede simétrica
flor_filas = -1
flor_calcula = function(_c) {
    var _n = round(11 / _c), _l = []
    for (var _t = 0; _t < 2; _t++)
        for (var j = 0; j < _n; j++)
        {
            var _v = abs((j + 0.5) * _c - 5.5), _a = -1
            for (var i = 0; i <= _n; i++)
            {
                var _u = abs((i + 0.5) * _c - 5.5), _si = false
                if (i < _n)
                {
                    if (_t == 0) _si = (point_distance(_u, _v, 2.8, 2.8) <= 2.75 || (_u < 2.1 && _v < 2.1))
                    else _si = (point_distance(_u, _v, 0, 0) <= 1.6)
                }
                if (_si && _a < 0) _a = i
                if (!_si && _a >= 0)
                {
                    array_push(_l, [_t, _a * _c - 5, j * _c - 5, i * _c - 5, (j + 1) * _c - 5])
                    _a = -1
                }
            }
        }
    return _l
}
flor_dibuja = function(_x, _y, _c1, _c2) {
    if (!is_array(flor_filas)) flor_filas = [flor_calcula(1), flor_calcula(0.5)]
    var _l = flor_filas[global.hd ? 1 : 0]
    draw_primitive_begin(pr_trianglelist)
    for (var i = 0; i < array_length(_l); i++)
    {
        var _q = _l[i], _k = (_q[0] == 0) ? _c1 : _c2
        draw_vertex_colour(_x + _q[1], _y + _q[2], _k, 1)
        draw_vertex_colour(_x + _q[3], _y + _q[2], _k, 1)
        draw_vertex_colour(_x + _q[1], _y + _q[4], _k, 1)
        draw_vertex_colour(_x + _q[3], _y + _q[2], _k, 1)
        draw_vertex_colour(_x + _q[3], _y + _q[4], _k, 1)
        draw_vertex_colour(_x + _q[1], _y + _q[4], _k, 1)
    }
    draw_primitive_end()
}

// De vuelta de un nivel de Explorar niveles: como se dejó
if (variable_global_exists("nm_vuelta") && is_struct(global.nm_vuelta))
{
    if (pantalla == "hub")
    {
        var _nv = global.nm_vuelta
        pestana = _nv.pestana; pagina = _nv.pagina; paginas = _nv.paginas
        niveles = _nv.niveles; sel = _nv.sel; scroll = _nv.scroll; volver_a = _nv.volver_a
        f_nombre = _nv.f_nombre; f_creador = _nv.f_creador; etiquetas_sel = _nv.etiquetas_sel; perfil_de = _nv.perfil_de
        for (var i = 0; i < array_length(filtros); i++) filtros[i].valor = _nv.filtros[i].valor
        pantalla = "detalle"
        if (_nv.ab >= 0) { pantalla = "lista"; ab_i = _nv.ab; ab_t = 10 }   // con la ficha abierta en la lista
    }
    global.nm_vuelta = undefined
}
