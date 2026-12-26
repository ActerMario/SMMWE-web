/// @description Hacer lo que toca
var _t = tipo
if (_t >= 2)
{
    // Desde la pantalla de nivel superado
    instance_activate_all()
    with (obj_superado_bg) instance_destroy()
    snd3dw_stop(snd_course_clear)
    scr_init_globals()
}
if (_t == 2) { room_goto(rm_aniversario); exit }
if (_t == 4) { room_goto(rm_victoria); exit }
if (_t == 0) aniv_nueva()
if (!aniv_jugar())
{
    snd3dw_play(snd_wrong, 0, false)
    room_goto(rm_guardabot)
}
