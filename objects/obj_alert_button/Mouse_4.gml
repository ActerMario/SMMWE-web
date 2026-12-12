if (canpress == 1)
{
    snd3dw_stop(snd_guardabot)
    snd3dw_play(snd_inventory, 0, false)
    image_index = 1
    global.postnivel = 1
	global.verpub = 1
    room_goto(rm_guardabot_play)
}

