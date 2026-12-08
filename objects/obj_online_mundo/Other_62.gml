/// @description Respuestas del servidor
var _id = async_load[? "id"]
if (async_load[? "status"] == 1)
    exit

if (_id == req_mj)
{
    req_mj = -1
    mj_cargando = false
    var r = online_parse_response()
    if (r.ok) mj_mundo = r.levels
    else mj_msg = online_error_text(r.error)
    exit
}
if (_id == req_borrar)
{
    req_borrar = -1
    var r = online_parse_response()
    if (r.ok)
    {
        audio_play_sound(snd_aceptar, 0, false)
        scr_toast(0, txt.borrado)
        pantalla = volver_a
        if (pantalla == "lista") pedir_lista()
    }
    else
    {
        audio_play_sound(snd_wrong, 0, false)
        scr_toast(1, online_error_text(r.error))
    }
    exit
}
if (_id == req_clasif)
{
    req_clasif = -1
    cargando = false
    var r = online_parse_response()
    if (r.ok)
        clasif = r.entries
    else
        mensaje = online_error_text(r.error)
    reintentar_t = current_time + 3000
    exit
}
if (_id == req_lista)
{
    req_lista = -1
    cargando = false
    var r = online_parse_response()
    if (r.ok)
    {
        niveles = r.levels
        paginas = r.pages
    }
    else
        mensaje = online_error_text(r.error)
    reintentar_t = current_time + 3000
}
else if (_id == req_nivel)
{
    // Búsqueda por ID: abre directamente la ficha
    req_nivel = -1
    cargando = false
    var r = online_parse_response()
    if (r.ok)
    {
        sel = r
        volver_a = "busqueda"
        pantalla = "detalle"
    }
    else
    {
        audio_play_sound(snd_wrong, 0, false)
        scr_toast(1, online_error_text(r.error))
    }
}
else if (_id == req_datos)
{
    req_datos = -1
    var r = online_parse_response()
    // A veces la respuesta llega vacía o cortada: se reintenta una vez y, si vuelve a fallar, se avisa
    // (antes se entraba con un nivel vacío y el juego te devolvía al menú de Niveles Mundiales)
    if (r.ok && (!variable_struct_exists(r, "data") || !is_string(r.data) || string_length(r.data) < 41))
    {
        r.ok = false
        r.error = "nivel_invalido"
    }
    if (!r.ok)
    {
        if (reintentos_datos < 1)
        {
            reintentos_datos++
            var _ruta_d = "/api/levels/" + sel.code + "/data" + ((accion_datos == "jugar") ? "?play=1" : "")
            req_datos = online_request("GET", _ruta_d, undefined)
            exit
        }
        reintentos_datos = 0
        mj_pend_jug = undefined
        // En red: si no se puede descargar el nivel, se sale de la sala (los demás no se quedan esperando)
        if (!is_undefined(mj_pend_red)) { mj_pend_red = undefined; red_cargando = false; mp_enviar({ t: "salir" }); global.mp_sala = undefined; pantalla = "red" }
        audio_play_sound(snd_wrong, 0, false)
        scr_toast(1, online_error_text(r.error))
        exit
    }
    reintentos_datos = 0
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
