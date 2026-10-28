/// @description Votos y botón de reportar (solo en la pausa de Niveles Mundiales)
if (!pausa_nm)
    exit
var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx, my = mouse_y - cy
// Desafío de Mario Sin Fin: Skip! pasa al siguiente nivel sin contarlo como superado
if (global.dsm == 1 && !instance_exists(obj_settings_panel) && !instance_exists(obj_nm_reportar))
{
    var _sa = skip_hover
    skip_hover = (mx >= 255 && my >= 183 && mx < 321 && my < 204)
    if (skip_hover && !_sa)
    {
        audio_stop_sound(snd_paloma_move)
        audio_play_sound(snd_paloma_move, 0, false)
    }
    if (skip_hover && mouse_check_button_pressed(mb_left))
    {
        audio_play_sound(snd_salir_del_nivel, 0, false)
        global.sf_resultado = "skip"
        event_user(2)
        exit
    }
}
var _libre = (!instance_exists(obj_settings_panel) && !instance_exists(obj_nm_reportar))
var _antes = voto_hover, _antes_r = reporte_hover
voto_hover = 0
reporte_hover = 0
if (_libre)
{
    if (point_distance(mx, my, 281, 71) < 27) voto_hover = 1
    else if (point_distance(mx, my, 341, 71) < 27) voto_hover = -1
    reporte_hover = (mx >= 329 && my >= 183 && mx < 350 && my < 204)
}
if ((voto_hover != 0 && voto_hover != _antes) || (reporte_hover && !_antes_r))
{
    audio_stop_sound(snd_paloma_move)
    audio_play_sound(snd_paloma_move, 0, false)
}
if (!_libre || !mouse_check_button_pressed(mb_left))
    exit

if (voto_hover != 0)
{
    if (online_logged_in() && string_lower(string(global.author)) == string_lower(global.online_user))
    {
        audio_play_sound(snd_wrong, 0, false)
        exit
    }
    if (!online_logged_in())
    {
        audio_play_sound(snd_wrong, 0, false)
        scr_toast(1, tr("Inicia sesión en Niveles Mundiales", "Log in from Course World first", "Inicie sessão nos Níveis Mundiais", "Accedi dai Livelli Mondiali", "请先在世界关卡中登录"))
        exit
    }
    // Pulsar el voto que ya tienes lo quita
    var _nuevo = (global.nm_voto == voto_hover) ? 0 : voto_hover
    if (global.nm_voto == 1) global.number_like = max(0, real(global.number_like) - 1)
    if (_nuevo == 1) global.number_like = real(global.number_like) + 1
    global.nm_voto = _nuevo
    audio_play_sound((_nuevo == 0) ? snd_back : snd_aceptar, 0, false)
    req_voto = online_request("POST", "/api/levels/" + string(global.level_id) + "/vote", { vote: _nuevo })
    exit
}
if (reporte_hover)
{
    audio_play_sound(snd_abrir_menu, 0, false)
    with (instance_create_depth(0, 0, depth - 50, obj_nm_reportar))
        codigo = global.level_id
}
