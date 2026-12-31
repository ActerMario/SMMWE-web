if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (press == 1)
{
    if (instance_exists(obj_condiciones) && !cond_acepta()) exit   // (scr_condiciones)
    snd3dw_stop(snd_panel_close)
    snd3dw_play(snd_panel_close, 0, false)
    if instance_exists(obj_time)
    {
        with (obj_time)
            event_user(0)
    }
    else if instance_exists(obj_autoavance)
    {
        with (obj_autoavance)
            event_user(0)
    }
    else if instance_exists(obj_condiciones)
    {
        global.condiciones = 1
        with (obj_condiciones)
            event_user(0)
    }
}


