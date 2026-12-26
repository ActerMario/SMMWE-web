// La apariencia que tiene puesta el nivel, con el borde marrón de seleccionada
var _sel = active
if (apariencia == global.apariencia && es3dw == global.estilo_3dw) _sel = 1
draw_sprite(spr_cartels_bg, _sel, ((camera_get_view_x(view_get_camera(0)) - global.vdx) + x_pos), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + y_pos))
draw_sprite_ext(sprite_index, image_index, ((camera_get_view_x(view_get_camera(0)) - global.vdx) + x_pos), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + y_pos), 1, 1, 0, c_white, image_alpha)
if (active == 1)
{
    anim += 0.3
    scr_anim_hover(((camera_get_view_x(view_get_camera(0)) - global.vdx)) + x_pos, ((camera_get_view_y(view_get_camera(0)) - global.vdy)) + y_pos, anim, 0)
}


