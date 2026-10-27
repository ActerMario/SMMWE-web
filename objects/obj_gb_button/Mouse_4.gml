if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (texto != "" && press == 0)
{
    audio_play_sound(snd_aceptar, 0, false)
    if (global.press_load == 1)
    {
        global.last_level = texto
        global.press_load = 0
        room_goto(rm_editor)
    }
    else
    {
        global.levelguardabot = texto
        // Bloquea todos los niveles de la lista (obj_gb_button.press solo cambiaba el primero en HTML5
        // y el clic en la X de la ficha abría el nivel que hay debajo)
        with (obj_gb_button)
            press = 1
        instance_create(camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), obj_gb_level)
    }
}

