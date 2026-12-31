/// @description Respuestas del servidor
var _al = red_resp()
var _id = _al[? "id"]
if (_al[? "status"] == 1)
    exit
var r
if (_id == req_lista)
{
    req_lista = -1
    r = online_parse_response()
    if (mezcla_t > 0) { lista_pend = r; exit }   // todavía se están marchando los de antes (Step)
    cargando = false
    lista_t = 0
    if (r.ok) { lista = r.worlds; if (array_length(lista) == 0) mensaje = txt.nadie }
    else mensaje = online_error_text(r.error)
}
else if (_id == req_mundo)
{
    req_mundo = -1
    cargando = false
    r = online_parse_response()
    if (!r.ok) { scr_toast(1, online_error_text(r.error)); exit }
    var _d = undefined
    try { _d = json_parse(r.data) } catch (_e) { _d = undefined }
    if (!sm_vale(_d)) { scr_toast(1, online_error_text("nivel_invalido")); exit }
    if (sm_falta_todo(_d) != "") { scr_toast(1, online_error_text("nivel_invalido")); exit }
    sm_gusta = r.liked
    sm_likes = r.likes
    global.sm_pend_d = _d
    global.sm_pend_c = r.code
    global.sm_pend_a = r.author
    cambia(function() { snd3dw_stop(snd_super_experto); jugar_mundo(global.sm_pend_d, global.sm_pend_c, "net", global.sm_pend_a) })
}
else if (_id == req_mios)
{
    req_mios = -1
    cargando = false
    r = online_parse_response()
    if (r.ok)
    {
        for (var _i = 0; _i < array_length(r.levels); _i++) if (autor_es_propio(r.levels[_i].author)) array_push(elg_mun, r.levels[_i])
        elg_pags = r.pages
    }
    else mensaje = online_error_text(r.error)
}
else if (_id == req_pub)
{
    req_pub = -1
    if (modo != "robot") exit
    cargando = false
    r = online_parse_response()
    if (r.ok)
    {
        global.sm_guardado.pub = r.code
        sm_escribir()
        ro_hueco = -1
        ro_boca = 40
        snd3dw_play(snd_aceptar, 0, false)
        scr_toast(0, txt.publicado)
    }
    else scr_toast(1, online_error_text(r.error))
}
else if (_id == req_nivel)
{
    req_nivel = -1
    r = online_parse_response()
    var _ok = r.ok
    if (_ok) _ok = (variable_struct_exists(r, "data") && is_string(r.data) && string_length(r.data) > 40)
    if (_ok)
    {
        carpeta_niveles()
        online_write_level(global.directorio + ONLINE_TMP_LEVEL, r.data)
        _ok = nivel_se_lee(global.directorio + ONLINE_TMP_LEVEL)
    }
    if (!_ok)
    {
        cargando = false
        scr_toast(1, online_error_text(r.ok ? "nivel_invalido" : r.error))
        if (r.ok || r.error == "nivel_no_encontrado")
        {
            // El autor lo ha borrado: se da por pasado para no dejar el mundo a medias
            var _p = global.sm_prog
            _p.hecho[_p.w][_p.pos] = true
            if (global.sm_dat.w[_p.w].c[_p.pos] == "G") { if (_p.w < array_length(global.sm_dat.w) - 1) { _p.w++; _p.pos = -1; cambia(al_mapa) } else { _p.fin = true; modo = "fin"; t0 = current_time } }
            else mapa_calcula()
            sm_guardar_partida()
        }
        exit
    }
    snd3dw_play(snd_mwc_entra, 0, false)
    espera_jugar = 60
}
