instance_activate_object(obj_player_trail)
if (estilo_ok == 1 && !instance_exists(obj_ventana_verificar))
{
    estilo_ok = 2
    event_perform(ev_mouse, ev_left_press)
}

