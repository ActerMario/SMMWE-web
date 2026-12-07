if (global.apariencia == 3)
    image_speed = 0.5
else
    image_index = 1
if instance_exists(mytorpedo)
{
    with (mytorpedo)
    {
        _canacc = 1
        if (global.apariencia == 3)
            image_speed = 1
        else
            image_speed = 0.15
        alarm[0] = 4
    }
}
mytorpedo = noone
alarm[3] = 10
