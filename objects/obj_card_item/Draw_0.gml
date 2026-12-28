if outside_view()
    exit
// Como en la 5.0.0: al pasar el ratón la carta sube y baja suave, no de golpe (igual de rápido a 60 que a 144 fps)
if (global.hd)
    etop_ver += (etop - etop_ver) * (1 - power(0.0000001, min(delta_time, 100000) / 1000000))
else
    etop_ver = etop
draw_sprite_ext(sprite_index, image_index, (camera_get_view_x(view_get_camera(0)) + suave(x_ver)), ((camera_get_view_y(view_get_camera(0)) - etop_ver) - obj_cursor.anim_top - global.vdy), 1, 1, image_angle, c_white, 1)
var _salto = 0
if (active == 1 && disabled == 0) _salto = salto_carta()   // (scr_anim_hover)
draw_sprite_ext(sprite_card, obj_draw, (camera_get_view_x(view_get_camera(0)) + suave(x_ver)), ((camera_get_view_y(view_get_camera(0)) - etop_ver - _salto) - obj_cursor.anim_top - global.vdy), 1, 1, image_angle, c_white, 1)
draw_sprite_ext(s_card_top, bg_color, (camera_get_view_x(view_get_camera(0)) + suave(x_ver)), ((camera_get_view_y(view_get_camera(0)) - etop_ver) - obj_cursor.anim_top - global.vdy), 1, 1, image_angle, c_white, 1)
if (disabled == 1)
    draw_sprite_ext(spr_card_disabled, 0, (camera_get_view_x(view_get_camera(0)) + suave(x_ver)), (camera_get_view_y(view_get_camera(0)) - obj_cursor.anim_top - global.vdy), 1, 1, image_angle, c_white, 1)
// En la 3.5.1 las esquinas solo salen con las cartas temblando (modo de reordenar la barra)
if (effect_hover == 1 && disabled == 0 && shaking_timer && !carro_sin_esquinas())
{
    anim += 0.3
    esquina_hover(spr_nm_buttons_hover, anim, (camera_get_view_x(view_get_camera(0)) + suave(x_ver)), (((camera_get_view_y(view_get_camera(0)) - etop_ver) - obj_cursor.anim_top - global.vdy) + 6), 1, 1, 0, c_white, 1)
    esquina_hover(spr_nm_buttons_hover, anim, ((camera_get_view_x(view_get_camera(0)) + suave(x_ver)) + sprite_width), (((camera_get_view_y(view_get_camera(0)) - etop_ver) - obj_cursor.anim_top - global.vdy) + 6), 1, 1, 270, c_white, 1)
    esquina_hover(spr_nm_buttons_hover, anim, (camera_get_view_x(view_get_camera(0)) + suave(x_ver)), (((camera_get_view_y(view_get_camera(0)) - etop_ver) - obj_cursor.anim_top - global.vdy) + 27), 1, 1, 90, c_white, 1)
    esquina_hover(spr_nm_buttons_hover, anim, ((camera_get_view_x(view_get_camera(0)) + suave(x_ver)) + sprite_width), (((camera_get_view_y(view_get_camera(0)) - etop_ver) - obj_cursor.anim_top - global.vdy) + 27), 1, 1, 180, c_white, 1)
}


