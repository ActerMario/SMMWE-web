// 3D World: jugando, la decoración ancha (la valla / el arco) va por delante de Mario (la pone obj_decoracion_4
// en su evento 13); construyendo, esa queda detrás de Mario y de los objetos, delante del suelo en relieve
if (!variable_instance_exists(id, "dec_depth0")) dec_depth0 = depth
if (global.apariencia == 3 && variable_global_exists("e3dw_activo") && global.e3dw_activo)
    depth = (object_index == obj_decoracion_4) ? 2 : max(dec_depth0, 2)
else
    depth = dec_depth0
if (expand3 == 1)
{
    s_scalex -= 0.2
    s_scaley -= 0.2
    if (s_scalex < 0.8)
        expand3 = 2
}
else if (expand3 == 2)
{
    s_scalex += 0.2
    s_scaley += 0.2
    if (s_scalex > 1)
    {
        expand3 = 0
        s_scalex = 1
        s_scaley = 1
    }
}

