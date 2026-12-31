if (duerme == 1)
{
    duerme = 0
    global.instance_deactivate = 0
    alarm[7] = 2
    exit
}
if (moment == 0) exit
if (!instance_exists(obj_mario_transform2))
{
    event_user(3)
    alarm[1] = 2
}
else
    alarm[7] = 2

