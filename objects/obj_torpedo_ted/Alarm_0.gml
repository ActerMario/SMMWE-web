var _px = (x - (direct * 12))
if (swimming == 1)
{
    with (instance_create(_px, (y - 4), obj_smoke))
    {
        sprite_index = spr_tedbubbles
        image_index = 0
        image_speed = 0.2
        vspeed = -0.4
        depth = (other.depth + 1)
    }
}
else if (global.apariencia == 3)
{
    with (instance_create(_px, (y - 4), obj_smoke))
    {
        image_index = 6
        depth = (other.depth + 1)
    }
}
else
{
    with (instance_create(_px, (y - 8), obj_smoke))
    {
        sprite_index = spr_smoke_bulletbill
        depth = (other.depth + 1)
    }
}
alarm[0] = 4
