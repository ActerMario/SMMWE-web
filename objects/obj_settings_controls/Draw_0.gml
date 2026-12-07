draw_set_halign(fa_center)
draw_sprite(sprite_index, image_index, x, y)
draw_set_valign(fa_middle)
draw_set_color(tex_col("SettingsMenuColor", make_colour_rgb(89, 15, 16)))
draw_text(x + sprite_width - 20, y + 13, string_hash_to_newline(text))
draw_set_valign(fa_top)
draw_set_color(c_white)
draw_set_halign(fa_left)
if (effect_hover == 1)
{
    anim += 0.3
    scr_anim_hover(x, y, anim, 2)
}

