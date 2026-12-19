if (global.apariencia == 3 && variable_global_exists("estilo_3dw") && global.estilo_3dw == 1)
{
    // 3D World no tiene la animación de NSMBU: salta, cae y se queda quieto con los suyos (los
    // spr_NSMBU_mario_* llevan el dibujo de 3D World mientras se juega en ese estilo)
    // (siempre grande, como la animación de NSMBU)
    sprite_index = spr_NSMBU_mario_big_jump1
    s_down = spr_NSMBU_mario_big_jump3
    s_idle = spr_NSMBU_mario_big_idle
}
else if (global.apariencia == 3)
    sprite_index = spr_NSMBU_mariojump_start
else
{
    sprite_index = scr_mariojump()
    s_down = scr_mariodrop()
    s_idle = scr_marioidle()
}


