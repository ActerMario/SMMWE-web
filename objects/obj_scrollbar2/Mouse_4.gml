if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (active == 0 && instance_number(obj_gb_button) > 6 && (!instance_exists(obj_gb_level)))
    active = 1

