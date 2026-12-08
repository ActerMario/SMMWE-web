if (!instance_exists(obj_mario_transform2))
{
    with (mj_cual(true)) repeat (mj_cargar())
    {
        visible = true
        if (image_alpha != 1)
            image_alpha = 1
    }
}

