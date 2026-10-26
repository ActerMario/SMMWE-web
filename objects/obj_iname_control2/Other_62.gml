if (async_load[? "id"] != req || async_load[? "status"] == 1)
    exit
req = -1
var r = online_parse_response()
if (r.ok)
{
    online_login_success(r.token, r.username, guardar_clave, instance_exists(campo_clave) ? campo_clave.new_texto : "")
    audio_play_sound(snd_aceptar, 0, false)
    instance_destroy()
    // Desde el globo del menú de inicio se va al título; desde cualquier otro sitio te quedas donde estabas
    if (room == rm_intro)
        room_goto(rm_title)
    else
        scr_toast(1, scr_language(97))
}
else
{
    mensaje = online_error_text(r.error)
    audio_play_sound(snd_wrong, 0, false)
}
