if (global.apariencia == 0)
{
    if (color == 0)
        sprite_index = spr_SMB_cinta_on_res
    else
        sprite_index = spr_SMB_cinta_fast_on_res
}
else if (global.apariencia == 1)
{
    if (color == 0)
        sprite_index = spr_SMB3_cinta_on_res
    else
        sprite_index = spr_SMB3_cinta_fast_on_res
}
else if (global.apariencia == 2)
{
    if (color == 0)
        sprite_index = spr_cinta_on_res
    else
        sprite_index = spr_cinta_fast_on_res
}
else if (global.apariencia == 3)
{
    if (color == 0)
        sprite_index = spr_NSMBU_cinta_on_res
    else
        sprite_index = spr_NSMBU_cinta_on_fast_res
}
else if (color == 0)
    sprite_index = spr_SMB_cinta_on_res
else
    sprite_index = spr_SMB_cinta_fast_on_res
if (poder_girar == 1)
    anim += 0.06
else
    anim = 0
cinta_ed_flecha_paso()
cinta_ed_tirar(size_limit_x + 1)
