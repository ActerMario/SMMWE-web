if sprite_exists(back)
{
    gpu_set_blendenable(0)
    var sx = 0.5
    foto_dibujar(back)
    gpu_set_blendenable(1)
}
draw_sprite_ext(spr_expand_bg, 1, vista_x(), vista_y(), (vista_w() / 16), (vista_h() / 16), 0, c_white, 1)
draw_sprite_ext(sprite_index, 0, camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), 1, 1, 0, c_white, 1)
draw_set_font(global.font_google)
draw_set_color(c_white)
draw_set_halign(fa_center)
// En HD, como en la 5.0.0: solo la primera letra en mayúscula y los personajes constructores sobre el recuadro
draw_text((x + 80), (y + 22), string_hash_to_newline(global.hd ? string_upper(string_char_at(texto, 1)) + string_lower(string_delete(texto, 1, 1)) : texto))
if (global.hd)
{
    draw_sprite(spr_login_toad, 0, x + 21, y + 62)
    draw_sprite(spr_login_mario, 0, x + 51, y + 76)
    draw_sprite(spr_login_toadette, 0, x + 68, y + 74)
    draw_sprite(spr_login_luigi, 0, x + 124, y + 71)
    draw_sprite(spr_login_yama, 0, x + 99, y + 50)
}
if instance_exists(obj_create_account)
	draw_text_ext_transformed_colour(x+80, y+142.5, obj_create_account.textos, 32, 128, 1, 1, image_angle, c_color, c_color, c_color, c_color, obj_create_account.yes);
draw_set_color(c_white)
draw_set_halign(fa_left)

