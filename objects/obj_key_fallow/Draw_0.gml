// Con 6 o más llaves no van detrás de Mario: salen en el contador de arriba (hud_llaves)
if (global.keys > 0 && global.keys < 6)
{
    for (i = 1; i < followers; i += 1)
        draw_sprite(sprite_index, image_index, oldx[(i * closeness)], oldy[(i * closeness)])
}
