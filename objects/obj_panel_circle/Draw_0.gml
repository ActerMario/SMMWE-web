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
{
    // la carta del medio y su cajita, un poco más abajo, con el nombre encima (como en SMM2)
    var _nom = "", _img = image_selected
    with (obj_card_circle) if (floor(image_index) == floor(_img)) { _nom = rueda_nombre(obj); break }
    var _vx = camera_get_view_x(view_get_camera(0)), _vy = camera_get_view_y(view_get_camera(0))
    if (_nom != "") rueda_caja(spr_panel_circle_centro, image_index, x, y, 1)
    draw_sprite(sprite_selected, image_selected, _vx + 181, _vy + ((_nom == "") ? 107 : 112))
    nombre_medio = _nom   // lo pinta el cursor, por encima de los quesitos
}

