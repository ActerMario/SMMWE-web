/// @description Respuestas del servidor: el voto y si eres el primero en superarlo
var _al = red_resp()
if (_al[? "status"] == 1)
    exit
if (_al[? "id"] == req_clear)
{
    req_clear = -1
    var rc = online_parse_response()
    if (rc.ok && variable_struct_exists(rc, "first") && rc.first)
        primero = true
    exit
}
if (_al[? "id"] != req_voto)
    exit
req_voto = -1
var r = online_parse_response()
if (r.ok)
    global.number_like = r.likes
else
    scr_toast(1, online_error_text(r.error))
