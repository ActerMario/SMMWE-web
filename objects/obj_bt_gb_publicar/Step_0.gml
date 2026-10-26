hover = (mouse_x >= x && mouse_y >= y && mouse_x < x + 53 && mouse_y < y + 21)
if (!hover || !mouse_check_button_pressed(mb_left) || req != -1 || global.levelguardabot == "")
    exit
var es = (global.idioma == 0)
if (!online_logged_in())
{
    audio_play_sound(snd_wrong, 0, false)
    scr_toast(1, es ? "Inicia sesión en Niveles Mundiales" : "Log in from Course World first")
    exit
}
var nombre = global.levelguardabot
if (string_pos(".swe", nombre) == string_length(nombre) - 3)
    nombre = string_copy(nombre, 1, string_length(nombre) - 4)
var datos = online_level_payload(global.directorio + global.levelguardabot, nombre)
if (is_undefined(datos))
{
    audio_play_sound(snd_wrong, 0, false)
    scr_toast(1, online_error_text("nivel_invalido"))
    exit
}
audio_play_sound(snd_aceptar, 0, false)
req = online_request("POST", "/api/levels", datos)
