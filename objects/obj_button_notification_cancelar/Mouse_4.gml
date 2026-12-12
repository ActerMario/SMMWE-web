if (menu_tapa(depth)) exit   // hay un menú abierto delante
if ((!instance_exists(obj_toast)) && (!instance_exists(obj_load_image)))
{
    if instance_exists(obj_window_alert)
    {
        snd3dw_play(snd_item_select, 0, false)
        with (obj_window_alert)
            instance_destroy()
        with (obj_persistent)
            alarm[8] = 2
    }
}
