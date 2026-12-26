mj_cargar_mio()   // multijugador: las globales (power-up...) son las de su Mario
if (ready == 1 && sprite_exists(back))
{
    gpu_set_blendenable(0)
    var sx = 0.5
    foto_dibujar(back)
    gpu_set_blendenable(1)
}

