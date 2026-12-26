if (global.apariencia < 2)
{
    anim++
    alarm[2] = 7
}
else
{
    // En NSMBU no hay Yoshi: sale una seta de 1 vida (3.6.0)
    if (global.apariencia == 3)
        instance_create(x + 8, y, obj_1up)
    else if (instance_number(obj_yoshi_abandon) < 2 && instance_number(obj_egg_hatch) < 2)
        instance_create((x + 8), (y - 16), obj_egg_hatch)
    instance_destroy()
}
