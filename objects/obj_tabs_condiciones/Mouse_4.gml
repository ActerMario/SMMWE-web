if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (disabled == 0)
{
    if (index == 3)
    {
        global.condiciones = 0
        with (obj_condiciones)
            event_user(0)
    }
    else
    {
        var _p = index
        with (obj_condiciones) if (can_draw == 1) cond_pestana(_p)   // (scr_condiciones)
    }
}

