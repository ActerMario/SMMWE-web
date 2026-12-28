draw_self()
if (global.hd) draw_sprite_ext(spr_aj_disquete, 0, x, y, 0.2, 0.2, 0, c_white, 1)
else draw_sprite(spr_aj_disquete_px, 0, x, y)
draw_set_font(global.font_google)
draw_set_color(tex_col("SettingsMenuColor", make_colour_rgb(89, 15, 16)))
draw_set_halign(fa_left)
draw_set_valign(fa_top)
var _t = autoguardar_texto(), _e = min(1, 54 / string_width(_t))
draw_text_transformed(x + 25, y + 1 + round((1 - _e) * 7), _t, _e, _e, 0)
if (effect_hover == 1)
{
    anim += 0.3
    scr_anim_hover(x, y, anim, 2)
}
