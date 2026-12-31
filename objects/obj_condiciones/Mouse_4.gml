if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (image_speed == 0 && image_index == 3 && mouse_x > ((camera_get_view_x(view_get_camera(0)) - global.vdx) + 326) && mouse_x < ((camera_get_view_x(view_get_camera(0)) - global.vdx) + 337) && mouse_y > ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 40) && mouse_y < ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 50))
{
    snd3dw_play(snd_panel_close, 0, false)
    event_user(0)
}
else if (image_speed == 0 && can_draw == 1)
    cond_clic()   // (scr_condiciones)

