if (global.apariencia == 3)
{
    yo_dibujar(color, mouthholder != noone, (modo_lava == 1) ? yo_anda(40) : ((quieto_t < 4) ? 21 : yo_quieto()), suave(x), suave_y(y) + 16, direct, 1, false)
    exit
}
var flyanim = obj_levelmanager.anim;
draw_sprite_ext(sprite_index, -1, suave(x), (suave_y(y) + 1), direct, 1, 0, c_white, 1)
if color = 2
	draw_sprite_ext(spr_wings, flyanim, (suave(x) - 5.5*direct), suave_y(y) - 17, direct, 1, 0, c_white, 1)