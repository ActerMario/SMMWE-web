if instance_exists(obj_mario)
{
    if (obj_mario.direct == 1)
        x = (obj_mario.x + 5)
    else
        x = (obj_mario.x - 21)
    y = (obj_mario.y + 12)
    // (también lo usa Mario gato al arañar o tirarse en picado: ver gato_paso)
    var _gato = false
    with (obj_mario) if (variable_instance_exists(id, "gato_arana") && (gato_arana > 0 || gato_picado > 0)) _gato = true
    if (obj_mario.slide != 1 && !_gato)
        instance_destroy()
}
else
    instance_destroy()

