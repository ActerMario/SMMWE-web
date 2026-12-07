// crea el guante una vez si debajo hay hueco
if (direct_t != 0)
{
    if (!collision_rectangle(bbox_left, (y + 32), bbox_right, (y + 42), obj_solid, 0, 1)
     && !collision_rectangle(bbox_left, (y + 32), bbox_right, (y + 42), obj_physicssolid, 0, 1)
     && !collision_rectangle(bbox_left, (y + 32), bbox_right, (y + 42), obj_solidphy, 0, 1)
     && !collision_rectangle(bbox_left, (y + 32), bbox_right, (y + 42), obj_bullebill_base, 0, 1))
    {
        with (instance_create(x, y, obj_torpedo_glove))
            redireccion = other.direct_t
        direct_t = 0
    }
}
