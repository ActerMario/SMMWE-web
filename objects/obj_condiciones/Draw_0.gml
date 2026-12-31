if (panel5_antes()) exit   // (scr_anim_hover)
var posx;
if global.idioma = 1
posx = 8
else if global.idioma = 4
posx = 4
else
posx = 18
draw_sprite_ext(sprite_index, image_index, (camera_get_view_x(view_get_camera(0)) - global.vdx), (camera_get_view_y(view_get_camera(0)) - global.vdy), 1, 1, 0, c_white, 1)
if (can_draw == 1)
{
    if (pes == 0)
    {
        draw_sprite(spr_cond_icons, clamp(global.condiciones_count, 0, 3), ((camera_get_view_x(view_get_camera(0)) - global.vdx) + 91), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 120))
        draw_set_font(global.font_google)
        draw_set_color(c_white)
        draw_text(((camera_get_view_x(view_get_camera(0)) - global.vdx) + 135), ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 118), string_hash_to_newline(texto[clamp(global.condiciones_count, 0, 3)]))
    }
}
draw_set_font(global.font_google);
draw_set_color(c_white)
draw_set_halign(fa_left);
draw_set_valign(fa_top);
if text = 1
	draw_text((x + (sprite_width/2) + 45 + posx - string_width(scr_language(84))) , y + 37, scr_language(84))
cond_dibuja()   // Elementos y Estado (scr_condiciones)
draw_set_halign(fa_left);
draw_set_valign(fa_top);

