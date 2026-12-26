if (global.apariencia == 3 && s_idle == spr_NSMBU_mariojump_start)
{
    image_speed = 0
    image_index = 31
}
else if (global.apariencia == 3 && sprite_index != s_idle)
    image_index = image_number - 1   // 3D World: al acabar el salto se queda en el último fotograma


