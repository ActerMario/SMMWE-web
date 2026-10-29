/// @description Fusión: un champiñón soltado encima de la flor se une a ella (progresivo), como en SMM:WE 3.5.1
if (obj_levelmanager.editor == 1 && other.object_index == obj_mushroom_res && drag == 0 && other.drag == 0)
{
    with (other.id)
        instance_destroy()
    // Si era la flor la que se arrastró encima del champiñón, se queda en ese sitio
    // (sin esto el editor la devolvía a su casilla porque estaba ocupada)
    drop_lock = 0
    if (progresivo == 0)
        event_user(3)   // humo, sonido y progresivo = 1 (lo mismo que el botón del champiñón de la ventana)
    exit
}
event_inherited()
