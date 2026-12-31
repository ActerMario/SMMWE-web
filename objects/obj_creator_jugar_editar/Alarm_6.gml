if (duerme == 1)
{
    duerme = 0
    global.instance_deactivate = 0
    instance_activate_object(obj_parent_save)
    alarm[6] = 2
    exit
}
if (golpe_act == 1)
{
    golpe_act = 0
    global.editor_activity = 1
}
if (moment != 0) exit
if (!instance_exists(obj_mario_transform2))
    event_user(3)
else
    alarm[6] = 2

