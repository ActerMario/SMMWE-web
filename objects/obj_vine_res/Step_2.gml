switch global.apariencia
{
    case 0:
        sprite_index = spr_SMB_vine_green
        break
    case 1:
        sprite_index = spr_SMB3_vine_green
        break
    case 2:
        sprite_index = spr_vine_green
        break
    case 3:
        sprite_index = spr_NSMBU_vine_green
        break
}

if (poder_girar == 1)
    anim += 0.06
else
    anim = 0
if (crecer_v == 1)
{
    snd3dw_stop(snd_rieles)
    snd3dw_play(snd_rieles, 0, false)
    size_y++
    y -= 16
    y_draw = y
    image_yscale = size_y
    mask_index = spr_square
    crecer_v = 0
}
else if (crecer_v == 2)
{
    snd3dw_stop(snd_rieles)
    snd3dw_play(snd_rieles, 0, false)
    size_y--
    y += 16
    y_draw = y
    image_yscale = size_y
    mask_index = spr_square
    crecer_v = 0
}
if (crecer_v2 == 1)
{
    snd3dw_stop(snd_rieles)
    snd3dw_play(snd_rieles, 0, false)
    size_y++
    image_yscale = size_y
    mask_index = spr_square
    crecer_v2 = 0
}
else if (crecer_v2 == 2)
{
    snd3dw_stop(snd_rieles)
    snd3dw_play(snd_rieles, 0, false)
    size_y--
    image_yscale = size_y
    mask_index = spr_square
    crecer_v2 = 0
}
var _tope = arbol_3dw() ? arbol_min() : 3   // lo menos que puede medir
if (mouse_check_button(mb_left) && obj_editormanager.expand_open == 0 && poder_girar == 1 && crecer_v == 0)
{
    if (mouse_y > (y - 16) && mouse_y < y && size_y < (size_limit_y + 1))
        crecer_v = 1
    else if (mouse_y < (y + 32) && mouse_y > (y + 16) && size_y > _tope)
        crecer_v = 2
}
if (mouse_check_button(mb_left) && obj_editormanager.expand_open == 0 && poder_girar == 2 && crecer_v2 == 0)
{
    if (mouse_y > (y + (16 * size_y)) && mouse_y < ((y + (16 * size_y)) + 16) && size_y < (size_limit_y + 1))
        crecer_v2 = 1
    else if (mouse_y < ((y + (16 * size_y)) - 16) && mouse_y > ((y + (16 * size_y)) - 32) && size_y > _tope)
        crecer_v2 = 2
}
else if (mouse_check_button_released(mb_left) && obj_levelmanager.editor == 1 && (draw_p == 1 || draw_p == 2))
{
    poder_girar = 0
    draw_p = 0
    obj_cursor.move_tuberia = 0
    snd3dw_play(snd_colocar_objectos, 0, false)
}


// 3D World (árbol): también se coge pinchando en los lados de la copa, no solo en el tronco
if (arbol_3dw() && mouse_check_button_pressed(mb_left) && instance_exists(obj_levelmanager) && obj_levelmanager.editor == 1)
{
	var _dentro = (abs(mouse_x - x - 8) < arbol_copa_medio() && mouse_y > y - arbol_alza(size_y) && mouse_y < y - arbol_alza(size_y) + arbol_copa_alto())
	if (_dentro && !(mouse_x > bbox_left && mouse_x < bbox_right + 1 && mouse_y > bbox_top && mouse_y < bbox_bottom + 1)
		&& collision_point(mouse_x, mouse_y, obj_parent_resource, false, true) == noone)
		event_perform(ev_mouse, ev_left_press)
}
