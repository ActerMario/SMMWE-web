var dark;
if (global.bg_level == "castle" || global.bg_level == "ghost" || global.bg_level == "underground" || global.modo_noche == 1)
    dark = 1
else
    dark = 0
switch global.apariencia
{
    case 0:
        sprite_index = (dark == 1) ? spr_SMB_torpedo_n : spr_SMB_torpedo
        break
    case 1:
        sprite_index = (dark == 1) ? spr_SMB3_torpedo_n : spr_SMB3_torpedo
        break
    case 2:
        sprite_index = spr_torpedo
        break
    case 3:
        sprite_index = spr_NSMBU_torpedo
        break
}
hardness = 99
stomp = 1
edible = 0
direct = -1
dead_h = 0
wings = 0
w_wings = 0
apilar = 0
modo_lava = 0
paracaidas = 0
key = 0
tdir = -1
_maxspd = 2.6
_canacc = 0
_xspd = 0
swimming = 0
image_speed = 0
image_index = 0

// Delante del suelo (1), los bloques (-1) y el cartel de inicio (10); detrás del guante (-4), la caja del lanzador (-5) y Mario (-8)
depth = -3
