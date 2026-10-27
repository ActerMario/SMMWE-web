if (menu_tapa(depth)) exit   // hay un menú abierto delante
if instance_exists(obj_terminos)
    exit
if instance_exists(obj_iname_control)
{
    with (obj_iname_control)
        instance_destroy()
}

