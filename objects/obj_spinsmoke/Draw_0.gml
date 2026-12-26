draw_sprite(sprite_index, -1, suave(x), suave_y(y))
if (starstop == 0)
{
    draw_sprite(spr_star_explosion, 0, ((suave(x) + starx) + 8), ((suave_y(y) + stary) + 8))
    draw_sprite(spr_star_explosion, 0, ((suave(x) + starx) + 8), ((suave_y(y) - stary) + 8))
    draw_sprite(spr_star_explosion, 0, ((suave(x) - starx) + 8), ((suave_y(y) + stary) + 8))
    draw_sprite(spr_star_explosion, 0, ((suave(x) - starx) + 8), ((suave_y(y) - stary) + 8))
}

