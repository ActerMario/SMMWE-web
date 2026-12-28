if (global.apariencia == 0)
{
    if (global.bg_level == "castle")
    {
        if (color == 0)
            sprite_index = spr_SMB_cinta_dark_res
        else
            sprite_index = spr_SMB_cinta_fast_dark_res
    }
    else if ((global.bg_level == "underground") || ((global.bg_level == "ghost") || (global.modo_noche == 1)))
    {
        if (color == 0)
            sprite_index = spr_SMB_cinta_night_res
        else
            sprite_index = spr_SMB_cinta_fast_night_res
    }
    else if (color == 0)
        sprite_index = spr_SMB_cinta_res
    else
        sprite_index = spr_SMB_cinta_fast_res
}
else if (global.apariencia == 1)
{
    if (global.bg_level == "castle")
    {
        if (color == 0)
            sprite_index = spr_SMB3_cinta_dark_res
        else
            sprite_index = spr_SMB3_cinta_fast_dark_res
    }
    else if ((global.bg_level == "underground") || ((global.bg_level == "ghost") || (global.modo_noche == 1)))
    {
        if (color == 0)
            sprite_index = spr_SMB3_cinta_night_res
        else
            sprite_index = spr_SMB3_cinta_fast_night_res
    }
    else if (color == 0)
        sprite_index = spr_SMB3_cinta_res
    else
        sprite_index = spr_SMB3_cinta_fast_res
}
else if (global.apariencia == 2)
{
    if (color == 0)
        sprite_index = spr_cinta_res
    else
        sprite_index = spr_cinta_fast_res
}
else if (global.apariencia == 3)
{
    if (color == 0)
        sprite_index = spr_NSMBU_cinta_res
    else
        sprite_index = spr_NSMBU_cinta_fast_res
}
else if (color == 0)
    sprite_index = spr_SMB_cinta_res
else
    sprite_index = spr_SMB_cinta_fast_res
if (poder_girar == 1)
    anim += 0.06
else
    anim = 0
cinta_ed_flecha_paso()
cinta_ed_tirar(size_limit_x)
