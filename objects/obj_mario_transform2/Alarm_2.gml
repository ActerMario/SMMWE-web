mj_cargar_mio()   // multijugador: las globales (power-up...) son las de su Mario
if (cap != 0)
{
    if instance_exists(obj_cap_mario)
    {
        with (obj_cap_mario)
            visible = true
    }
}
if (c_powerup == 1)
    global.powerup = powerup_nuevo
alarm[3] = 7

