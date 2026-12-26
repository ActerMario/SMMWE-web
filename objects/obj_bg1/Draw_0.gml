// El tema que tiene puesto el nivel, con el borde marrón de seleccionado
var _sel = active
if (bg_s == global.bg_level && (es_glitch_card == 1) == es_glitch()) _sel = 1
draw_sprite(spr_cards_entorno_bg, _sel, ((camera_get_view_x(view_get_camera(0)) - global.vdx) + x_pos), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + y_pos))
draw_sprite_ext(sprite_index, image_index, ((camera_get_view_x(view_get_camera(0)) - global.vdx) + x_pos), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + y_pos), 1, 1, 0, c_white, 1)
if (active == 1)
{
    anim += 0.3
    scr_anim_hover((((camera_get_view_x(view_get_camera(0)) - global.vdx) + x_pos) + 1), (((camera_get_view_y(view_get_camera(0)) - global.vdy) + y_pos) + 1), anim, 0)
}

