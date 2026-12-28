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
var castle_index;
if (global.zona == 1)
{
    // Zona secundaria: no hay meta, solo el tirador para cambiar lo que mide
    if (instance_exists(obj_levelmanager) && obj_levelmanager.editor == 1)
        draw_sprite_ext((draw_p == 1) ? spr_move_ground3_move : spr_move_ground3, (draw_p == 1) ? anim : 0, x, y, 1, 1, 0, c_white, 1)
    exit
}
if ((instance_exists(obj_levelmanager) && obj_levelmanager.editor == 1))
{
    switch global.apariencia
    {
        case 0:
            if (global.bg_level == "snow")
            {
                draw_sprite(spr_SMB_meta_res, 0, (x - 8), (y - 168))
                draw_sprite(spr_castles_res, 1, (x + 80), (y - 80))
            }
            else if (global.bg_level == "castle")
            {
                draw_sprite(spr_hacha_res, 0, x, y)
                draw_sprite(spr_hacha2_res, 0, x, y)
                draw_sprite(spr_castles_res, 2, (x + 80), (y - 80))
            }
            else
            {
                draw_sprite(spr_SMB_meta_res, 0, (x - 8), (y - 168))
                draw_sprite(spr_castles_res, 0, (x + 80), (y - 80))
            }
            break
        case 1:
            if (global.bg_level == "castle")
            {
                draw_sprite(spr_hacha_res, 1, x, y)
                draw_sprite(spr_hacha2_res, 1, x, y)
                draw_sprite(spr_castles_res, 3, (x + 80), (y - 80))
            }
            else
            {
                draw_sprite(spr_SMB3_bg_goal, 0, (room_width - 310), 0)
                draw_sprite(spr_SMB3_goal_draw, 0, (room_width - 307), (y - 97))
                draw_sprite(spr_SMB3_meta_res, 0, x, (y - 95))
            }
            break
        case 2:
            if (global.bg_level == "castle")
            {
                draw_sprite(spr_hacha_res, 2, x, y)
                draw_sprite(spr_hacha2_res, 2, x, y)
                draw_sprite(spr_castles_res, 4, (x + 80), (y - 80))
            }
            else
                draw_sprite(spr_SMW_meta_res, 0, x, (y - 137))
            break
        case 3:
            if (meta_castillo())
            {
                draw_sprite(spr_hacha_res, 3, x, y)
                draw_sprite(spr_hacha2_res, 3, x, y)
                draw_sprite(spr_castles_res, 5, (x + 80), (y - 80))
            }
            else
            {
                if (global.bg_level == "ground")
					castle_index = 0
				else if (global.bg_level == "underground")
					castle_index = 1
				else if (global.bg_level == "sky")
					castle_index = 2
				else if (global.bg_level == "airship")
					castle_index = 3
				else if (global.bg_level == "ghost")
					castle_index = 4
				else if (global.bg_level == "underwater")
					castle_index = 5
				else if (global.bg_level == "desert")
					castle_index = 6
				else if (global.bg_level == "forest")
					castle_index = 7
				else if (global.bg_level == "snow")
					castle_index = 10
				else if (global.bg_level == "mountain")
				{
				if (global.modo_noche == 0)
					castle_index = 2
				else
					castle_index = 8
				}
				else if (global.modo_noche == 1)
					castle_index = 9
				else
					castle_index = 0
                if (meta_3dw())
                {
                    meta_3dw_asta(x, y, 0)
                    meta_3dw_bandera(x, y, (global.bg_level == "castle") ? 1 : 0, 0)
                }
                else
                    draw_sprite(spr_NSMBU_meta_res, castle_index, (x - 4), (y - 168))
                draw_sprite(spr_NSMBU_castle, castle_index, (x + 80), (y - 48))
            }
            break
    }

}
// 3D World: el frente va adelantado, como el suelo de la salida (el relieve lo dibuja obj_relieve_3dw)
var _rel = relieve_3dw_on() || relieve_3dw_ed()
depth = _rel ? 248 : 278   // (delante de su relieve, obj_relieve_3dw, y de las sombras)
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
if ((instance_exists(obj_levelmanager) && obj_levelmanager.editor == 1))
{
    if (draw_p == 1)
        draw_sprite_ext(spr_move_ground3_move, anim, x, y, 1, 1, 0, c_white, 1)
    else
        draw_sprite_ext(spr_move_ground3, 0, x, y, 1, 1, 0, c_white, 1)
}
