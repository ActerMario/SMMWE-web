// Casilla de raíl en la partida (scr_rieles)
sprite_index = -1
mask_index = -1
depth = 275    // detrás de bloques y enemigos, delante de la decoración (299 en el editor, 280 jugando)
compuerta = 0
arranque = 0
riel_registrar(riel_mapa(true))
// La primera que se crea mueve todo lo que va en raíles
if (!variable_global_exists("riel_jefe") || !instance_exists(global.riel_jefe))
{
    global.riel_jefe = id
    global.riel_cosas = []
}
riel_listo = false
