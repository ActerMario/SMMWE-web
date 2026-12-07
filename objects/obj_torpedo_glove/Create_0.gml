var dark;
if (global.bg_level == "castle" || global.bg_level == "ghost" || global.bg_level == "underground" || global.modo_noche == 1)
    dark = 1
else
    dark = 0
switch global.apariencia
{
    case 0:
        sprite_index = (dark == 1) ? spr_SMB_torpedoglove_n : spr_SMB_torpedoglove
        break
    case 1:
        sprite_index = (dark == 1) ? spr_SMB3_torpedoglove_n : spr_SMB3_torpedoglove
        break
    case 2:
        sprite_index = spr_torpedoglove
        break
    case 3:
        sprite_index = spr_NSMBU_torpedoglove
        break
}
image_speed = 0
image_index = 0
redireccion = 1
mytorpedo = noone
alarm[0] = 20
