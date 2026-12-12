if (menu_tapa(depth)) exit   // hay un menú abierto delante
// En web el tamaño lo decide el navegador: los botones de Pantalla no hacen nada
if (!IS_WEB && disabled == 0 && (os_type != os_android) && active != 2)
{
    snd3dw_stop(snd_aceptar)
    snd3dw_play(snd_aceptar, 0, false)
    with (obj_window_select)
    {
        if (active == 1)
            active = 0
    }
    active = 1
    with (obj_persistent)
    {
        global.w_scale = (other.value + 1)
        filter = (other.value + 1)
        event_user(1)
    }
}

