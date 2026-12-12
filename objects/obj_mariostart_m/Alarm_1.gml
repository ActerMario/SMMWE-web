if (global.apariencia == 3)
    snd3dw_play(snd_letsgo, 0, false)
else
{
    switch global.jugador
    {
        case 0:
            snd3dw_play(snd_letsgo, 0, false)
            break
        case 1:
            snd3dw_play(snd_letsgo_luigi, 0, false)
            break
        case 2:
            snd3dw_play(snd_letsgo_toad, 0, false)
            break
        case 3:
            snd3dw_play(snd_letsgo_toadette, 0, false)
            break
    }

}
ready = 2


