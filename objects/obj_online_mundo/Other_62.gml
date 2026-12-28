/// @description Respuestas del servidor
var _id = async_load[? "id"]
if (obj_persistent.prueba_red) show_debug_message("async62 id=" + string(_id) + " estado=" + string(async_load[? "status"]) + " http=" + string(async_load[? "http_status"]) + " mj=" + string(req_mj))
if (async_load[? "status"] == 1)
    exit

// ----- Amigos, notificaciones y chat -----
if (_id == req_amigos)
{
    req_amigos = -1
    var r = online_parse_response()
    if (r.ok) amigos = r
    else amigos = { error: online_error_text(r.error) }
    exit
}
if (_id == req_notifs)
{
    req_notifs = -1
    var r = online_parse_response()
    if (!r.ok || !variable_struct_exists(r, "items")) { if (!is_struct(notifs)) notifs = { items: [], unseen: 0, chat_unread: 0 }; exit }
    // Aviso de lo nuevo (no la primera vez)
    if (notifs_antes >= 0 && r.unseen > notifs_antes && !(pantalla == "amigos" && amigos_tab == 2)) scr_toast(0, am.nueva_notif)
    else if (chat_antes >= 0 && r.chat_unread > chat_antes && pantalla != "chat") scr_toast(0, am.nuevo_msg)
    notifs_antes = r.unseen; chat_antes = r.chat_unread
    notifs = r
    // Mirando las notificaciones: quedan vistas
    if (pantalla == "amigos" && amigos_tab == 2 && r.unseen > 0)
    {
        req_notifs_vistas = online_request("POST", "/api/notifications/seen", {})
        notifs.unseen = 0; notifs_antes = 0
    }
    // Cambió algo (una solicitud nueva, mensajes...): la lista de amigos también
    if (pantalla == "amigos") pedir_amigos()
    exit
}
if (_id == req_notifs_vistas) { req_notifs_vistas = -1; exit }
if (_id == req_amigo_acc)
{
    req_amigo_acc = -1
    var r = online_parse_response()
    if (r.ok)
    {
        if (amigo_acc_tipo == "anadir") { snd3dw_play(snd_aceptar, 0, false); scr_toast(0, (variable_struct_exists(r, "friends") && r.friends) ? am.ya_amigos_ok : am.solicitud_ok) }
        else if (amigo_acc_tipo == "aceptar") scr_toast(0, am.ya_amigos_ok)
        else if (amigo_acc_tipo == "discord_si") scr_toast(0, am.discord_ok)
    }
    else
    {
        snd3dw_play(snd_wrong, 0, false)
        scr_toast(1, online_error_text(r.error))
    }
    pedir_amigos(); pedir_notifs()
    exit
}
if (_id == req_chat)
{
    req_chat = -1
    chat_t = current_time + 3000
    var r = online_parse_response()
    if (pantalla != "chat") exit
    if (!r.ok)
    {
        if (r.error == "no_sois_amigos") { scr_toast(1, online_error_text(r.error)); pantalla = "amigos"; foco = ""; pedir_amigos() }
        exit
    }
    for (var i = 0; i < array_length(r.messages); i++)
    {
        var _m = r.messages[i]
        if (_m.id <= chat_ult) continue
        array_push(chat_msgs, _m)
        chat_ult = _m.id
    }
    // Solo los últimos 100
    if (array_length(chat_msgs) > 100) array_delete(chat_msgs, 0, array_length(chat_msgs) - 100)
    exit
}
if (_id == req_chat_env)
{
    req_chat_env = -1
    var r = online_parse_response()
    if (r.ok) { chat_scroll = 0; pedir_chat() }
    else { snd3dw_play(snd_wrong, 0, false); scr_toast(1, online_error_text(r.error)) }
    exit
}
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
        snd3dw_play(snd_aceptar, 0, false)
        scr_toast(0, txt.borrado)
        pantalla = volver_a
        if (pantalla == "lista" || pantalla == "perfil") { pedir_lista(); perfil = undefined }
    }
    else
    {
        snd3dw_play(snd_wrong, 0, false)
        scr_toast(1, online_error_text(r.error))
    }
    exit
}
// Ficha del creador
if (_id == req_perfil)
{
    req_perfil = -1
    var r = online_parse_response()
    if (r.ok) perfil = r
    else { perfil = { error: online_error_text(r.error) } }
    exit
}
// Cambiar nombre
if (_id == req_nombre)
{
    req_nombre = -1
    var r = online_parse_response()
    if (r.ok)
    {
        snd3dw_play(snd_aceptar, 0, false)
        scr_toast(0, mm.nombre_ok)
        global.online_user = r.username
        online_apply_session()
        // El usuario recordado para iniciar sesión también cambia
        var _rec = online_remembered_login()
        if (_rec[0] != "")
        {
            var _f = file_text_open_write(working_directory + ONLINE_LOGIN_FILE)
            file_text_write_string(_f, r.username)
            file_text_writeln(_f)
            file_text_write_string(_f, (_rec[1] != "") ? base64_encode(_rec[1]) : "")
            file_text_close(_f)
        }
        perfil = undefined
    }
    else
    {
        snd3dw_play(snd_wrong, 0, false)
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
        // (un servidor de los de antes no tiene la de Kaizo y manda la de Prometedores)
        clasif = (clasif_tab == 2 && !variable_struct_exists(r, "type")) ? [] : r.entries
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
        // Kaizo con un servidor de los de antes (no sabe ordenar por eso y manda los recientes): solo los marcados
        if (pestana == 8)
        {
            var _solo = []
            for (var _k = 0; _k < array_length(r.levels); _k++)
                if (variable_struct_exists(r.levels[_k], "kaizo") && r.levels[_k].kaizo == 1) array_push(_solo, r.levels[_k])
            if (array_length(_solo) == 0) r.pages = 1
            r.levels = _solo
        }
        // Ficha del creador: al bajar se van añadiendo páginas
        if (lista_anadir)
            for (var _k = 0; _k < array_length(r.levels); _k++) array_push(niveles, r.levels[_k])
        else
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
        if (pantalla == "hub") volver_a = "hub"           // ID desde el menú: se vuelve al menú
        if (pantalla == "amigos") volver_a = "amigos"     // nivel de una notificación: encima de amigos
        pantalla = "detalle"
    }
    else if (r.status == 404 && abrir_por_id_ultimo != "")
    {
        // No hay un nivel con ese ID: puede ser el de un jugador
        cargando = true
        req_perfil_id = online_request("GET", "/api/profile?id=" + url_enc(abrir_por_id_ultimo), undefined)
    }
    else
    {
        snd3dw_play(snd_wrong, 0, false)
        scr_toast(1, online_error_text(r.error))
    }
}
else if (_id == req_perfil_id)
{
    req_perfil_id = -1
    cargando = false
    var r = online_parse_response()
    if (r.ok)
    {
        // Ficha del jugador encontrado
        perfil_de = (online_logged_in() && string_lower(r.name) == string_lower(global.online_user)) ? "" : r.name
        // (desde el menú, encima de él y sin fundido)
        perfil_desde_hub = (pantalla == "hub")
        perfil_volver = "hub"
        if (perfil_desde_hub) { pantalla = "perfil"; perfil = r; perfil_pestana(0) }
        else
        {
            var _r = r
            fundido(method({ o: id, r: _r }, function() { with (o) { pantalla = "perfil"; perfil = other.r; perfil_pestana(0) } }))
        }
    }
    else
    {
        snd3dw_play(snd_wrong, 0, false)
        scr_toast(1, online_error_text("nivel_no_encontrado"))
    }
}
else if (_id == req_outfit)
{
    req_outfit = -1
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
        snd3dw_play(snd_wrong, 0, false)
        scr_toast(1, online_error_text(r.error))
        exit
    }
    reintentos_datos = 0
    // Multijugador en red: el nivel no empieza hasta que acaba la presentación de los jugadores
    if (accion_datos == "jugar" && !is_undefined(mj_pend_red) && red_presenta_t > 0 && current_time < red_presenta_t + RED_PRESENTA_MS)
    {
        red_datos_pend = r
        exit
    }
    usar_datos(r)
}
