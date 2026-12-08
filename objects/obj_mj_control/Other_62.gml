/// @description Respuesta del voto de la pausa en red: recuento real del servidor
if (async_load[? "id"] != pausa_req || async_load[? "status"] == 1)
    exit
pausa_req = -1
var r = online_parse_response()
if (r.ok)
    global.number_like = r.likes
else
    scr_toast(1, online_error_text(r.error))
