if (menu_tapa(depth)) exit   // hay un menú abierto delante
if instance_exists(obj_terminos)
    exit
with (obj_iname_control2)
{
    if (req == -1)
        event_user(0)
}
