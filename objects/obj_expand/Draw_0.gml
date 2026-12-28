var _e = 1
if (global.hd) _e = 1 + 0.2 * sin(salto_g * pi / 2)   // un solo saltito, y se queda grande mientras se aprieta
var _dx = (sprite_get_width(sprite_index) / 2 - sprite_get_xoffset(sprite_index)) * (1 - _e), _dy = (sprite_get_height(sprite_index) / 2 - sprite_get_yoffset(sprite_index)) * (1 - _e)
draw_sprite_ext(sprite_index, image_index, (camera_get_view_x(view_get_camera(0)) + 356 + global.vdx) + _dx, ((camera_get_view_y(view_get_camera(0))) - obj_cursor.anim_top - global.vdy) + _dy, _e, _e, 0, c_white, 1)
if (effect_hover == 1)
{
    anim += 0.3
    scr_anim_hover((camera_get_view_x(view_get_camera(0)) + 356 + global.vdx), ((camera_get_view_y(view_get_camera(0)) + 2.5) - obj_cursor.anim_top - global.vdy), anim, 2)
}

