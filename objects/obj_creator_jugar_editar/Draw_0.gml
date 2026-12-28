var _r1 = rot1, _r2 = rot2
if (global.hd)   // se abre, golpea y se queda un poco levantada y girada por el golpe
{
    var _gt = current_time - golpe_t
    _r1 = 0
    _r2 = 0
    if (_gt < 700)
    {
        _r1 = curva(_gt, [0, 0, 33, 15, 67, 21, 110, 22, 140, 18, 175, 9, 205, 0, 240, 4, 275, 8, 320, 11])
        _r2 = curva(_gt, [0, 0, 33, -5, 67, -7, 110, -7, 140, -5, 175, -2, 205, 0, 240, -1, 275, -2.5, 320, -4])
    }
}
if instance_exists(obj_cursor)
{
    draw_sprite_ext(spr_creator_part, 0, ((camera_get_view_x(view_get_camera(0)) + 4) - obj_cursor.anim_creator - global.vdx), (camera_get_view_y(view_get_camera(0)) + 186 + global.vdy), 1, 1, _r1, c_white, image_alpha)
    draw_sprite_ext(sprite_index, image_index, ((camera_get_view_x(view_get_camera(0)) + 4) - obj_cursor.anim_creator - global.vdx), (camera_get_view_y(view_get_camera(0)) + 186 + global.vdy), 1, 1, _r2, c_white, image_alpha)
}
if (effect_hover == 1){
	anim2 += 0.3
	scr_anim_hover2(((camera_get_view_x(view_get_camera(0)) + 4) - obj_cursor.anim_creator - global.vdx), (camera_get_view_y(view_get_camera(0)) + 186 + global.vdy), anim2, 2)
}