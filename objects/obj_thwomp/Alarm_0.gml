if (ready == 2 && rojo == 1)
{
    // Thwomp rojo: se queda pegado donde ha chocado (pared, suelo, techo...)
    ready = 0
    hspeed = 0
    vspeed = 0
    xstart = x
    ystart = y
    image_index = 0
    direct = 1
    groundpount_cont = 0
    dir_act = 0
}
else if (ready == 2)
{
    switch ((direct_t == 0) ? dir_act : direct_t)   // (de aire con todas las direcciones: por donde fue)
    {
        case 1:
            vspeed = -1
            break
        case 2:
            hspeed = 1
            break
        case 3:
            hspeed = -1
            break
        case 4:
            vspeed = 1
            break
    }

    ready = 3
    image_index = 0
    direct = 1
    groundpount_cont = 0
}

