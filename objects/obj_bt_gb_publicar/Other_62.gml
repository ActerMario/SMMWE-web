if (async_load[? "id"] != req || async_load[? "status"] == 1)
    exit
req = -1
var r = online_parse_response()
if (r.ok)
{
    audio_play_sound(snd_1up, 0, false)
    scr_toast(0, (tr("¡Publicado! Código: ", "Uploaded! Code: ", "Publicado! Código: ", "Pubblicato! Codice: ", "已发布！代码：")) + r.code)
}
else
{
    audio_play_sound(snd_wrong, 0, false)
    scr_toast(1, online_error_text(r.error))
}
