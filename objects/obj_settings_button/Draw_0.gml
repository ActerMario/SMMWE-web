if (titulo == 1 && effect_hover == 0)
    draw_sprite(spr_titulo_ajustes, 0, x, y)
else
    draw_self()
if (effect_hover == 1)
{
    anim += 0.3
    scr_anim_hover(x, y, anim, 2)
}


