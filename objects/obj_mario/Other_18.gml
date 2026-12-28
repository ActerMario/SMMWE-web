mj_cargar()
snd3dw_play(snd_thwomp_original, 0, false)
if instance_exists(obj_levelmanager)
{
    with (obj_levelmanager)
        alarm[11] = 1
}
if instance_exists(obj_enemyparent)
{
    with (obj_enemyparent)
    {
        if (vspeed == 0 && hardness < 99 && object_index != obj_grinder && x < (logica_der() + 20) && x > (logica_x() - 20) && y > (vista_y() - 20) && y < (vista_aba() + 20))
        {
            dead_h = 1
            event_user(0)
        }
    }
}
if instance_exists(obj_boomboom)
{
    with (obj_boomboom)
    {
        if (vspeed == 0 && x < (logica_der() + 20) && x > (logica_x() - 20) && y > (vista_y() - 20) && y < (vista_aba() + 20))
        {
            dead_h = 1
            event_user(0)
        }
    }
}
if instance_exists(obj_muncher)
{
    with (obj_muncher)
    {
        if (vspeed == 0 && x < (logica_der() + 20) && x > (logica_x() - 20) && y > (vista_y() - 20) && y < (vista_aba() + 20))
        {
            dead_h = 1
            event_user(0)
        }
    }
}

