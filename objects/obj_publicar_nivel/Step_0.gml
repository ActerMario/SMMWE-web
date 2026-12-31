t++
// ¡NIVEL SUPERADO! con su fanfarria; después se publica
if (fase == 0 && t == 1)
{
    audio_stop_all()
    snd3dw_play(snd_course_clear, 0, false)
}
// Como el original: fondo (52 pasos), texto (60), franja (26) y "Publicando.." 120 pasos antes de enviar
if (fase == 0 && t >= 138)
{
    fase = 1
    espera_envio = 120
}
// Fase 4: ¿cuándo se pueden leer los comentarios?
if (fase == 1 && com_lock < 0) { fase = 4; fase4_t = 0 }
if (fase == 4)
{
    var _x4 = mouse_x - camera_get_view_x(view_get_camera(0)), _y4 = mouse_y - camera_get_view_y(view_get_camera(0)), _a4 = opc
    fase4_t++
    opc = (_x4 >= 116 && _x4 < 268) ? ((_y4 >= 98 && _y4 < 119) ? 0 : ((_y4 >= 124 && _y4 < 145) ? 1 : -1)) : -1
    if (opc >= 0 && opc != _a4) { snd3dw_stop(snd_paloma_move); snd3dw_play(snd_paloma_move, 0, false) }
    if (opc >= 0 && fase4_t > 5 && mouse_check_button_pressed(mb_left))
    {
        snd3dw_play(snd_aceptar, 0, false)
        com_lock = opc
        fase = 1
        espera_envio = 60
    }
    exit
}
if (fase == 1 && espera_envio > 0)
{
    espera_envio--
    if (espera_envio == 0)
        publicar()
}
if (fase < 2)
    exit
var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx, my = mouse_y - cy
var antes = hover
hover = (mx >= 136 && my >= 130 && mx < 248 && my < 152)
if (hover && !antes)
{
    snd3dw_stop(snd_paloma_move)
    snd3dw_play(snd_paloma_move, 0, false)
}
if ((hover && mouse_check_button_pressed(mb_left)) || keyboard_check_pressed(vk_enter))
{
    snd3dw_play(snd_aceptar, 0, false)
    if (fase == 2)
        clipboard_set_text(codigo)
    // De vuelta al Guardabot
    global.postnivel = 0
    global.verpub = 0
    if (room == rm_guardabot)
    {
        instance_activate_all()
        instance_destroy()
    }
    else
    {
        scr_init_globals()
        room_goto(rm_guardabot)
    }
}
