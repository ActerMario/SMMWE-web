/// @description Respuesta del voto: recuento real del servidor
if (async_load[? "id"] != req_voto || async_load[? "status"] == 1)
    exit
req_voto = -1
var r = online_parse_response()
if (r.ok)
    global.number_like = r.likes
else
    scr_toast(1, online_error_text(r.error))
