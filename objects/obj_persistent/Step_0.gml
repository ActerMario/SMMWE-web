if (permiso_t > 0 && room == rm_title && delta_time < 150000)   // (con el juego ya fluido: ver Other_2)
{
    permiso_t--
    if (permiso_t == 0 && os_check_permission("android.permission.WRITE_EXTERNAL_STORAGE") == os_permission_denied)
        os_request_permission("android.permission.WRITE_EXTERNAL_STORAGE")
}
if (prueba != "" && get_timer() > 9000000)   // (ver Create)
{
    if (room != rm_course_world) { if (instance_exists(obj_login_control) && get_timer() < 180000000) room_goto(rm_course_world) }
    else if instance_exists(obj_online_mundo)
    {
        global.online_token = "x"
        global.online_user = "prueba"
        with (obj_online_mundo)
        {
            pantalla = "maker"
            if (other.prueba == "mii") mii_abrir()
            if (other.prueba == "red")   // partida rápida que empieza sola
            {
                global.mp_sala = undefined
                mp_enviar({ t: "rapida", modo: "coop" })
                red_busca_modo = "coop"; red_busca_t = 0; mj_busca = ""
                mj_pedir_mundo()
                pantalla = "red_busca"
                other.prueba_red = true
                mp_sonda()
            }
        }
        prueba = ""
    }
}
if (global.zona_negro == 2)   // por si no se llegara a salir por ninguna tubería
{
    zona_negro_t--
    if (zona_negro_t <= 0) zona_abrir()
}
estilo_3dw_sync()   // sprites de 3D World si toca
glitch_sync()   // sprites del tema glitch si toca
// Móviles que no pueden: unos 3 segundos seguidos por debajo de 45 fps con un nivel delante → se quita el relieve
// de 3D World y, si sigue igual, las sombras. (Solo en móviles y teles; en el PC no se toca nada)
if (global.ligero < 2 && modo_android == 1 && instance_exists(obj_levelmanager))
{
    if (fps > 0 && fps < 45) ligero_t++ else ligero_t = max(0, ligero_t - 2)
    if (ligero_t > 60)
    {
        ligero_t = 0
        if (global.ligero == 0 && global.e3dw_activo) global.ligero = 1
        else global.ligero = 2
    }
}
else ligero_t = 0
// Modo rendimiento de los Ajustes: sin relieve, sombras ni partículas de fondo, y la imagen a 2x (suave_resolucion)
if (global.rendimiento != rendim_antes)
{
    rendim_antes = global.rendimiento
    global.ligero = (rendim_antes == 1) ? 2 : 0
}
if (!global.e3dw_activo || global.ligero > 0) { global.rel_a = 0; global.rel_juego = false }   // sin relieve fuera de 3D World
if (global.e3dw_activo && !instance_exists(obj_relieve_3dw)) instance_create_depth(0, 0, 250, obj_relieve_3dw)   // relieve del suelo
a3_paso()   // 3D World: reloj y páginas de las animaciones oficiales (scr_anim3d)
luigi_nsmbu_sync()   // Luigi, Toad y Toadette en NSMBU, 3D World y Newer si toca
if (tv_activo())
{
    if (!global.tv_ligero && instance_exists(obj_levelmanager))
    {
        if (fps_real < game_get_speed(gamespeed_fps) * 0.9) tv_lento++ else tv_lento = max(0, tv_lento - 2)
        if (tv_lento > 180) global.tv_ligero = true   // unos 3 segundos seguidos sin llegar
    }
    // Android TV: mando de la tele (ver Create). Modo 0 = menús (saltar de botón en botón),
    // 1 = jugando un nivel, 2 = pantalla de "Touch here" con Mario
    var _tv_modo = 0
    if (room != rm_title && instance_exists(obj_mario) && instance_exists(obj_levelmanager) && obj_levelmanager.editor == 0 && !instance_exists(obj_menu_pausa) && !instance_exists(obj_ventana))
        _tv_modo = 1
    else if (room == rm_title && instance_exists(obj_mario) && instance_exists(obj_title_oprime) && obj_title_oprime.sprite_index != spr_back_button_white)   // ya abierto el menú (Crear / Jugar) es el botón de volver
        _tv_modo = 2
    else if (room == rm_editor && instance_exists(obj_levelmanager) && obj_levelmanager.editor == 1
        && !instance_exists(obj_edit_menu) && !instance_exists(obj_settings_panel) && !instance_exists(obj_panel_expand) && !instance_exists(obj_rueda_sonidos)
        && !instance_exists(obj_panelparent) && !instance_exists(obj_ventana) && !instance_exists(obj_gb_level)
        && !instance_exists(obj_ventana_verificar) && !instance_exists(obj_iname_control2))   // con un menú abierto, de botón en botón
        _tv_modo = 3
    var _tv_b = tv_estado() | tv_pulsados()
    if (_tv_b != 0) tv_usado = true
    if (tv_pausa_soltar) { tv_pausa_soltar = false; keyboard_key_release(vk_return) }
    if (tv_esc_soltar) { tv_esc_soltar = false; keyboard_key_release(vk_escape) }
    if (_tv_modo != tv_juego_antes)
    {
        // al cambiar de modo, soltar lo que el mando tuviera pulsado en el juego
        if (tv_juego_antes == 1 || tv_juego_antes == 2 || (tv_juego_antes == 3 && tv_ed_camara))
        {
            tv_tecla(0, tv_bits_antes, 1, global.arriba); tv_tecla(0, tv_bits_antes, 2, global.abajo); tv_tecla(0, tv_bits_antes, 4, global.izquierda); tv_tecla(0, tv_bits_antes, 8, global.derecha)
            if (tv_juego_antes == 1) tv_tecla(0, tv_bits_antes, 16, global.saltar)
            if (tv_central_salto) keyboard_key_release(global.saltar)
            if (tv_atras_b) keyboard_key_release(global.lanzar_agarrar)
        }
        if (tv_ed_toque)
        {
            var _tvv = tv_vista()
            var _tvp = tv_a_ventana(_tvv[0] + tv_rx, _tvv[1] + tv_ry)
            tv_toque_ed(2, _tvp[0], _tvp[1]); tv_ed_toque = false
        }
        tv_atras_b = false; tv_atras_t = -1; tv_central_salto = false; tv_central_t = -1; tv_ed_camara = false
        tv_bits_antes = (_tv_modo == 0) ? _tv_b : 0
        tv_juego_antes = _tv_modo
        tv_cursor((_tv_modo == 0) ? 1 : 0)
    }
    if (_tv_modo == 3)
    {
        // Editor: las flechas mueven el cursor del juego; el central toca (y arrastra si se mantiene)
        tv_leer()
        var _v = tv_vista()
        if (tv_rx < 0) { tv_rx = _v[2] / 2; tv_ry = _v[3] / 2 }
        var _antes_x = tv_rx, _antes_y = tv_ry
        // atrás: alterna entre mover el cursor y mover la cámara (las flechas van al editor como el teclado)
        if ((_tv_b & 32) && !(tv_bits_antes & 32))
        {
            if (tv_ed_camara) { tv_tecla(0, tv_bits_antes, 1, global.arriba); tv_tecla(0, tv_bits_antes, 2, global.abajo); tv_tecla(0, tv_bits_antes, 4, global.izquierda); tv_tecla(0, tv_bits_antes, 8, global.derecha) }
            else { tv_tecla(_tv_b, 0, 1, global.arriba); tv_tecla(_tv_b, 0, 2, global.abajo); tv_tecla(_tv_b, 0, 4, global.izquierda); tv_tecla(_tv_b, 0, 8, global.derecha) }
            tv_ed_camara = !tv_ed_camara
        }
        else if (tv_ed_camara)
        {
            tv_tecla(_tv_b, tv_bits_antes, 1, global.arriba)
            tv_tecla(_tv_b, tv_bits_antes, 2, global.abajo)
            tv_tecla(_tv_b, tv_bits_antes, 4, global.izquierda)
            tv_tecla(_tv_b, tv_bits_antes, 8, global.derecha)
        }
        var _dirs = [1, 2, 4, 8], _dx = [0, 0, -1, 1], _dy = [-1, 1, 0, 0]
        for (var _d = 0; _d < 4 && !tv_ed_camara; _d++)
        {
            var _bit = _dirs[_d]
            // suave: un toque lo mueve un poco y mantenido va cada vez más rápido
            if ((_tv_b & _bit) && !(tv_bits_antes & _bit)) { tv_ed_t[_d] = current_time; tv_rx += _dx[_d] * 2; tv_ry += _dy[_d] * 2 }
            else if ((_tv_b & _bit) && current_time - tv_ed_t[_d] > 90)
            {
                var _vel = min(6, 1.5 + (current_time - tv_ed_t[_d] - 90) / 120)
                tv_rx += _dx[_d] * _vel; tv_ry += _dy[_d] * _vel
            }
        }
        tv_rx = clamp(tv_rx, 0, _v[2] - 1); tv_ry = clamp(tv_ry, 0, _v[3] - 1)
        var _pp = tv_a_ventana(_v[0] + tv_rx, _v[1] + tv_ry)
        if ((_tv_b & 16) && !(tv_bits_antes & 16)) { tv_toque_ed(0, _pp[0], _pp[1]); tv_ed_toque = true }
        else if ((_tv_b & 16) && tv_ed_toque && (tv_rx != _antes_x || tv_ry != _antes_y)) tv_toque_ed(1, _pp[0], _pp[1])
        else if (!(_tv_b & 16) && tv_ed_toque) { tv_toque_ed(2, _pp[0], _pp[1]); tv_ed_toque = false }
        else if (IS_WEB && (tv_rx != _antes_x || tv_ry != _antes_y)) tv_toque_ed(1, _pp[0], _pp[1])   // web: mover el ratón
    }
    else if (_tv_modo != 0)
    {
        tv_leer()   // la cola de los menús no se usa aquí
        tv_tecla(_tv_b, tv_bits_antes, 1, global.arriba)
        tv_tecla(_tv_b, tv_bits_antes, 2, global.abajo)
        tv_tecla(_tv_b, tv_bits_antes, 4, global.izquierda)
        tv_tecla(_tv_b, tv_bits_antes, 8, global.derecha)
        if (_tv_modo == 1) tv_tecla(_tv_b, tv_bits_antes, 16, global.saltar)
        else
        {
            // Touch here: central corto = tocar la pantalla (entrar); mantenido un segundo = saltar
            if ((_tv_b & 16) && !(tv_bits_antes & 16)) tv_central_t = current_time
            if ((_tv_b & 16) && !tv_central_salto && tv_central_t >= 0 && current_time - tv_central_t >= TV_MANTENER) { tv_central_salto = true; keyboard_key_press(global.saltar) }
            if (!(_tv_b & 16) && (tv_bits_antes & 16))
            {
                if (tv_central_salto) keyboard_key_release(global.saltar)
                else { tv_sel = instance_find(obj_title_oprime, 0); tv_sel_r = undefined; tv_pulsar() }   // tocar «Press Here»
                tv_central_salto = false; tv_central_t = -1
            }
        }
        // atrás: mantenido medio segundo = B (correr / lanzar); suelto antes = pausa (en niveles) o volver a editar
        if ((_tv_b & 32) && !(tv_bits_antes & 32)) tv_atras_t = current_time
        if ((_tv_b & 32) && !tv_atras_b && tv_atras_t >= 0 && (current_time - tv_atras_t >= TV_MANTENER || _tv_modo == 2)) { tv_atras_b = true; keyboard_key_press(global.lanzar_agarrar) }   // en Press Here atrás no hace nada más: B al momento
        if (!(_tv_b & 32) && (tv_bits_antes & 32))
        {
            if (tv_atras_b) keyboard_key_release(global.lanzar_agarrar)
            else if (_tv_modo == 1 && room == rm_editor) tv_boton_play()   // probando en el editor: volver a editar
            else if (_tv_modo == 1) { keyboard_key_press(vk_return); tv_pausa_soltar = true }
            tv_atras_b = false; tv_atras_t = -1
        }
    }
    else
    {
        // web: atrás en los menús = Escape (volver)
        if (IS_WEB && (_tv_b & 32) && !(tv_bits_antes & 32)) { keyboard_key_press(vk_escape); tv_esc_soltar = true }
        var _q = tv_leer()
        for (var _i = 1; _i <= string_length(_q); _i++)
        {
            var _ch = string_char_at(_q, _i)
            if (_ch == "U") tv_mover(0, -1)
            else if (_ch == "D") tv_mover(0, 1)
            else if (_ch == "L") tv_mover(-1, 0)
            else if (_ch == "R") tv_mover(1, 0)
            else if (_ch == "C") tv_pulsar()
        }
        // mando de consola conectado: la cruceta y A también van de botón en botón
        for (var _gp = 0; _gp < 12; _gp++)
        {
            if (!gamepad_is_connected(_gp)) continue
            if (gamepad_button_check_pressed(_gp, gp_padu)) tv_mover(0, -1)
            if (gamepad_button_check_pressed(_gp, gp_padd)) tv_mover(0, 1)
            if (gamepad_button_check_pressed(_gp, gp_padl)) tv_mover(-1, 0)
            if (gamepad_button_check_pressed(_gp, gp_padr)) tv_mover(1, 0)
            if (gamepad_button_check_pressed(_gp, gp_face1)) tv_pulsar()
        }
    }
    // el botón elegido se ve como con el ratón encima (su propio efecto)
    var _tvh = (_tv_modo == 0 && tv_usado && instance_exists(tv_sel)) ? tv_sel : noone
    if (_tvh != tv_hover)
    {
        if (instance_exists(tv_hover)) with (tv_hover) event_perform(ev_mouse, ev_mouse_leave)
        if (instance_exists(_tvh)) with (_tvh) event_perform(ev_mouse, ev_mouse_enter)
        tv_hover = _tvh
    }
    tv_bits_antes = _tv_b
}
if (global.ajustes_abrir && room == rm_course_world && instance_exists(obj_cursor))
{
    global.ajustes_abrir = false
    instance_create(camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), obj_settings_panel)
}
if (room == rm_credito) vista_anclar(obj_ccred, 1, -1)
if (room == rm_guardabot)   // solo el botón amarillo y la barrita van a la esquina; lo demás se queda junto a la máquina
{
    vista_anclar(obj_menu_editor_ext, 1, 0)
    vista_anclar(obj_scrollbar2, 1, 0)
}
if (instance_exists(obj_panel_expand))   // rueda de objetos: los botones, pegados arriba, y la X, a la esquina
{
    var _ry = camera_get_view_y(view_get_camera(0)) - global.vdy, _rx = camera_get_view_x(view_get_camera(0))
    with (obj_header) y = _ry + 13
    with (obj_btn_header_parent) y = _ry + 13
    with (obj_button_close) { x = _rx + 350 + global.vdx; y = _ry + 17 }
}
if (room == rm_aniversario)
{
    vista_anclar(obj_menu_editor_ext, 1, -1)
    vista_anclar(obj_button_back, -1, 1)
}
if (room == rm_intro)
{
    vista_anclar(obj_btn_social, 1, 1)
    vista_anclar(obj_version, -1, 1)
    // Con el HD, la llave de Ajustes va en la fila de abajo con las redes, como en la 5.0.0
    var _fila = (global.hd == 1)
    with (obj_settings_button)
    {
        if (!variable_instance_exists(id, "base_x")) { base_x = x; base_y = y; arr_x = x; arr_y = y }
        if (titulo == 1) { base_x = _fila ? 242 : arr_x; base_y = _fila ? 185 : arr_y }
    }
    vista_anclar(obj_settings_button, 1, _fila ? 1 : -1)
}
if IS_WEB
{
    grafica_paso()
    if (global.volver_a != "" && room != rm_editor)
    {
        var _va = global.volver_a
        global.volver_a = ""
        alarm[4] = -1   // sin la intro
        grafica_volver(_va)
    }
    // Web dentro de la APK: directo al multijugador en red, sin esperar a la advertencia
    if (global.apk_red_ir && room != rm_course_world)
    {
        global.apk_red_ir = false
        alarm[4] = -1   // sin la intro (la alarma de la pantalla de advertencia)
        room_goto(rm_course_world)
    }
    if (global.apk_red)
    {
        var _vis = web_apk_visible()
        if (_vis != global.apk_red_visible)
        {
            global.apk_red_visible = _vis
            audio_master_gain(_vis ? 1 : 0)   // escondida, callada
            if (_vis)
            {
                // al enseñarse: la sesión de ahora (puede haber iniciado sesión después de abrir la app)
                var _apk = web_apk_datos()
                if (_apk != "" && _apk != global.apk_red_datos) apk_red_aplicar(_apk)
            }
        }
        // Fuera del multijugador en red (atrás, el menú principal...): se vuelve a la versión nativa
        // y la web se queda lista otra vez en el multijugador en red
        if (_vis && !global.apk_red_ir)
        {
            var _fuera = (room == rm_title || room == rm_intro)
            if (room == rm_course_world && instance_exists(obj_online_mundo) && is_undefined(obj_online_mundo.fundido_pend)
                && string_copy(obj_online_mundo.pantalla, 1, 3) != "red")
            {
                _fuera = true
                obj_online_mundo.pantalla = "red"
            }
            if (_fuera)
            {
                web_apk_cerrar()
                if (room != rm_course_world) global.apk_red_ir = true
            }
        }
    }
    mp_procesar()
    ed_paso()
    web_fit_window()
    suave_resolucion()
    vista_recolocar()
    // Si cambia el tamaño de la página (girar el móvil...), se vuelven a colocar los botones táctiles
    vk_recolocar()
}
else
{
    mp_procesar()   // multijugador en red (el servidor es el mismo que en la web)
    ed_paso()
    if (os_type == os_android) apk_pantalla_paso()
    suave_resolucion()
    vista_recolocar()
    vk_recolocar()
}
// Los botones táctiles solo se ven mientras se juega (como en la APK): fuera de un nivel, editando,
// en el menú de pausa o con los controles táctiles desactivados se quitan
if (modo_android == 1 && (vk_movimientos == 1 || vk_saltos == 1))
{
    // Ojo: al coger un power-up o al morir el juego desactiva todas las instancias (también
    // obj_levelmanager) durante la animación; eso no es dejar de jugar, así que no se quitan
    var _jugando = (global.controles_tactiles == 1
        && (!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0)
        && (room == rm_title || room == rm_editor || room == rm_guardabot_play) && !instance_exists(obj_menu_pausa))
    if (!_jugando)
    {
        event_user(4)
        event_user(5)
    }
}
// En la pantalla de inicio se puede mover a Mario: si al llegar no se pusieron los botones, se ponen
else if (modo_android == 1 && global.controles_tactiles == 1 && room == rm_title && instance_exists(obj_mario)
    && instance_exists(obj_levelmanager) && obj_levelmanager.editor == 0 && !instance_exists(obj_menu_pausa))
{
    event_user(2)
    event_user(3)
}
if (global.pp == 0)
{
	if (global.controller == 1 && !global.mj_sala && (!global.mj_activo || instance_exists(obj_menu_pausa))){
    for (var gp_count = 0; gp_count < 5; gp_count += 1)
    {
        if gamepad_is_connected(gp_count)
        {
            if (gp_stick[gp_count][0] == 0 && gamepad_axis_value(gp_count, gp_axislv) <= -0.5)
            {
                gp_stick[gp_count][0] = 1
                keyboard_key_press(global.arriba)
            }
            else if (gp_stick[gp_count][0] == 1 && gamepad_axis_value(gp_count, gp_axislv) > -0.5)
            {
                gp_stick[gp_count][0] = 0
                keyboard_key_release(global.arriba)
            }
            if (gp_stick[gp_count][1] == 0 && gamepad_axis_value(gp_count, gp_axislv) >= 0.5)
            {
                gp_stick[gp_count][1] = 1
                keyboard_key_press(global.abajo)
            }
            else if (gp_stick[gp_count][1] == 1 && gamepad_axis_value(gp_count, gp_axislv) < 0.5)
            {
                gp_stick[gp_count][1] = 0
                keyboard_key_release(global.abajo)
            }
            if (gp_stick[gp_count][2] == 0 && gamepad_axis_value(gp_count, gp_axislh) <= -0.5)
            {
                gp_stick[gp_count][2] = 1
                keyboard_key_press(global.izquierda)
            }
            else if (gp_stick[gp_count][2] == 1 && gamepad_axis_value(gp_count, gp_axislh) > -0.5)
            {
                gp_stick[gp_count][2] = 0
                keyboard_key_release(global.izquierda)
            }
            if (gp_stick[gp_count][3] == 0 && gamepad_axis_value(gp_count, gp_axislh) >= 0.5)
            {
                gp_stick[gp_count][3] = 1
                keyboard_key_press(global.derecha)
            }
            else if (gp_stick[gp_count][3] == 1 && gamepad_axis_value(gp_count, gp_axislh) < 0.5)
            {
                gp_stick[gp_count][3] = 0
                keyboard_key_release(global.derecha)
            }
            if gamepad_button_check(gp_count, gp_padu)
                keyboard_key_press(global.arriba)
            else if gamepad_button_check_released(gp_count, gp_padu)
                keyboard_key_release(global.arriba)
            if gamepad_button_check(gp_count, gp_padd)
                keyboard_key_press(global.abajo)
            else if gamepad_button_check_released(gp_count, gp_padd)
                keyboard_key_release(global.abajo)
            if gamepad_button_check(gp_count, gp_padl)
                keyboard_key_press(global.izquierda)
            else if gamepad_button_check_released(gp_count, gp_padl)
                keyboard_key_release(global.izquierda)
            if gamepad_button_check(gp_count, gp_shoulderl)
                keyboard_key_press(global.saltar_spin)
            else if gamepad_button_check_released(gp_count, gp_shoulderl)
                keyboard_key_release(global.saltar_spin)
            if gamepad_button_check(gp_count, gp_shoulderlb)
                keyboard_key_press(global.saltar_spin)
            else if gamepad_button_check_released(gp_count, gp_shoulderlb)
                keyboard_key_release(global.saltar_spin)
            if gamepad_button_check(gp_count, gp_padr)
                keyboard_key_press(global.derecha)
            else if gamepad_button_check_released(gp_count, gp_padr)
                keyboard_key_release(global.derecha)
            if gamepad_button_check(gp_count, gp_shoulderr)
                keyboard_key_press(global.saltar_spin)
            else if gamepad_button_check_released(gp_count, gp_shoulderr)
                keyboard_key_release(global.saltar_spin)
            if gamepad_button_check(gp_count, gp_shoulderrb)
                keyboard_key_press(global.saltar_spin)
            else if gamepad_button_check_released(gp_count, gp_shoulderrb)
                keyboard_key_release(global.saltar_spin)
            if (gp_count == 4)
            {
                if gamepad_button_check_pressed(gp_count, gp_face1)
                    keyboard_key_press(global.lanzar_agarrar)
                else if gamepad_button_check_released(gp_count, gp_face1)
                    keyboard_key_release(global.lanzar_agarrar)
                if gamepad_button_check_pressed(gp_count, gp_face4)
                    keyboard_key_press(global.lanzar_agarrar)
                else if gamepad_button_check_released(gp_count, gp_face4)
                    keyboard_key_release(global.lanzar_agarrar)
                if gamepad_button_check_pressed(gp_count, gp_select)
                    keyboard_key_press(vk_space)
                else if gamepad_button_check_released(gp_count, gp_select)
                    keyboard_key_release(vk_space)
                if gamepad_button_check_pressed(gp_count, gp_face2)
                    keyboard_key_press(global.saltar)
                else if gamepad_button_check_released(gp_count, gp_face2)
                    keyboard_key_release(global.saltar)
                if gamepad_button_check_pressed(gp_count, gp_start)
                    keyboard_key_press(vk_return)
                else if gamepad_button_check_released(gp_count, gp_start)
                    keyboard_key_release(vk_return)
                if gamepad_button_check_pressed(gp_count, gp_face3)
                    keyboard_key_press(global.saltar)
                else if gamepad_button_check_released(gp_count, gp_face3)
                    keyboard_key_release(global.saltar)
            }
            else
            {
                if gamepad_button_check_pressed(gp_count, gp_face3)
                    keyboard_key_press(global.lanzar_agarrar)
                else if gamepad_button_check_released(gp_count, gp_face3)
                    keyboard_key_release(global.lanzar_agarrar)
                if gamepad_button_check_pressed(gp_count, gp_face4)
                    keyboard_key_press(global.lanzar_agarrar)
                else if gamepad_button_check_released(gp_count, gp_face4)
                    keyboard_key_release(global.lanzar_agarrar)
                if gamepad_button_check_pressed(gp_count, gp_select)
                    keyboard_key_press(vk_space)
                else if gamepad_button_check_released(gp_count, gp_select)
                    keyboard_key_release(vk_space)
                if gamepad_button_check_pressed(gp_count, gp_face2)
                    keyboard_key_press(global.saltar)
                else if gamepad_button_check_released(gp_count, gp_face2)
                    keyboard_key_release(global.saltar)
                if gamepad_button_check_pressed(gp_count, gp_start)
                    keyboard_key_press(vk_return)
                else if gamepad_button_check_released(gp_count, gp_start)
                    keyboard_key_release(vk_return)
                if gamepad_button_check_pressed(gp_count, gp_face1)
                    keyboard_key_press(global.saltar)
                else if gamepad_button_check_released(gp_count, gp_face1)
                    keyboard_key_release(global.saltar)
            }
        }
    }
}
}
// El giro de Boom Boom (bucle) se quedaba sonando si Boom Boom se desactivaba fuera de pantalla,
// se transformaba o se cambiaba de sala sin pasar por su Destroy: solo suena si hay alguno girando
if (snd3dw_playing(snd_boomboom_ruleta) && !audio_is_paused(snd_boomboom_ruleta))
{
    var _gira = false
    with (obj_NSMBU_boomboom) if (sprite_index == spr_NSMBU_boomboom_fly) _gira = true
    with (obj_NSMBU_boomboom_b) if (sprite_index == spr_NSMBU_boomboom_fly_b) _gira = true
    if (!_gira)
        snd3dw_stop(snd_boomboom_ruleta)
}

