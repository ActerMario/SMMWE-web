var pos;
if (camera_get_view_y(view_get_camera(0)) >= (y + 16))
    pos = camera_get_view_y(view_get_camera(0))
else
    pos = (y + 4)
// 3D World con relieve: la superficie se ve desde arriba como el suelo (el frente baja medio
// relieve y por detrás se repite hacia el fondo)
var _rel = relieve_3dw_on() && !instance_exists(obj_water_move)
var _rd = _rel ? relieve_3dw_dy(y) : 0
if (_rel && pos == y + 4) pos = round(pos - _rd / 2)
if (global.apariencia == 3 && global.bg_level == "forest" && global.modo_noche == 1)
{
    num_tile_ancho_d = 21
    num_tile_alto_d = 48
    num_ancho_d = ceil((room_width / num_tile_ancho_d))
    num_alto_d = ceil((240 / num_tile_alto_d))
    pos = (y + 18)
    for (i = 0; i < num_ancho_d; i++)
    {
        for (j = 0; j < num_alto_d; j++)
            draw_sprite_ext(spr_NSMBU_pocion_down, anim_lava, (i * num_tile_ancho_d), (pos + (j * num_tile_alto_d)), 1, 1, 0, c_white, image_alpha)
    }
}
else
		draw_sprite_ext(img_sprite, global.apariencia, camera_get_view_x(view_get_camera(0)), pos, ((camera_get_view_width(view_get_camera(0)) + 16) / 16), ((camera_get_view_height(view_get_camera(0)) + 16) / 16), 0, c_white, image_alpha)
if ((global.bg_level == "forest" && global.modo_noche == 0) || global.bg_level == "beach")
{
    if (global.apariencia > 1)
        num_tile_ancho = 32
    else
        num_tile_ancho = 16
}
else if (global.apariencia == 3)
    num_tile_ancho = 64
else
    num_tile_ancho = 16
num_ancho = ceil((room_width / num_tile_ancho))
if instance_exists(obj_water_move)
{
    for (i = 0; i < num_ancho; i++)
        draw_sprite_ext(sprite_index, image_index, (i * num_tile_ancho), obj_water_move.y, 1, 1, 0, c_white, image_alpha)
}
else
{
    // (la superficie hacia el fondo la dibuja obj_relieve_3dw por detrás del suelo: relieve_3dw_lava)
    for (i = 0; i < num_ancho; i++)
        draw_sprite_ext(sprite_index, image_index, (i * num_tile_ancho), round(y - 12 - _rd / 2), 1, 1, 0, c_white, image_alpha)
}

