camara_suave_quitar()   // por si el Post-Draw no llegó a ejecutarse
// Multijugador en red: los botones de todos para este fotograma. Va aquí y no en obj_mj_control
// porque obj_persistent nunca se desactiva (la presentación del nivel, las transformaciones y los
// fundidos desactivan todo lo demás, y el fotograma tiene que avanzar igual en todos los navegadores)
if (global.mp_red) mp_actualizar_entrada()
