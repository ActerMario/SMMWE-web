estilo_3dw_sync()   // sprites de 3D World si toca
glitch_sync()   // sprites del tema glitch si toca
if (!global.e3dw_activo) { global.rel_a = 0; global.rel_juego = false }   // sin relieve fuera de 3D World
if (global.e3dw_activo && !instance_exists(obj_relieve_3dw)) instance_create_depth(0, 0, 250, obj_relieve_3dw)   // relieve del suelo
luigi_nsmbu_sync()   // sprites de Luigi en NSMBU/3D World si toca
luigi_gato_sync()   // Luigi gato en 3D World si toca
if IS_WEB
{
    // Web dentro de la APK: después del logo, directo al multijugador en red
    if (global.apk_red_ir && room != rm_logo && room != rm_course_world)
    {
        global.apk_red_ir = false
        room_goto(rm_course_world)
    }
    mp_procesar()
    ed_paso()
    web_fit_window()
    // Si cambia el tamaño de la página (girar el móvil...), se vuelven a colocar los botones táctiles
    if (modo_android == 1 && vk_ancho != window_get_width() && (vk_movimientos == 1 || vk_saltos == 1))
    {
        var _mov = vk_movimientos, _sal = vk_saltos
        if (_mov == 1) { event_user(4); event_user(2) }
        if (_sal == 1) { event_user(5); event_user(3) }
    }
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

// "Sigo conectado": con sesión iniciada, cada 15 s se avisa al servidor de en qué menú estás (el panel
// /admin lo muestra) y el servidor devuelve los mensajes de los administradores (Other_62)
if (online_logged_in() && aj_api_externo() == "" && get_timer() / 1000 - online_ping_t >= 15000)
{
    online_ping_t = get_timer() / 1000
    online_ping_id = online_request("POST", "/api/me/ping", { menu: online_menu() })
}
