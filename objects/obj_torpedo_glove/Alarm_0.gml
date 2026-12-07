if (!collision_rectangle(bbox_left, (y + 32), bbox_right, (y + 42), obj_solid, 0, 1)
 && !collision_rectangle(bbox_left, (y + 32), bbox_right, (y + 42), obj_physicssolid, 0, 1)
 && !collision_rectangle(bbox_left, (y + 32), bbox_right, (y + 42), obj_solidphy, 0, 1)
 && !collision_rectangle(bbox_left, (y + 32), bbox_right, (y + 42), obj_bullebill_base, 0, 1))
{
    mytorpedo = instance_create((x + 16), (y + 18), obj_torpedo_ted)
    var _dir = -1
    if (redireccion == 2)
        _dir = 1
    else if (redireccion == 3)
    {
        if (instance_exists(obj_mario) && obj_mario.x > (x + 16))
            _dir = 1
        else
            _dir = -1
    }
    mytorpedo.tdir = _dir
    mytorpedo.direct = _dir
    mytorpedo.vspeed = 1
    vspeed = 1
    alarm[1] = 32
}
else
    alarm[0] = 20
