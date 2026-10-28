if (espera > 0) { espera--; exit }
var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx, my = mouse_y - cy
hover = -2
if (mx >= 310 && my >= 57 && mx < 325 && my < 72) hover = -1
else if (mx >= 136 && my >= 132 && mx < 248 && my < 154) hover = 1
if (hover != hover_antes && hover != -2)
{
    audio_stop_sound(snd_paloma_move)
    audio_play_sound(snd_paloma_move, 0, false)
}
hover_antes = hover
if (keyboard_check_pressed(vk_escape) || (hover == -1 && mouse_check_button_pressed(mb_left)))
{
    audio_play_sound(snd_back, 0, false)
    instance_destroy()
    exit
}
if ((hover == 1 && mouse_check_button_pressed(mb_left)) || keyboard_check_pressed(vk_enter))
{
    // Sí: a jugar el nivel; al llegar a la meta queda marcado como completado y ya se puede publicar
    audio_stop_sound(snd_guardabot)
    audio_play_sound(snd_inventory, 0, false)
    if (!is_undefined(accion))
    {
        audio_play_sound(snd_aceptar, 0, false)
        accion()
        instance_destroy()
        exit
    }
    // Modo comprobación de OpenWE: "¡Supéralo desde el principio!" y al morir se empieza de cero
    global.postnivel = 1
    global.verpub = 1
    global.level_g = 1
    room_goto(rm_guardabot_play)
    instance_destroy()
}
