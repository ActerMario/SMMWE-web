if (global.keys > 0)
{
    for (i = 1; i < min(followers, 6); i += 1)   // como mucho 5 detrás de Mario; con 6 o más sale el contador
        draw_sprite(sprite_index, image_index, oldx[(i * closeness)], oldy[(i * closeness)])
}

