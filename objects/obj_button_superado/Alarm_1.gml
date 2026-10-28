/// @description Volver a empezar (0) o Salir (1) desde la pantalla de nivel superado
var _nm = (global.nm_play != 0)
instance_activate_all()
with (obj_superado_bg)
    instance_destroy()
if (type == 0)
{
    global.checkpoint = -4
    global.checkpointroom = -4
    global.checkpoint_x = 0
    global.checkpoint_y = 0
    scr_restart()
}
else
{
    scr_init_globals()
    if (_nm)
    {
        // De vuelta a los Niveles Mundiales
        global.online_return = 0
        room_goto(rm_course_world)
    }
    else
        room_goto(rm_guardabot)
}
