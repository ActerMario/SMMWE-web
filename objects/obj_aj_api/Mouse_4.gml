if (menu_tapa(depth)) exit   // hay un menú abierto delante
audio_stop_sound(snd_aceptar)
audio_play_sound(snd_aceptar, 0, false)
var _antes = aj_api_externo()
global.api_manual = 1 - global.api_manual
if (global.api_manual == 1)
{
    if (!instance_exists(obj_aj_api_set))
        aj_crear(aj_vx() + 86, aj_vy() + 101, obj_aj_api_set)
}
else
    instance_destroy(obj_aj_api_set)
aj_api_guardar()
aj_api_cambiado(_antes)
