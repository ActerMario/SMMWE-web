var _v = vuelta_es() ? -1 : 1   // (los puntos, siempre del derecho)
if (y > (camera_get_view_y(view_get_camera(0)) + 32))
{
    draw_sprite_ext(sprite_index, image_index, suave(x), suave_y(y), scale, scale * _v, 0, c_white, 1)
    if (fade > 0)
        draw_sprite_ext(sprite_index, image_index, suave(x), suave_y(y), 1, 1 * _v, 0, c_white, fade)
}
else
{
    draw_sprite_ext(sprite_index, image_index, suave(x), round((camera_get_view_y(view_get_camera(0)) + 32)), scale, scale * _v, 0, c_white, 1)
    if (fade > 0)
        draw_sprite_ext(sprite_index, image_index, suave(x), round((camera_get_view_y(view_get_camera(0)) + 32)), 1, 1 * _v, 0, c_white, fade)
}

