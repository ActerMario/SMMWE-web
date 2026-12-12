if (menu_tapa(depth)) exit   // hay un menú abierto delante
if disabled = 0
{
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
event_user(0)
}
