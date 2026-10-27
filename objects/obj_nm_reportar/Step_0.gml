var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx, my = mouse_y - cy
var dentro = function(_mx, _my, _x, _y, _w, _h) { return (_mx >= _x && _my >= _y && _mx < _x + _w && _my < _y + _h) }
hover = -2
if (dentro(mx, my, wx + 287, wy + 6, 15, 15)) hover = -1
for (var i = 0; i < 4; i++)
    if (dentro(mx, my, 78, 75 + i * 23.5, 226, 20)) hover = i
if (dentro(mx, my, 135, 172, 112, 22)) hover = 4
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
if (!mouse_check_button_pressed(mb_left) || req != -1)
    exit
if (hover >= 0 && hover <= 3)
{
    motivo = hover
    audio_play_sound(snd_select_guardabot, 0, false)
}
else if (hover == 4)
{
    if (motivo < 0) { audio_play_sound(snd_wrong, 0, false); scr_toast(1, txt_elige); exit }
    if (!online_logged_in())
    {
        audio_play_sound(snd_wrong, 0, false)
        scr_toast(1, tr("Inicia sesión en Niveles Mundiales", "Log in from Course World first", "Inicie sessão nos Níveis Mundiais", "Accedi dai Livelli Mondiali", "请先在世界关卡中登录"))
        exit
    }
    audio_play_sound(snd_aceptar, 0, false)
    req = online_request("POST", "/api/levels/" + string(codigo) + "/report", { reason: motivo })
}
