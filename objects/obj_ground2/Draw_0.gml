// Si se mueve o cambia de tamaño, el suelo puesto a su lado vuelve a ajustar sus piezas
if (!variable_instance_exists(id, "aj_x") || aj_x != x || aj_y != y || aj_sx != size_x || aj_sy != size_y)
{
    aj_x = x; aj_y = y; aj_sx = size_x; aj_sy = size_y
    var _x1 = x - 16, _y1 = y - 16, _x2 = x + size_x * 16 + 15, _y2 = y + size_y * 16 + 15
    with (obj_ground) if (object_index == obj_ground && x >= _x1 && x <= _x2 && y >= _y1 && y <= _y2) event_user(5)
}
// 3D World jugando: el frente va adelantado (el relieve lo dibuja obj_relieve_3dw)
var _rel = relieve_3dw_on() || relieve_3dw_ed()
for (v = 0; v < size_y; v++)
{
    for (h = 0; h < size_x; h++)
    {
        if (v == 0)
        {
            if (h == (size_x - 1))
                image_index = 10
            else
                image_index = 21
        }
        else if (h == (size_x - 1))
            image_index = 24
        else
            image_index = 47
        // Con suelo puesto al lado, esa casilla se une a él (autoajuste, como el suelo normal)
        if (suelo_cerca(x + (h * 16), y + (v * 16)))
            image_index = scr_auto_tile_en(x + (h * 16), y + (v * 16), obj_ground)
        if (_rel)
            relieve_3dw_pinta(sprite_index, image_index, x + (h * 16), y + (v * 16), -0.5, c_white, 1)
        else
            draw_sprite_ext(sprite_index, image_index, (x + (h * 16)), (y + (v * 16)), 1, 1, 0, c_white, 1)
    }
}
switch global.apariencia
{
    case 0:
        var arrow = spr_SMB_arrow_big
        break
    case 1:
        arrow = spr_SMB3_arrow_big
        break
    case 2:
        arrow = spr_arrow_big
        break
    case 3:
        arrow = spr_NSMBU_arrow_start
        break
}

draw_sprite(arrow, arrow_image, (x + 16), (y - 48))
if ((instance_exists(obj_levelmanager) && obj_levelmanager.editor == 1))
{
    if (draw_p == 1)
        draw_sprite_ext(spr_move_lianas, anim, (x + 96), y, 1, 1, 0, c_white, 1)
    else
        draw_sprite_ext(spr_move_lianas, 0, (x + 96), y, 1, 1, 0, c_white, 1)
}
