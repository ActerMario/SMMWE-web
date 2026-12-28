// Si se mueve o cambia de tamaño, el suelo puesto a su lado vuelve a ajustar sus piezas
if (!variable_instance_exists(id, "aj_x") || aj_x != x || aj_y != y || aj_sx != size_x || aj_sy != size_y)
{
    var _x1 = x - 32, _y1 = y - 32, _x2 = x + size_x * 16 + 31, _y2 = y + size_y * 16 + 31
    if (variable_instance_exists(id, "aj_x"))   // y el que tocaba antes de moverse, que ya no está unido
    {
        _x1 = min(_x1, aj_x - 32); _y1 = min(_y1, aj_y - 32)
        _x2 = max(_x2, aj_x + aj_sx * 16 + 31); _y2 = max(_y2, aj_y + aj_sy * 16 + 31)
    }
    aj_x = x; aj_y = y; aj_sx = size_x; aj_sy = size_y
    with (obj_ground) if (object_index == obj_ground && x >= _x1 && x <= _x2 && y >= _y1 && y <= _y2) event_user(5)
}
// 3D World jugando: el frente va adelantado (el relieve lo dibuja obj_relieve_3dw)
var _rel = relieve_3dw_on() || relieve_3dw_ed()
var _pz = suelo_piezas()
for (v = 0; v < size_y; v++)
{
    for (h = 0; h < size_x; h++)
    {
        image_index = _pz[v * size_x + h]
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
