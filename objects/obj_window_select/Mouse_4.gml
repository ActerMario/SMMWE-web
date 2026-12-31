if (menu_tapa(depth)) exit   // hay un menú abierto delante
// PC, página 1: los tamaños de la ventana (con la pantalla estirada o completa se cambia con el ratón, como cualquier ventana)
if (tamano)
{
    if (active == 2) exit
    snd3dw_stop(snd_aceptar)
    snd3dw_play(snd_aceptar, 0, false)
    if (value == 4) obj_persistent.fullscreen = !obj_persistent.fullscreen
    else { obj_persistent.filter = value + 1; obj_persistent.fullscreen = 0 }
    exit
}
// FULL se suma a la opción elegida: entra y sale de la pantalla completa
if (value == 4)
{
    if (!IS_WEB && os_type == os_windows)
    {
        snd3dw_stop(snd_aceptar)
        snd3dw_play(snd_aceptar, 0, false)
        obj_persistent.fullscreen = !obj_persistent.fullscreen
    }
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
        // (en la APK, apk_pantalla_paso; en PC, pc_ventana_paso)
    }
}

