if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (image_speed == 0 && image_index == 4 && mouse_x > ((camera_get_view_x(view_get_camera(0)) - global.vdx) + 201) && mouse_x < ((camera_get_view_x(view_get_camera(0)) - global.vdx) + 212) && mouse_y > ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 40) && mouse_y < ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 50))
{
    snd3dw_play(snd_panel_close, 0, false)
    event_user(0)
}


