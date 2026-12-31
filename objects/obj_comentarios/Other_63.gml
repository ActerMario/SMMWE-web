/// @description Lo escrito en el cuadro del móvil
if (async_load[? "id"] != peticion) exit
peticion = -1
escribe = false
if (async_load[? "status"]) texto = string_copy(string_replace_all(string(async_load[? "result"]), "#", ""), 1, 100)
