if (obj_levelmanager.editor == 0)
{
    if (inmario == 1)
    {
        snd3dw_stop(snd_stomp)
        snd3dw_play(snd_stomp, 0, false)
        if ((other.bbox_left + (bbox_right / 2)) < (bbox_left + (bbox_right / 2)))
            hspeed = 1.5
        else if ((other.bbox_left + (bbox_right / 2)) > (bbox_left + (bbox_right / 2)))
            hspeed = -1.5
    }
}
