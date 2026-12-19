with (instance_create(x + dec_dx, y + dec_dy, obj_modelbgo_dec))
{
    image_angle = other.dec_ang
    sprite_index = other.sprite_index
    image_index = other.image_index
    image_speed = 0
    // 3D World: la valla / el arco va por delante de Mario (ver relieve_3dw_frente)
    dec_frente = true
    if (global.apariencia == 3 && variable_global_exists("e3dw_activo") && global.e3dw_activo)
        depth = -9   // delante de Mario (-8), detrás de los menús
}

