image_index = 8
if (global.apariencia == 3)
{
    snd3dw_stop(snd_NSMBU_1up_coins)
    snd3dw_play(snd_NSMBU_1up_coins, 0, false)
}
if (global.aniv_activo) aniv_vida_extra()
else if (global.sm_activo) sm_vida_extra(1)
else if (room != rm_editor && room != rm_title and global.dsm = 1)
{
    if (global.liveleves < 3)
        global.liveleves++
}

