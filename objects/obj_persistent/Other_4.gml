web_fix_background_layers()
// Multijugador: si el controlador se perdió al cambiar de sala (la pausa o el fundido lo desactivan),
// se acaba aquí; si no, el modo multijugador se quedaría puesto fuera del nivel
if (global.mj_activo && room != rm_guardabot_play && !instance_exists(obj_mj_control))
{
    if (global.mp_red) mp_fin_nivel()
    mj_terminar()
}
// Online: crear la pantalla de niveles mundiales y volver a ella al acabar un nivel descargado
if (room == rm_course_world)
{
    if (!instance_exists(obj_online_mundo))
        instance_create_depth(0, 0, 1000, obj_online_mundo)
    if (!instance_exists(obj_cursor))
        instance_create(0, 0, obj_cursor)
    // Al venir desde un botón del menú el cursor se queda en "menú activo" y el botón de cerrar no responde
    obj_cursor.active_menu = 0
}
else if (room == rm_guardabot && global.online_return == 1)
{
    global.online_return = 0
    room_goto(rm_course_world)
}
view_set_visible(0, true)
view_enabled = true
view_set_wport(0, (global.gw * 2))
view_set_hport(0, (global.gh * 2))
camera_set_view_size(view_get_camera(0),  global.gh, camera_get_view_height(view_get_camera(0)))
camera_set_view_size(view_get_camera(0),  global.gw, camera_get_view_width(view_get_camera(0)))
camera_set_view_border(view_get_camera(0), (global.gh / 2), camera_get_view_border_y(view_get_camera(0)))
camera_set_view_border(view_get_camera(0), (global.gw / 2), camera_get_view_border_x(view_get_camera(0)))
if (room != rm_guardabot && room != rm_guardabot_play && room != rm_title)
{
    global.etiqueta1_temp = -1
    global.etiqueta2_temp = -1
}
if (room != rm_guardabot_play && room != rm_title)
{
    global.condiciones = 0
    global.condiciones_clear = 0
    global.condiciones_type = 0
    global.condiciones_object = 0
    global.condiciones_count = 0
}
if (room != rm_guardabot_play)
{
    global.map_consult = -4
    global.type_consult = -4
    global.pages_nm = 1
    global.tabvalue = 0
}
if (room == rm_logo)
    alarm[4] = 240
if (room != rm_guardabot_play)
{
    global.level_g = 0
    global.nm_play = 0
    global.level_id = ""
}
if room == rm_editor or room == rm_title or room == rm_guardabot  or room = rm_course_world or room == rm_credito 
{
	global.dsm = 0
	global.aniv_activo = 0
}
// Modo Historia: al salir de un encargo se vuelve a la obra, no al Guardabot
if (room == rm_guardabot && global.hist_activo) { room_goto(rm_course_world); exit }
if (room == rm_editor || room == rm_title) global.hist_activo = 0
if (room == rm_title) global.nm_vuelta = undefined   // (ver obj_online_mundo)
/*
if (room == rm_title)
	{
		np_update();
        np_setpresence("Menú Principal", (("¡Jugando SMM:WE " + global.ver) + "!"), "menu", "small_logo")
	}
    else if (room == rm_editor)
    {
		np_update();
        var texto = choose(("Construyendo una aventura - " + global.my1), ("Contruyendo un nivel - " + global.my1), ("Creando un nivel - " + global.my1), ("Creando una aventura - " + global.my1))
        np_setpresence("Editor de Niveles", texto, "makinglevel", "small_logo")
		
    }
    else if (room == rm_guardabot)
	{
		np_update();
        np_setpresence("Guardabot", "Revisando niveles", "guardabot_menu", "small_guardabot")
	}

	{
		np_update();
        np_setpresence("Niveles Mundiales", "Revisando niveles", "surfingstages", "small_globe")
	}
    else if (room == rm_guardabot_play)
    {
		np_update();
        if (global.nm_play != 0)
        {
            switch global.style_course
            {
                case 0:
                    var style = "start_smb1"
                    break
                case 1:
                    style = "start_smb3"
                    break
                case 2:
                    style = "start_smw"
                    break
                case 3:
                    style = "start_nsmbu"
                    break
            }

            np_setpresence("Niveles Mundiales", ("Jugando " + global.level_name), style, "small_globe")
        }
        else
        {
            var ntext = string_copy(global.levelguardabot, 1, (string_length(global.levelguardabot) - 4))
            np_setpresence("Guardabot", ("Jugando " + ntext), "guardabot_level", "small_guardabot")
        }
    }
*/
if (mode == 1)
    event_user(0)
