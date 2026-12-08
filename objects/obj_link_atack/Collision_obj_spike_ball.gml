if instance_exists(obj_mario)
{
    if (obj_mario.x < x && other.hspeed < 0)
    {
        with (mj_cual(true)) repeat (mj_cargar())
            hspeed = -1
    }
    else if (obj_mario.x > x && other.hspeed > 0)
    {
        with (mj_cual(true)) repeat (mj_cargar())
            hspeed = 1
    }
}


