if (global.apariencia == 3)
{
    snd3dw_stop(snd_skewer2)
    snd3dw_stop(snd_skewer3)
    snd3dw_play(snd_skewer3, 0, false)
}
else
{
    snd3dw_stop(scr_snd_thwomp())
    snd3dw_play(scr_snd_thwomp(), 0, false)
}
init_shake(1)
groundpount_cont = 4


