// Multijugador: la cámara sigue al que va más adelantado
if (global.mj_activo && instance_exists(global.mj_lider))
{
    x = global.mj_lider.x
    y = global.mj_lider.y
    exit
}
if instance_exists(obj_mario)
{
    x = obj_mario.x
    y = obj_mario.y
}

