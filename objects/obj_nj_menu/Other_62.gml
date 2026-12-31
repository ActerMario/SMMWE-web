/// @description Respuestas del servidor
var _al = red_resp()
var _id = _al[? "id"]
if (_al[? "status"] == 1)
    exit
var r
if (_id == req_ev)
{
    req_ev = -1
    cargando = false
    r = online_parse_response()
    if (!r.ok) { mensaje = (r.error == "ruta_no_encontrada") ? txt.ninguno : online_error_text(r.error); exit }
    mensaje = ""
    eventos = r.events
    quedan = r.ends_in
    t_quedan = current_time
    if (array_length(eventos) == 0) { mensaje = txt.vacio; exit }
    var _s = 0, _volver = !cargado && global.nj_semana > 0
    sel = -1; ab_ant = -1; ab_t = 0
    top = []
    for (var _i = 0; _i < array_length(eventos); _i++) if (eventos[_i].week == global.nj_semana) _s = _i
    if (_volver) elige(_s)
    cargado = true
}
else if (_id == req_top)
{
    req_top = -1
    r = online_parse_response()
    if (r.ok) { top = r.top; pos = r.pos }
}
else if (_id == req_nivel || _id == req_fan)
{
    r = online_parse_response()
    if (_id == req_fan)
    {
        req_fan = -1
        fan = []   // (sin fantasmas también se puede correr)
        if (r.ok)
            for (var _i = 0; _i < array_length(r.ghosts); _i++)
                array_push(fan, { r: nj_lee(r.ghosts[_i].ghost), yo: r.ghosts[_i].me, lado: 1, ms: r.ghosts[_i].ms })
    }
    else
    {
        req_nivel = -1
        var _ok = r.ok
        if (_ok) _ok = (variable_struct_exists(r, "data") && is_string(r.data) && string_length(r.data) > 40)
        if (_ok)
        {
            carpeta_niveles()
            online_write_level(global.directorio + ONLINE_TMP_LEVEL, r.data)
            _ok = nivel_se_lee(global.directorio + ONLINE_TMP_LEVEL)
        }
        if (!_ok) { cargando = false; scr_toast(1, online_error_text(r.ok ? "nivel_invalido" : r.error)); exit }
        datos = true
    }
    if (cargando && !is_undefined(datos) && !is_undefined(fan)) espera = 40
}
