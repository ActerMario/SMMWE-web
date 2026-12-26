draw_sprite(sprite_index, global.sombras, x, y)
draw_sprite_ext(spr_aj_sombras_icono, global.sombras, x, y, 0.2, 0.2, 0, c_white, 1)   // (icono a 5x)
if (effect_hover == 1)
{
    anim += 0.3
    scr_anim_hover(x, y, anim, 2)
}
