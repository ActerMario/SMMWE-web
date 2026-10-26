// Enter = entrar; clics en la casilla y en los enlaces
if (req != -1)
    exit
if keyboard_check_pressed(vk_enter)
    event_user(0)
if (!mouse_check_button_pressed(mb_left))
    exit
var txt_enlace = modo_registro ? txt_iniciar : txt_crear
if (!modo_registro && mouse_x >= x + 14 && mouse_x < x + 30 && mouse_y >= y + 149 && mouse_y < y + 165)
{
    guardar_clave = !guardar_clave
    audio_play_sound(snd_select_guardabot, 0, false)
}
else if (mouse_x >= x + 14 && mouse_x < x + 14 + string_width(txt_enlace) && mouse_y >= y + 175 && mouse_y < y + 189)
    event_user(2)
else if (mouse_x >= x + 146 - string_width(txt_terminos) && mouse_x < x + 146 && mouse_y >= y + 175 && mouse_y < y + 189)
{
    if IS_WEB url_open_ext("https://game.smmwe.xyz/terms/", "_blank")
    else url_open("https://game.smmwe.xyz/terms/")
}
