if (warp == 1 || warp == 2)
{
    instance_activate_object(id_pipe)
    with (id_pipe)
        instance_destroy()
}
if (warp == 0 || warp == 3)   // sin tuberías se apaga el botón de cambiar de zona
{
    with (obj_zona_boton)
        revisa = 2
}
