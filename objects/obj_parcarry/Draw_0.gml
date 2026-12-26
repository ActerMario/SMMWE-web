if (enemy == 1 && obj != obj_bulletbill && obj != obj_bulletbull_red && obj != obj_banzaibill)
    draw_sprite_ext(sprite_index, image_index, suave(x), suave_y(y), direct, -1, image_angle, c_white, 1)
else if (enemy == 1 && obj == obj_banzaibill)
    draw_sprite_ext(sprite_index, image_index, suave(x), suave_y(y), (-direct), 1, image_angle, c_white, 1)
else if (hold == 1)
    draw_sprite_ext(sprite_index, image_index, suave(x), suave_y(y), 1, 1, image_angle, c_white, 1)
else
    draw_sprite_ext(sprite_index, image_index, suave(x), suave_y(y), direct, 1, image_angle, c_white, 1)
