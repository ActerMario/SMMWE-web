if (variable_instance_exists(id, "no_vuelve")) { instance_destroy(); exit }   // el de un enemigo de hielo no reaparece
with (instance_create(xstart, ystart, obj_mini_icicle))
{
    image_xscale = 0.2
    image_yscale = 0.2
    crecer = 1
}
instance_destroy()

