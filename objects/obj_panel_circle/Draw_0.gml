if (rueda_moviendo())
{
    rueda_anima(false, obj_panel_expand.rt, obj_panel_expand.rde, obj_panel_expand.ra, obj_panel_expand.rdir, camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)))
    exit
}
// Abriéndose: ya con sus objetos y el color de su página
if (can_anim == 1 && array_length(obj_panel_expand.paginas) > 0)
{
    rueda_pinta(false, obj_panel_expand.value - 1, x, y, anim, 1, 1, 1)
    exit
}
draw_self()
if (ready == 1)
    draw_sprite(sprite_selected, image_selected, (camera_get_view_x(view_get_camera(0)) + 181), (camera_get_view_y(view_get_camera(0)) + 107))

