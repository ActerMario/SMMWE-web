// En SMB1 la seta tiene la variante de la seta SMB2 (como en Mario Maker 2): la misma ventana que la
// seta SMB2 (alas, paracaídas, seta, seta SMB2)
if (global.apariencia == 0)
{
    with (instance_create((x + 8), (y + 9), obj_ventana))
    {
        sprite_index = spr_windows_4
        id_object = other.id
        s_contorno_1 = other.wings
        s_paracaidas = other.paracaidas
        index_object1 = 96
        index_object2 = 225
        selected_1 = 1
        selected_2 = 0
        number = 14
    }
    exit
}
with (instance_create((x + 8), (y + 9), obj_ventana))
{
    sprite_index = spr_windows_2
    id_object = other.id
    s_contorno_1 = other.wings
    s_paracaidas = other.paracaidas
    number = 2
}
