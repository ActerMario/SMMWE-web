if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (rueda_moviendo()) exit   // hasta que no acaba de girar, no se le puede dar otra vez
if visible == 1
{
obj_panel_expand.value = 10
obj_header.page = 9
with obj_btn_header_parent{ alarm[0] = 1}
with (obj_panel_circle)
	instance_destroy()
with (instance_create((camera_get_view_x(view_get_camera(0)) + 192), (camera_get_view_y(view_get_camera(0)) + 125), obj_panel_circle))
	{
		event_user(9)
        ready = 1
	}
snd3dw_stop(snd_palette_page2)
snd3dw_play(snd_palette_page2, 0, false)
}