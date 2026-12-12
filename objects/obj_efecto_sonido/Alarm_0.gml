if (cont_sounds == 1)
{
    if (stop == 0)
        snd3dw_stop(sonido)
    snd3dw_play(sonido, 0, false)
}
else
{
    var ramdom_sound = choose(sonido, sonido2, sonido3, sonido4)
    snd3dw_stop(ramdom_sound)
    snd3dw_play(ramdom_sound, 0, false)
}
