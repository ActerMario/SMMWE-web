if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (active == 0 && disabled == 0)
{
    event_user(0)
    active = 1
    if (instance_exists(obj_panel_circle))   // en móvil el panel puede haberse cerrado ya
        obj_panel_circle.image_selected = image_index
}

