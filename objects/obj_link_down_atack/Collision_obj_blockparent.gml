if (ready == 0 && other.ready == 0)
{
    with (other.id)
        event_user(3)
    ready = 1
    with (mj_cual(true)) repeat (mj_cargar())
    {
        vspeed = (-((4 - (2.5 * isswim))))
        event_user(1)
        down_atack = 0
        down_cont = 0
    }
}


