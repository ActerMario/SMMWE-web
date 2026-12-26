switch global.apariencia
{
    case 0:
        sprite_index = spr_SMB_thwomp
        s_thwomp = spr_SMB_thwomp
        s_thwomp_h = spr_SMB_thwomp_h
        break
    case 1:
        sprite_index = spr_SMB3_thwomp
        s_thwomp = spr_SMB3_thwomp
        s_thwomp_h = spr_SMB3_thwomp_h
        break
    case 2:
        sprite_index = spr_thwomp
        s_thwomp = spr_thwomp
        s_thwomp_h = spr_thwomp_h
        break
    case 3:
        sprite_index = spr_NSMBU_thwomp
        s_thwomp = spr_NSMBU_thwomp
        s_thwomp_h = spr_NSMBU_thwomp_h
        break
}

hardness = 99
stomp = 2
edible = 2
direct = 1
swimming = 0
ready = 0
image_speed = 0
image_index = 0
modo_lava = 0
wings = 0
wings_anim = 0
paracaidas = 0
dead_h = 1
apilar = 0
salpi = 0
salpicadura = 0
direct_t = 1
direct = 1
groundpount_cont = 0
sprite_l = spr_SMB3_megasplash_lava
dir_act = 0      // Thwomp rojo en todas las direcciones: dirección del ataque actual
thw_alinear = false   // va en vertical porque Mario está en diagonal: se para a su altura (thwomp_alinear)
rojo = 0
hielo = 0
aire = 0         // de aire: se mueve cuando se mueve el jugador (thwomp_aire_mover)
aire_t = 0
aire_orden = [0, 0, 0, 0, 0]
velocidad = 0    // estrellas puestas en el editor (0-2): más rápido
thw_tope = noone // suelo semisólido de arriba (thwomp_tope_llevar)
alarm[10] = 2
