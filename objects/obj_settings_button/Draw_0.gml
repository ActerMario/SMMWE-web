if (titulo == 1)
{
    draw_sprite((effect_hover == 1) ? spr_social_hover : spr_social, 5, x, y)
    exit
}
draw_self()
if (effect_hover == 1)
{
    anim += 0.3
    scr_anim_hover(x, y, anim, 2)
}


