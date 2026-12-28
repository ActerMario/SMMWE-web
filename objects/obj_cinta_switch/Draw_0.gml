if (inc != 0)
{
    var _v = (global.onoffblock == 0) ? 1 : 2
    cinta_inc_pinta(cinta_inc_spr(_v), inc, size_x, x, y, floor(image_index), c_white, 1)
    exit
}
for (h = 0; h < size_x; h++)
{
    if (h == 0)
        sprite = sprite1
    else if (h == (size_x - 1))
        sprite = sprite3
    else
        sprite = sprite2
    draw_sprite(sprite, image_index, (x + (h * 16)), y)
}

