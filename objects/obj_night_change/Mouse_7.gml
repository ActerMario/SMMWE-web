if (carro_tapa_boton()) exit   // ese clic solo cierra la barra del carrito
///@description Initialize events
if (obj_levelmanager.editor == 1)
{
    snd3dw_stop(snd_change_night_day)
    snd3dw_play(snd_change_night_day, 0, false)
	image_index = global.modo_noche
    event_user(1)
}
