// Encima de un raíl no se pone suelo (scr_rieles)
if ((global.select_resource == obj_ground || global.select_resource == obj_slopes) && riel_hay(riel_mapa(false), floor(mouse_x / 16), floor(mouse_y / 16))) exit
if (instance_exists(obj_levelmanager) && global.resource_create == 1 && mouse_y < (room_height - 2) && mouse_y > 0 && mouse_x > 0 && mouse_x < (room_width - 2) && (!instance_exists(obj_edit_menu)))
{
    snd3dw_stop(snd_mario_add)
    snd3dw_play(snd_mario_add, 0, false)
    if (global.select_resource == obj_ground)
    {
        with (instance_create((floor((mouse_x / 16)) * 16), (floor((mouse_y / 16)) * 16), obj_ground))
        {
            instance_create(x, y, obj_tile_trigger)
            event_user(8)
        }
    } 
	else if (global.select_resource == obj_slopes)
    {
        // Rampas: suelo marcado como de rampas; puesto en escalera se vuelve rampa (scr_auto_tile_slope)
        with (instance_create((floor((mouse_x / 16)) * 16), (floor((mouse_y / 16)) * 16), obj_ground))
        {
            rampa = 1
            instance_create(x, y, obj_tile_trigger)
            event_user(8)
        }
    }
    else
    {
        var _puesto = instance_create((floor((mouse_x / 16)) * 16), (floor((mouse_y / 16)) * 16), global.select_resource)
        with (_puesto)
            if (!puesto_anima(1)) expand3 = 1
        pegado_poner(_puesto)
        zona_pedir_puesta(_puesto)   // la tubería que pide el botón de la otra zona (scr_zonas)
    }
}