t++
anim += 0.3
var mx = mouse_x - camera_get_view_x(view_get_camera(0)), my = mouse_y - camera_get_view_y(view_get_camera(0))
if (instance_exists(obj_ventana_verificar)) { hov = ""; exit }
hov = ""
for (var i = array_length(zonas) - 1; i >= 0; i--)
{
    var _z = zonas[i]
    if (mx >= _z[1] && my >= _z[2] && mx < _z[1] + _z[3] && my < _z[2] + _z[4]) { hov = _z[0]; break }
}
if (hov != "" && hov != hov_antes && hov != "lienzo")
{
    snd3dw_stop(snd_paloma_move)
    snd3dw_play(snd_paloma_move, 0, false)
}
hov_antes = hov
// Escribiendo el texto
if (escribe && !teclado_movil())
{
    if (string_length(keyboard_string) > 100) keyboard_string = string_copy(keyboard_string, 1, 100)
    texto = string_replace_all(keyboard_string, "#", "")
    if (keyboard_check_pressed(vk_enter)) { escribe = false; exit }
}
if (keyboard_check_pressed(vk_escape) && req_env == -1)
{
    if (escribe) escribe = false
    else sale()
    exit
}
if (t < 3) exit
var _pulsa = mouse_check_button_pressed(mb_left)
// La lista se mueve con la rueda, las flechas o arrastrando
if (modo == "ver")
{
    var _m = com_max()
    scroll = lista_rueda("com", scroll, (mouse_wheel_down() - mouse_wheel_up()) * 45 + (keyboard_check(vk_down) - keyboard_check(vk_up)) * 5, _m)
    if (_pulsa && hov == "") arrastra = [my, scroll]
    if (!mouse_check_button(mb_left)) arrastra = undefined
    if (is_array(arrastra)) scroll = arrastra[1] + (arrastra[0] - my) * ((mx > 364) ? -max(1, _m / 140) : 1)
    scroll = clamp(scroll, 0, _m)
}
// Dibujando
if (sub == "dibujo")
{
    if (_pulsa && hov == "lienzo")
        trazo = [(goma >= 0) ? COM_GOMA : color, (goma >= 0) ? 4 + goma : grosor, lz_x(), lz_y()]
    else if (is_array(trazo) && mouse_check_button(mb_left))
    {
        var _n = array_length(trazo), _x = lz_x(), _y = lz_y()
        if (point_distance(trazo[_n - 2], trazo[_n - 1], _x, _y) >= 2) array_push(trazo, _x, _y)
    }
    if (is_array(trazo) && !mouse_check_button(mb_left))
    {
        array_push(trazos, trazo)
        trazo = undefined
    }
}
if (!_pulsa || req_env != -1) exit
if (escribe && hov != "texto") escribe = false
if (hov == "" || hov == "lienzo") exit
var _q = string_split(hov, ":"), _n = (array_length(_q) > 1) ? real(_q[1]) : 0
switch (_q[0])
{
    case "salir": sale(); exit
    case "pagina":
        if (req != -1) exit
        snd3dw_play(snd_select_guardabot, 0, false)
        com_pide(_n)
        break
    case "sellos":
        if (req != -1) exit
        snd3dw_play(snd_select_guardabot, 0, false)
        con_sellos = 1 - con_sellos
        com_pide(0)
        break
    case "otro":   // borrar (el suyo, o en su nivel) o denunciar
        if (req_otro != -1) exit
        if (!online_logged_in()) { snd3dw_play(snd_wrong, 0, false); scr_toast(1, online_error_text("sin_sesion")); exit }
        snd3dw_play(snd_abrir_menu, 0, false)
        otro = _n
        var _v = instance_create_depth(0, 0, depth - 100, obj_ventana_verificar)
        _v.texto = lista[_n].del ? tr("¿Quieres borrar este comentario?", "Delete this comment?", "Apagar este comentário?", "Eliminare questo commento?", "要删除这条评论吗？")
            : tr("¿Quieres denunciar este comentario?", "Report this comment?", "Denunciar este comentário?", "Segnalare questo commento?", "要举报这条评论吗？")
        _v.accion = method(self, function() {
            var _c = lista[otro], _u = "/api/levels/" + string(codigo) + "/comments/" + string(_c.id)
            if (_c.del) req_otro = online_request("DELETE", _u, undefined)
            else req_otro = online_request("POST", _u + "/report", {})
        })
        break
    case "tipo":
        snd3dw_play(snd_select_guardabot, 0, false)
        tipo = _n
        if (_n == 1) { sub = "dibujo"; lienzo_sucio() }
        if (_n == 2) sub = "sello"
        if (_n == 0)
        {
            escribe = true
            if (teclado_movil()) peticion = get_string_async(txt_titulo, texto)
            else keyboard_string = texto
        }
        break
    case "texto":
        escribe = true
        if (teclado_movil()) peticion = get_string_async(txt_titulo, texto)
        else keyboard_string = texto
        break
    case "emo": snd3dw_play(snd_select_guardabot, 0, false); emo = _n; break
    case "sello": snd3dw_play(snd_aceptar, 0, false); sello = _n; sub = ""; break
    case "color": snd3dw_play(snd_select_guardabot, 0, false); color = _n; goma = -1; break
    case "lapiz": snd3dw_play(snd_select_guardabot, 0, false); grosor = _n; goma = -1; break
    case "goma": snd3dw_play(snd_select_guardabot, 0, false); goma = _n; break
    case "deshacer": snd3dw_play(snd_back, 0, false); if (array_length(trazos) > 0) array_pop(trazos); lienzo_sucio(); break
    case "vaciar": snd3dw_play(snd_back, 0, false); trazos = []; lienzo_sucio(); break
    case "listo": snd3dw_play(snd_aceptar, 0, false); sub = ""; break
    case "publicar":
        if (!hay_algo()) { snd3dw_play(snd_wrong, 0, false); scr_toast(1, online_error_text("comentario_vacio")); exit }
        snd3dw_play(snd_abrir_menu, 0, false)
        sub = "aviso"
        break
    case "enviar": snd3dw_play(snd_aceptar, 0, false); envia(); break
}
