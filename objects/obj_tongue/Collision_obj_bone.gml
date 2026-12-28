if (!hunger)
{
    hunger = 1
    ready = 1
    alarm[0] = 8
    yo.mouthholder = obj_bones_yoshi_one
    yo.mouthsprite = other.sprite_index
    foodsprite = other.sprite_index
    foodoffset = 0
    with (other.id)
        instance_destroy()
}

