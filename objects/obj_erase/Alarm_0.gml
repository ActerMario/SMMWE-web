if (image_index == 0)
{
    image_index = 1
    alarm[0] = 25
    snd3dw_stop(snd_jump_erase)
    snd3dw_play(snd_jump_erase_reverse, 0, false)
}
else
{
    image_index = 0
    alarm[0] = 25
    snd3dw_stop(snd_jump_erase_reverse)
    snd3dw_play(snd_jump_erase, 0, false)
}
