///@description Draw the sprites
// Sin la parte del cordel que quedaría encima de la barra del panel (está más arriba para dejar
// sitio a la tarjeta del tema glitch)
var _top = max(0, ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 54) - (y - sprite_yoffset))
draw_sprite_part(sprite_index, image_index, 0, _top, sprite_width, sprite_height - _top, x - sprite_xoffset, y - sprite_yoffset + _top)
if (effect_hover == 1 && !carro_sin_esquinas())
{
    anim += 0.3
    draw_sprite_ext(spr_nm_buttons_hover, anim, x, y, 1, 1, 0, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim, (x + 21), y, 1, 1, 270, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim, x, (y + 21), 1, 1, 90, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, anim, (x + 21), (y + 21), 1, 1, 180, c_white, 1)
}
