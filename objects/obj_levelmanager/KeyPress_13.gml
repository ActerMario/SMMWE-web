// En red la pausa pararía solo este navegador: en vez de eso, aviso para salir de la partida
if (global.mp_red)
{
    if (global.mp_salir_t > current_time) mp_salir_partida()
    else global.mp_salir_t = current_time + 4000
    exit
}
if (canpause == 1 && (!instance_exists(obj_player_goal_parent)))
{
    if (room != rm_editor && room != rm_title)
    {
		if global.dsm = 1{
		if !instance_exists(obj_deadmario)
        instance_create((camera_get_view_x(view_get_camera(0)) + 239), camera_get_view_y(view_get_camera(0)), obj_menu_pausa)
		}
		else if global.dsm = 0
			instance_create((camera_get_view_x(view_get_camera(0)) + 239), camera_get_view_y(view_get_camera(0)), obj_menu_pausa)
        if (obj_persistent.modo_android == 1 && global.controles_tactiles == 1)
        {
            with (obj_persistent)
            {
                event_user(4)
                event_user(5)
            }
        }
    }
}

