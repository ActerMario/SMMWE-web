if (hunger == 0 && ready == 0 && other.object_index != obj_thwomp && other.object_index != obj_grinder && other.object_index != obj_banzaibill && other.object_index != obj_bowserjr_shell && other.object_index != obj_grrrol)
{
    if (other.edible != 2) cond_cae(other.id)   // tragado (scr_condiciones)
    if (other.edible == 2)
    {
        ready = 1
        alarm[0] = 8
    }
    else
    {
        hunger = 1
        ready = 1
        alarm[0] = 8
        if (!hunger)
        {
            hunger = 1
            ready = 1
            alarm[0] = 8
            yo.mouthholder = obj_yoshifire_one
            yo.mouthsprite = other.sprite_index
            foodsprite = other.sprite_index
            foodindex = other.image_index
            foodoffset = 0
            with (other.id)
                instance_destroy()
        }
        if ((other.object_index == obj_cheepcheep || other.object_index == obj_cheepcheep2) && other.lava == 1 && global.bg_level == "castle")
            yo.mouthholder = obj_yoshifire
        else if ((other.object_index == obj_cheepcheep || other.object_index == obj_cheepcheep2) && other.lava == 1 && global.bg_level == "forest")
            yo.mouthholder = obj_yoshifire_purple
        else if (other.object_index == obj_drybones)
        {
            yo.mouthholder = obj_bones_yoshi
            yo.mouthsprite = other.sprite_index
        }
        else if (other.object_index == obj_shell_held)
        {
            yo.mouthholder = obj_shell
            yo.mouthsprite = other.sprite_index
        }
        else if (other.object_index == obj_koopa)
        {
            yo.mouthholder = obj_shell
            yo.mouthsprite = yo_boca(spr_shell)
        }
        else if (other.object_index == obj_koopa_red)
        {
            yo.mouthholder = obj_shell
            yo.mouthsprite = yo_boca(spr_shell_red)
        }
        else if (other.object_index == obj_spiny || other.object_index == obj_spiny_ball)
        {
            yo.mouthholder = obj_shell
            yo.mouthsprite = yo_boca(spr_spiny_dead)
        }
        else if (other.object_index == obj_buzzybeetle)
        {
            yo.mouthholder = obj_shell
            yo.mouthsprite = yo_boca(spr_shell_buzzy)
        }
        else if (other.object_index == obj_snow_ball_held)
        {
            yo.mouthholder = obj_snow_ball
            yo.mouthsprite = other.sprite_index
        }
        else if (other.object_index == obj_podoboo || other.object_index == obj_podoboo_b)
        {
            yo.mouthholder = obj_yoshifire
            yo.mouthsprite = other.sprite_index
        }
        if (other.object_index == obj_snow_ball_held)
            foodsprite = spr_snow_ball
        else
            foodsprite = other.sprite_index
        direct_sprite = other.direct
        foodindex = other.image_index
        with (other.id)
            other.foodoffset = (((bbox_left + bbox_right) / 2) - x)
        with (other.id)
            instance_destroy()
    }
}
