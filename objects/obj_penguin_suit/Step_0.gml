event_inherited()
// 3D World: es el Súper Martillo; se queda quieto en el suelo, girando sobre sí mismo
if (wings == 0 && paracaidas == 0 && (global.apariencia == 3 && variable_global_exists("e3dw_activo") && global.e3dw_activo))
{
    hspeed = 0
    image_speed = 0.15
}
