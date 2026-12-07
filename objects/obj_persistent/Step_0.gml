if IS_WEB
{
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
	if global.controller == 1{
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
if (audio_is_playing(snd_boomboom_ruleta) && !audio_is_paused(snd_boomboom_ruleta))
{
    var _gira = false
    with (obj_NSMBU_boomboom) if (sprite_index == spr_NSMBU_boomboom_fly) _gira = true
    with (obj_NSMBU_boomboom_b) if (sprite_index == spr_NSMBU_boomboom_fly_b) _gira = true
    if (!_gira)
        audio_stop_sound(snd_boomboom_ruleta)
}
