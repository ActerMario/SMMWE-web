/// @description Votos y botón de reportar (solo en la pausa de Niveles Mundiales)
// Si la ventana cambia de tamaño con la pausa abierta, la cámara se mueve: el panel y los botones van con ella
var _dcx = camera_get_view_x(view_get_camera(0)) - pausa_cx, _dcy = camera_get_view_y(view_get_camera(0)) - pausa_cy
if (_dcx != 0 || _dcy != 0)
{
    pausa_cx += _dcx
    pausa_cy += _dcy
    x += _dcx
    y += _dcy
    with (obj_pausa_button) { base_x += _dcx; base_y += _dcy }
    with (obj_settings_button) { base_x += _dcx; base_y += _dcy }
}
pausa_colocar()
if (!pausa_nm)
    exit
var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx - global.vdx / 2, my = mouse_y - cy
var rx = mx - global.vdx / 2, ry = my - global.vdy   // el botón de reportar, en la esquina
// Desafío de Mario Sin Fin: Skip! pasa al siguiente nivel sin contarlo como superado
if (global.dsm == 1 && !global.sm_activo && !instance_exists(obj_settings_panel) && !(instance_exists(obj_nm_reportar) || instance_exists(obj_comentarios)))
{
    var _sa = skip_hover
    skip_hover = (mx >= 255 && ry >= 183 && mx < 321 && ry < 204)
    if (skip_hover && !_sa)
    {
        snd3dw_stop(snd_paloma_move)
        snd3dw_play(snd_paloma_move, 0, false)
    }
    if (skip_hover && mouse_check_button_pressed(mb_left))
    {
        snd3dw_play(snd_salir_del_nivel, 0, false)
        global.sf_resultado = "skip"
        event_user(2)
        exit
    }
}
var _libre = (!instance_exists(obj_settings_panel) && !(instance_exists(obj_nm_reportar) || instance_exists(obj_comentarios)))
var _antes = voto_hover, _antes_r = reporte_hover, _antes_c = com_hover
voto_hover = 0
reporte_hover = 0
com_hover = 0
if (_libre)
{
    if (com_boton)
    {
        if (mx >= 255 && my >= 88 && mx < 367 && my < 110) com_hover = 1
        else if (global.dsm == 0 && rx >= 255 && ry >= 183 && rx < 326 && ry < 204) com_hover = 2
    }
    if (point_distance(mx, my, 281, voto_y) < 27) voto_hover = 1
    else if (point_distance(mx, my, 341, voto_y) < 27) voto_hover = -1
    reporte_hover = (rx >= 329 && ry >= 183 && rx < 350 && ry < 204)
}
if ((voto_hover != 0 && voto_hover != _antes) || (reporte_hover && !_antes_r) || (com_hover != 0 && com_hover != _antes_c))
{
    snd3dw_stop(snd_paloma_move)
    snd3dw_play(snd_paloma_move, 0, false)
}
if (!_libre || !mouse_check_button_pressed(mb_left))
    exit

if (com_hover == 2)
{
    com_ver_poner(1 - global.com_ver)
    snd3dw_play((global.com_ver == 1) ? snd_aceptar : snd_back, 0, false)
    exit
}
if (com_hover == 1)
{
    if (!online_logged_in())
    {
        snd3dw_play(snd_wrong, 0, false)
        scr_toast(1, tr("Inicia sesión en Niveles Mundiales", "Log in from Course World first", "Inicie sessão nos Níveis Mundiais", "Accedi dai Livelli Mondiali", "请先在世界关卡中登录"))
        exit
    }
    snd3dw_play(snd_abrir_menu, 0, false)
    com_abre_poner(back, com_x, com_y, global.zona)
    exit
}
if (voto_hover != 0)
{
    if (online_logged_in() && string_lower(string(global.author)) == string_lower(global.online_user))
    {
        snd3dw_play(snd_wrong, 0, false)
        exit
    }
    if (!online_logged_in())
    {
        snd3dw_play(snd_wrong, 0, false)
        scr_toast(1, tr("Inicia sesión en Niveles Mundiales", "Log in from Course World first", "Inicie sessão nos Níveis Mundiais", "Accedi dai Livelli Mondiali", "请先在世界关卡中登录"))
        exit
    }
    // Pulsar el voto que ya tienes lo quita
    var _nuevo = (global.nm_voto == voto_hover) ? 0 : voto_hover
    if (global.nm_voto == 1) global.number_like = max(0, real(global.number_like) - 1)
    if (_nuevo == 1) global.number_like = real(global.number_like) + 1
    global.nm_voto = _nuevo
    snd3dw_play((_nuevo == 0) ? snd_back : snd_aceptar, 0, false)
    req_voto = online_request("POST", "/api/levels/" + string(global.level_id) + "/vote", { vote: _nuevo })
    exit
}
if (reporte_hover)
{
    snd3dw_play(snd_abrir_menu, 0, false)
    with (instance_create_depth(0, 0, depth - 50, obj_nm_reportar))
        codigo = global.level_id
}
