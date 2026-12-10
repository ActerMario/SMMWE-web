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
    // Multijugador en red: el nivel no empieza hasta que acaba la presentación de los jugadores
    if (accion_datos == "jugar" && !is_undefined(mj_pend_red) && red_presenta_t > 0 && current_time < red_presenta_t + RED_PRESENTA_MS)
    {
        red_datos_pend = r
        exit
    }
    usar_datos(r)
}
