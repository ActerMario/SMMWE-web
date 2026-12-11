// Casilla de raíl en la partida (scr_rieles)
sprite_index = -1
mask_index = -1
depth = 8
riel_registrar(riel_mapa(true))
// La primera que se crea mueve todo lo que va en raíles
if (!variable_global_exists("riel_jefe") || !instance_exists(global.riel_jefe))
{
    global.riel_jefe = id
    global.riel_cosas = []
}
riel_listo = false
