sprite_index = spr_coin
if (global.mj_activo ? mj_kp(global.arriba) : keyboard_check_pressed(vk_up))
    nextdir = 90
else if (global.mj_activo ? mj_kp(global.abajo) : keyboard_check_pressed(vk_down))
    nextdir = 270
else if (global.mj_activo ? mj_kp(global.izquierda) : keyboard_check_pressed(vk_left))
    nextdir = 180
else if (global.mj_activo ? mj_kp(global.derecha) : keyboard_check_pressed(vk_right))
    nextdir = 0

