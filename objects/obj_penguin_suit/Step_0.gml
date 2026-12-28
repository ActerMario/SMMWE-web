event_inherited()
// 3D World: es el Súper Martillo; se queda quieto en el suelo, girando sobre sí mismo
if (global.apariencia == 3 && variable_global_exists("e3dw_activo") && global.e3dw_activo)
{
    image_speed = 1   // la vuelta entera de Super Mario Maker 2: 240 fotogramas, uno por paso
    if (wings == 0 && paracaidas == 0) hspeed = 0
}
