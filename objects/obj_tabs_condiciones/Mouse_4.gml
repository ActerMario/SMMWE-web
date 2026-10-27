if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (disabled == 0)
{
    if (index == 3)
    {
        global.condiciones = 0
        with (obj_condiciones)
            event_user(0)
    }
}

