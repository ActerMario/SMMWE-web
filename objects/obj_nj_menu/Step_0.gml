var _vx = vista_x() + global.vdx, _vy = vista_y() + global.vdy
var mx = mouse_x - _vx, my = mouse_y - _vy, clic = mouse_check_button_pressed(mb_left)
var _bloqueo = (instance_exists(obj_edit_menu) || instance_exists(obj_settings_panel) || instance_exists(obj_iname_control) || instance_exists(obj_ventana_verificar))
entra = min(entra + 1, 15)
if (sel >= 0) ab_t = min(ab_t + 1, 10)
if (ab_ant >= 0) { ab_u--; if (ab_u <= 0) ab_ant = -1 }
flecha = clamp(flecha + ((scroll > 4) ? 1 : -1), 0, 5)
if (scroll_meta >= 0)
{
    var _d = scroll_meta - scroll
    scroll = (abs(_d) < 1) ? scroll_meta : scroll + _d * 0.3
    if (abs(_d) < 1) scroll_meta = -1
}
if (_bloqueo || bloqueado_antes) { bloqueado_antes = _bloqueo; hover = ""; exit }
if (!sellos && espera <= 0)
{
    var _r = (mouse_wheel_down() - mouse_wheel_up()) * 34 + (keyboard_check(vk_down) - keyboard_check(vk_up)) * 5
    if (_r != 0) scroll_meta = -1
    if (scroll_meta < 0) scroll = lista_rueda("nj", scroll, _r, lis_max())
    if (clic && mx > 60 && mx < 380 && my > 46) arrastra = [my, scroll, (mx > 362) ? -max(1, lis_max() / 140) : 1]
    if (!mouse_check_button(mb_left)) arrastra = undefined
    if (is_array(arrastra) && abs(arrastra[0] - my) > 3) { scroll = arrastra[1] + (arrastra[0] - my) * arrastra[2]; scroll_meta = -1 }
}
if (scroll_meta < 0) scroll = clamp(scroll, 0, lis_max())
hover = ""
for (var _i = 0; _i < array_length(zonas); _i++)
{
    var _z = zonas[_i]
    if (dentro(mx, my, _z[1], _z[2], _z[3], _z[4])) hover = _z[0]
}
if (hover != hover_antes && hover != "") { snd3dw_stop(snd_panel_right_move); snd3dw_play(snd_panel_right_move, 0, false) }
hover_antes = hover
if (espera > 0) { espera--; if (espera == 0) { espera = -1; cambia(al_nivel) } exit }
if (!clic) exit
if (hover == "menu") { snd3dw_play(snd_abrir_menu, 0, false); instance_create(_vx, _vy, obj_edit_menu); exit }
if (hover == "volver") { snd3dw_play(snd_back, 0, false); cambia(function() { with (obj_online_mundo) pantalla = "hub"; instance_destroy() }); exit }
if (hover == "perfil") { snd3dw_play(snd_aceptar, 0, false); with (obj_online_mundo) { perfil_de = ""; perfil_volver = "hub"; perfil_desde_hub = true; pantalla = "perfil"; perfil = undefined; perfil_pestana(0) } instance_destroy(); exit }
if (hover == "sellos") { snd3dw_play(sellos ? snd_back : snd_aceptar, 0, false); sellos = !sellos; exit }
if (sellos) exit
if (hover == "subir") { snd3dw_play(snd_aceptar, 0, false); if (sel >= 0) elige(sel); scroll_meta = 0; exit }
if (cargando) exit
if (hover == "recargar") { snd3dw_play(snd_aceptar, 0, false); cargando = true; scroll_meta = 0; req_ev = online_request("GET", "/api/ninji", undefined); exit }
if (string_copy(hover, 1, 1) == "e")
{
    var _i = real(string_delete(hover, 1, 1))
    snd3dw_play((_i == sel) ? snd_back : snd_aceptar, 0, false)
    elige(_i)
}
else if (hover == "otros") { snd3dw_play(snd_aceptar, 0, false); ver_top = !ver_top }
else if (sel < 0) exit
else if (hover == "jugar")
{
    if (!online_logged_in()) { snd3dw_play(snd_abrir_menu, 0, false); instance_create(_vx + 112, _vy + 12, obj_iname_control2); exit }
    snd3dw_play(snd_letsgo, 0, false)
    cargando = true
    datos = undefined
    fan = undefined
    req_nivel = online_request("GET", "/api/levels/" + eventos[sel].code + "/data?play=1", undefined)
    req_fan = online_request("GET", "/api/ninji/" + string(eventos[sel].week) + "/ghosts", undefined)
}
