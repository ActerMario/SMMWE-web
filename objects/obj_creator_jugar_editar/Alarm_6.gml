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

