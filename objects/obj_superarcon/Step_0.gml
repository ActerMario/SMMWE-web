event_inherited()
if (wings == 0 && paracaidas == 0 && (global.apariencia == 3 && variable_global_exists("e3dw_activo") && global.e3dw_activo))
    hspeed = 0   // 3D World: la campana se queda quieta en el suelo
if (wings == 0)
    rotacion -= (5 * sign(hspeed))

