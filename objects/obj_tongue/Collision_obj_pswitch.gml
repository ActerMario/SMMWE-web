if ((!hunger) && image_index == 0)
{
    hunger = 1
    ready = 1
    alarm[0] = 8
    yo.mouthholder = other.object_index
    yo.mouthsprite = other.sprite_index
    foodsprite = other.sprite_index
    foodoffset = 0
    with (other.id)
        instance_destroy()
}

