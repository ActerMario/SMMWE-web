if (menu_tapa(depth)) exit   // hay un menú abierto delante
if instance_exists(obj_rename_control)
{
    with (obj_rename_control)
        instance_destroy()
}

