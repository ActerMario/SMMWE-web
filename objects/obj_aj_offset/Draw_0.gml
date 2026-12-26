if (!global.camara_invertida) exit
draw_self()
draw_sprite_part(sprite_index, 1, 0, 0, (sprite_width * value_), sprite_height, x, (y - sprite_get_yoffset(sprite_index)))
draw_sprite(spr_st_slider, index, (x + (sprite_width * value_)), (y + 1))
draw_set_font(global.font_google)
draw_set_color(c_letters)
draw_text(x + 91, y - 8, "Offset x" + string_format(lerp(1, 4, value_), 1, 2))
