draw_sprite_ext(sprite_index, image_index, ((camera_get_view_x(view_get_camera(0)) + 6) - obj_cursor.anim_left - global.vdx), (camera_get_view_y(view_get_camera(0)) + 133 - global.vdy), 1, 1, 0, c_white, 1)
if (global.condiciones == 1)
{
    var _icx = camera_get_view_x(view_get_camera(0)) + 27 - obj_cursor.anim_left - global.vdx
    var _icy = camera_get_view_y(view_get_camera(0)) + 135 - global.vdy
    // (el dibujo trae un borde blanco: abierta, la carta es marrón y se veía el recuadro)
    if (global.condiciones_type != 0) { if (cond_vale(global.condiciones_object)) cond_pinta(global.condiciones_object, _icx + 2, _icy + 2, 14) }
    else if (active == 1) draw_sprite(spr_cond_hud, clamp(global.condiciones_count, 0, 3), _icx + 1.5, _icy + 2)
    else draw_sprite(spr_cond_iconspanel, clamp(global.condiciones_count, 0, 3), _icx, _icy)
}
if (effect_hover == 1)
{
    anim += 0.3
    scr_anim_hover(((camera_get_view_x(view_get_camera(0)) + 6) - obj_cursor.anim_left - global.vdx), (camera_get_view_y(view_get_camera(0)) + 133 - global.vdy), anim, 0)
}

