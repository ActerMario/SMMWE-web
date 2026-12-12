if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (active != 2)
{
    with (obj_selecting_player)
    {
        if (active == 1)
            active = 0
    }
    active = 1
    snd3dw_stop(snd_mario_voice)
    snd3dw_stop(snd_luigi_voice)
    snd3dw_stop(snd_toad_voice)
    snd3dw_stop(snd_letsgo_toadette)
    snd3dw_stop(snd_toadette_voice)
    switch value
    {
        case 0:
			obj_cursor.cursor = spr_cursor_mario
            snd3dw_play(snd_mario_voice, 0, false)
            break
        case 1:
			obj_cursor.cursor = spr_cursor_luigi
            snd3dw_play(snd_luigi_voice, 0, false)
            break
        case 2:
			obj_cursor.cursor = spr_cursor_toad
            snd3dw_play(snd_toad_voice, 0, false)
            break
        case 3:
			obj_cursor.cursor = spr_cursor_toadette
            snd3dw_play(choose(snd_letsgo_toadette, snd_toadette_voice), 0, false)
            break
    }

    global.jugador = value
    online_send_character()   // el panel /admin muestra el personaje de la cuenta
}

