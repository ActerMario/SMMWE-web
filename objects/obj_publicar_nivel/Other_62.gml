/// @description Respuesta del servidor al publicar
if (async_load[? "id"] != req || async_load[? "status"] == 1)
    exit
req = -1
var r = online_parse_response()
if (r.ok)
{
    snd3dw_play(snd_1up, 0, false)
    codigo = r.code
    fase = 2
}
else
{
    snd3dw_play(snd_wrong, 0, false)
    error_txt = online_error_text(r.error)
    fase = 3
}
