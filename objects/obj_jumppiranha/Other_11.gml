if (elem_aguanta()) exit   // elemental de roca
// Pisada (solo pasa en 3D World, con stomp = 0): la planta se queda aplastada en el sitio un momento
// (obj_stomped, como los enemigos pisados) y desaparece; no sale volando
var _esc = 0.35
with (instance_create(x, y, obj_stomped))
{
    sprite_index = other.sprite_index
    image_index = other.image_index
    image_angle = variable_instance_exists(other, "rotacion") ? other.rotacion : 0
    direct = variable_instance_exists(other, "direct") ? other.direct : 1
    direct2 = _esc
    // Escala desde el origen del sprite: se baja para que siga apoyada donde estaba su base
    y = other.bbox_bottom + 1 - (sprite_get_height(sprite_index) - sprite_get_yoffset(sprite_index)) * _esc
    depth = other.depth
}
instance_destroy()
