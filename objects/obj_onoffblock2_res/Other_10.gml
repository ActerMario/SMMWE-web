// Dejarlo apretado: ventana para elegir entre el interruptor rojo/azul y el verde/rosa
with (instance_create((x + 8), (y + 9), obj_ventana))
{
    sprite_index = spr_windows_2
    id_object = other.id
    index_object1 = 15
    index_object2 = (sprite_get_number(spr_cards_SMW) > 245) ? 245 : 15
    selected_1 = 0
    selected_2 = 1
    number = 2.1
}
