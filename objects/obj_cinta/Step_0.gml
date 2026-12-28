if (!snd3dw_playing(scr_snd_switchsong()))
{
    if (velocidad == 0)
    {
        if (direct_t == 1)
            image_speed = -1
        else
            image_speed = 1
    }
    else if (direct_t == 1)
        image_speed = -2
    else
        image_speed = 2
}
else
    image_speed = 0
if (instance_exists(obj_deadmario))
    image_speed = 0
cinta_inc_seguir()
cinta_llevar()
