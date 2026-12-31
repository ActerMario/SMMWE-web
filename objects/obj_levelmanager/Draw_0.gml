// Sombras de todo lo del nivel (obj_sombras, por detrás del terreno), jugando y en el editor
if (!instance_exists(obj_sombras))
    instance_create_depth(0, 0, 279, obj_sombras)
// El nivel del revés en el subterráneo de noche (scr_suave)
if (!instance_exists(obj_vuelta))
    instance_create_depth(0, 0, -13, obj_vuelta)
// Lo que se ve más allá del nivel en ventanas muy anchas o muy altas
if (!instance_exists(obj_relleno))
{
    instance_create_depth(0, 0, 9000, obj_relleno)
    instance_create_depth(0, 0, 0, obj_relleno)
}
if (editor == 0)
{
    camara_dormidos_dibujar()   // (scr_suave)
    if (vuelta_es()) exit   // el marcador lo dibuja obj_vuelta, después de darle la vuelta a todo
    if (global.apariencia == 3)
        event_user(10)
    else
        event_user(9)
}

