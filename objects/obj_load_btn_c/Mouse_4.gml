if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (canpress == 1)
{
    snd3dw_play(snd_item_select, 0, false)
    with (obj_alert_load)
        instance_destroy()
}

