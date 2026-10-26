// Flechas: spr_controls_arrows (82x24); Jump/Run/Spin/Restart: spr_controls_b2 (118x24), sacados de SMM:WE 3.5.1
switch key
{
    case 2: text = key_to_string(global.arriba); sprite_index = spr_controls_arrows; image_index = 0; break
    case 3: text = key_to_string(global.abajo); sprite_index = spr_controls_arrows; image_index = 1; break
    case 4: text = key_to_string(global.izquierda); sprite_index = spr_controls_arrows; image_index = 2; break
    case 5: text = key_to_string(global.derecha); sprite_index = spr_controls_arrows; image_index = 3; break
    case 1: text = key_to_string(global.saltar); sprite_index = spr_controls_b2; image_index = 4; break
    case 0: text = key_to_string(global.lanzar_agarrar); sprite_index = spr_controls_b2; image_index = 5; break
    case 6: text = key_to_string(global.saltar_spin); sprite_index = spr_controls_b2; image_index = 6; break
    case 7: text = key_to_string(global.reiniciar); sprite_index = spr_controls_b2; image_index = 7; break
}
