if (global.apariencia == 3)
{
    var _co = 0
    if (object_index == obj_yoshi_runaway_red) _co = 1
    else if (object_index == obj_yoshi_runaway_blue) _co = 2
    yo_dibujar(_co, mouthholder != noone, (gravity != 0) ? 21 : yo_anda(40), suave(x), suave_y(y) + 16, direct, image_alpha, false)
    exit
}
var flyanim = obj_levelmanager.anim;
draw_sprite_ext(sprite_index, image_index, suave(x), y, direct, 1, 0, c_white, image_alpha)
if object_index == obj_yoshi_runaway_blue
	draw_sprite_ext(spr_wings, flyanim, (suave(x) - 6*direct), suave_y(y) - 22, direct, 1, 0, c_white, 1)