vspeed = 0
y = ystart
ready = 0
// Bloque P de un uso: se queda como un bloque ? vacío
if (verde == 2 && enable == 2)
{
    with (instance_create(x, y, obj_block))
    {
        ready = 1
        event_perform(ev_alarm, 1)
        ready = 1
    }
    instance_destroy()
}
