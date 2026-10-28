/// @description Respuestas del servidor
var _id = async_load[? "id"]
if (async_load[? "status"] == 1)
    exit
var r
if (_id == req_record)
{
    req_record = -1
    r = online_parse_response()
    if (r.ok) record = r.best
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
    if (!r.ok || !variable_struct_exists(r, "data") || !is_string(r.data) || string_length(r.data) < 41)
    {
        cargando = false
        listo = true
        mensaje = online_error_text(r.ok ? "nivel_invalido" : r.error)
        exit
    }
    online_write_level(global.directorio + ONLINE_TMP_LEVEL, r.data)
    guardar_partida()
    espera_jugar = 30
}
