// 3D World: la decoración ancha (la valla / el arco, obj_decoracion_4) va por delante de todo
// (Mario pasa por detrás); las demás, por detrás de Mario
if (!variable_instance_exists(id, "dec_depth0")) dec_depth0 = depth
if (global.apariencia == 3 && variable_global_exists("e3dw_activo") && global.e3dw_activo)
    depth = (object_index == obj_decoracion_4) ? -9 : max(dec_depth0, 2)   // -9: delante de Mario, detrás de los paneles y menús (-10 o menos)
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

