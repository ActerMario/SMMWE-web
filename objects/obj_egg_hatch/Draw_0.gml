if (global.apariencia == 3)
{
    // (NSMBU) sale pequeño y crece
    if (ready == 1)
    {
        var _e = clamp(0.3 + image_index / 8, 0.3, 1)
        draw_sprite_ext(yo_spr(color), 21, suave(x), y + 32, _e, _e, 0, c_white, 1)
    }
    exit
}
draw_sprite_ext(sprite_index, -1, suave(x), (y + 1), 1, 1, 0, c_white, 1)
