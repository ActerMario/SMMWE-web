if (menu_tapa(depth)) exit   // hay un menú abierto delante
// FULL se suma a la opción elegida: entra y sale de la pantalla completa
if (value == 4)
{
    if (IS_WEB && active != 2)
    {
        snd3dw_stop(snd_aceptar)
        snd3dw_play(snd_aceptar, 0, false)
        web_full_cambiar()
    }
    exit
}
// En web: 16:9, 4:3, estirada y completa sin estirar (web_fit_window)
if (disabled == 0 && active != 2)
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
        if IS_WEB
            web_fit_window()
        else if (os_type != os_android)   // (en la APK, apk_pantalla_paso)
        {
            filter = (other.value + 1)
            event_user(1)
        }
    }
}