// Texturas personalizadas (como en la 3.5.1): se aplican las que estén guardadas o recién cargadas
if (IS_WEB)
{
    scr_texturas_aplicar()
    pj_tex_paso()   // tu personaje importado (pantalla Maker)
    var _te = web_texturas_estado()
    if (_te == "\u0001")
    {
    }
    else if (_te == "error")
        scr_toast(1, tr("No se pudieron leer las texturas", "Couldn't read the textures", "Não foi possível ler as texturas", "Impossibile leggere le texture", "无法读取材质"))
    else if (string_copy(_te, 1, 3) == "ok ")
    {
        var _tn = real(string_delete(_te, 1, 3))
        if (_tn == 0)
            scr_toast(1, tr("No hay texturas en esos archivos (spr_nombre_StripN.png)", "No textures in those files (spr_name_StripN.png)", "Não há texturas nesses arquivos (spr_nome_StripN.png)", "Nessuna texture in quei file (spr_nome_StripN.png)", "这些文件中没有材质 (spr_名称_StripN.png)"))
        else
            scr_toast(0, tr("¡Texturas cargadas! (" + string(_tn) + ")", "Textures loaded! (" + string(_tn) + ")", "Texturas carregadas! (" + string(_tn) + ")", "Texture caricate! (" + string(_tn) + ")", "材质已加载！(" + string(_tn) + ")"))
    }
}

// "Sigo conectado": con sesión iniciada, cada minuto se avisa al servidor de en qué menú estás (el panel
// /admin lo muestra) y el servidor devuelve los mensajes de los administradores (Other_62)
if (online_logged_in() && aj_api_externo() == "" && get_timer() / 1000 - online_ping_t >= 60000)
{
    online_ping_t = get_timer() / 1000
    online_ping_id = online_request("POST", "/api/me/ping", { menu: online_menu() })
}
yoshi_ritmo_paso()   // su percusión en la música (scr_ajustes2)
hist_cuenta_paso()   // la partida del Modo Historia (scr_historia)
pj_cuenta_paso()   // tu personaje, igual en todos los dispositivos (scr_web)
