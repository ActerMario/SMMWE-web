// (la boca de cada Yoshi, en scr_yoshi_nsmbu)
if hunger
    draw_sprite_ext(foodsprite, foodindex, (((x + 3) + (3 * yo.direct)) - foodoffset), yo_lengua_y() - 4, direct_sprite, 1, 0, c_white, 1)
yo_lengua(0, 0, c_white, 1, false)
