if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (instance_exists(obj_editormanager) && obj_editormanager.zoom == 2)
{
    obj_editormanager.zoom = 3
    instance_destroy()
}

