if (rueda_moviendo())
{
    rueda_anima(false, obj_panel_expand.rt, obj_panel_expand.rde, obj_panel_expand.ra, obj_panel_expand.rdir, camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)))
    exit
}
draw_self()
if (ready == 1)
    draw_sprite(sprite_selected, image_selected, (camera_get_view_x(view_get_camera(0)) + 181), (camera_get_view_y(view_get_camera(0)) + 107))

