switch global.apariencia
{
    case 0:
        sprite_index = spr_SMB_pplant
        image_speed = 0.125
        sprite_wings = spr_SMB_wings_16x16
        break
    case 1:
        sprite_index = spr_SMB3_pplant
        image_speed = 0.125
        sprite_wings = spr_SMB3_wings2
        break
    case 2:
        image_speed = 0.55
        sprite_wings = spr_wings2
        break
    case 3:
        sprite_index = spr_NSMBU_pplant
        image_speed = 0.3
        sprite_wings = spr_NSMBU_wings_items
}
hardness = 0
stomp = 1
if (global.apariencia == 3 && variable_global_exists("estilo_3dw") && global.estilo_3dw == 1)
    stomp = 0   // en 3D World se aplasta saltándole encima (event_user(1))
edible = 0
direct = 1
wings = 0
wings_anim = 0
paracaidas = 0
dead_h = 0
modo_lava = 0
apilar = 0
imdead = 0
fire = 0
ready = 0
ready2 = 0
swimming = 0
jump_plant = 0
b_start = y
timer = 0
inup = 0
cankill = 0
alarm[2] = 5
alarm[0] = 180
alarm[1] = 60
alarm[10] = 2

