var _s = scr_tiles_ground()
// Al cargar un nivel o cambiar de estilo/tema, las rampas se sacan otra vez de la posición de los
// bloques (cada sprite tiene sus piezas de rampa en otros fotogramas)
if (_s != sprite_index || !variable_instance_exists(id, "rampa_ok"))
{
    sprite_index = _s
    rampa_ok = 1
    rampa_reajustar()
}
