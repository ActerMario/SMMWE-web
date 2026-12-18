// Sombras de todo lo del nivel (obj_sombras, por detrás del terreno), jugando y en el editor
if (!instance_exists(obj_sombras))
    instance_create_depth(0, 0, 320, obj_sombras)
if (editor == 0)
{
    if (global.apariencia == 3)
        event_user(10)
    else
        event_user(9)
}

