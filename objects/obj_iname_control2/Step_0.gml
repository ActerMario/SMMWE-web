// Enter = entrar; clics en la casilla y en los enlaces
// (con la ventana de Términos abierta no se toca nada de detrás)
if (req != -1 || instance_exists(obj_terminos))
    exit
if keyboard_check_pressed(vk_enter)
    event_user(0)
if (!mouse_check_button_pressed(mb_left))
    exit
var txt_enlace = modo_registro ? txt_iniciar : txt_crear
if (!modo_registro && mouse_x >= x + 12 && mouse_x < x + 28 + string_width(txt_guardar) && mouse_y >= y + 143 && mouse_y < y + 155)
{
    guardar_clave = !guardar_clave
    online_guardar_casilla(guardar_clave)
    audio_play_sound(snd_select_guardabot, 0, false)
}
else if (mouse_x >= x + 14 && mouse_x < x + 14 + string_width(txt_enlace) && mouse_y >= y + 170 && mouse_y < y + 184)
    event_user(2)
else if (mouse_x >= x + 146 - string_width(txt_terminos) && mouse_x < x + 146 && mouse_y >= y + 170 && mouse_y < y + 184)
{
    audio_play_sound(snd_select_guardabot, 0, false)
    instance_create_depth(0, 0, -100, obj_terminos)
}
