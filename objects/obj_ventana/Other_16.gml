with (instance_create((x - 192), (y - 39), obj_window_button))
{
    id_object = other.id_object
    index_object = other.index_object1
    image_index = other.selected_1
    transform = 0
}
with (instance_create((x - 167), (y - 39), obj_window_button))
{
    id_object = other.id_object
    index_object = other.index_object2
    image_index = other.selected_2
    transform = 1
}
with (instance_create((x - 142), (y - 39), obj_window_button))
{
    id_object = other.id_object
    index_object = other.index_object3
    image_index = other.selected_3
    transform = 2
}
with (instance_create((x - 117), (y - 39), obj_window_button))
{
    id_object = other.id_object
    index_object = other.index_object4
    image_index = other.selected_4
    transform = 3
}
with (instance_create((x - 92), (y - 39), obj_window_button))
{
    id_object = other.id_object
    icono = spr_zona_azul
    image_index = 0
    transform = 4
}
// Verde: a la otra zona del nivel (scr_zonas)
with (instance_create((x - 67), (y - 39), obj_window_button))
{
    id_object = other.id_object
    icono = spr_zona_verde
    image_index = 0
    transform = 5
}
// Rojo: explica cómo se hace un tubo largo con bloques (scr_tuberia_enemigos)
with (instance_create((x - 42), (y - 39), obj_window_button))
{
    id_object = other.id_object
    icono = spr_zona_rojo
    image_index = 0
    transform = 6
}
