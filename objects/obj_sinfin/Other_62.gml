/// @description Respuestas del servidor
var _al = red_resp()
var _id = _al[? "id"]
if (_al[? "status"] == 1)
    exit
var r
if (_id == req_record)
{
    req_record = -1
    r = online_parse_response()
    if (r.ok) { record = max(r.best, sinfin_record(global.sf_estrellas)) }
}
else if (_id == req_fin)
{
    req_fin = -1
    r = online_parse_response()
    if (r.ok)
    {
        if (r.best == global.sf_superados && r.best > record)
            scr_toast(0, txt.nuevo_record)
        record = r.best
    }
}
else if (_id == req_siguiente)
{
    req_siguiente = -1
    r = online_parse_response()
    if (!r.ok)
    {
        cargando = false
        listo = true
        mensaje = online_error_text(r.error)
        exit
    }
    siguiente = r
    global.sf_jugados += ((global.sf_jugados == "") ? "" : ",") + r.code
    req_datos = online_request("GET", "/api/levels/" + r.code + "/data?play=1", undefined)
}
else if (_id == req_datos)
{
    req_datos = -1
    r = online_parse_response()
    var _mal = (r.ok && (!variable_struct_exists(r, "data") || !is_string(r.data) || string_length(r.data) < 41)) || (!r.ok && r.error == "nivel_no_encontrado")
    if (r.ok && !_mal)
    {
        carpeta_niveles()
        online_write_level(global.directorio + ONLINE_TMP_LEVEL, r.data)
        _mal = !nivel_se_lee(global.directorio + ONLINE_TMP_LEVEL)
    }
    // Como en la 3.6.0 V2: con un nivel dañado (o que ya no está) toca otro, sin gastar vidas ni Skips
    if (_mal && danados < 8)
    {
        danados++
        global.sf_ultimo = undefined
        guardar_partida()
        scr_toast(1, txt.danado)
        pedir_siguiente()
        exit
    }
    if (!r.ok || _mal)
    {
        danados = 0
        cargando = false
        listo = true
        mensaje = online_error_text(r.ok ? "nivel_invalido" : r.error)
        exit
    }
    danados = 0
    var _s = siguiente
    global.sf_ultimo = { code: _s.code, name: _s.name, author: _s.author, likes: variable_struct_exists(_s, "likes") ? _s.likes : 0, plays: _s.plays, tag1: _s.tag1, tag2: _s.tag2, style: _s.style, theme: variable_struct_exists(_s, "theme") ? _s.theme : -1 }
    guardar_partida()
    espera_jugar = 60
}
