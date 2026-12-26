if (ready > 0)
    draw_sprite_ext(sprite_index, 2, suave(x), suave_y(y), scale, scale, 0, c_white, 1)
else
    draw_sprite_ext(sprite_index, -1, suave(x), suave_y(y), 1, 1, 0, c_white, 1)

