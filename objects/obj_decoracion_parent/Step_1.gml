// 3D World: las decoraciones van por delante de todo (Mario, enemigos, bloques...)
if (!variable_instance_exists(id, "dec_depth0")) dec_depth0 = depth
if (global.apariencia == 3 && variable_global_exists("e3dw_activo") && global.e3dw_activo)
    depth = -20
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

