my_object = instance_create(x, y, object)
with (my_object)
{
    sprite_index = other.sprite
    image_speed = other.velocidad
    sonido = other.sonido
    depth = -10   // por delante de Mario y de los enemigos, como en SMM2
}
can_active = 1

