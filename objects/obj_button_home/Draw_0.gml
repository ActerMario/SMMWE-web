var posy = 108, text = 12, c_color;

switch (bh_cual())
{
    case 0:
        posy = 108;
        text = 12;
        break;
    case 1:
        posy = 108;
        text = 13;
        break;
    case 2:
        posy = 141;
        text = 14;
        break;
    case 3:
        posy = 174;
        text = 15;
        break;
}

if (!pulsado)
    c_color = tex_col("MainMenuColorDeselected", make_colour_rgb(89, 15, 16));
else
    c_color = tex_col("MainMenuColorSelected", make_colour_rgb(253, 203, 0));

if (room == rm_title)
{
    draw_sprite(sprite_index, image_index, camera_get_view_x(view_get_camera(0)) + 112, camera_get_view_y(view_get_camera(0)) + posy);

    if (effect_hover == 1)
    {
        anim += 0.3;
        scr_anim_hover(camera_get_view_x(view_get_camera(0)) + 112, camera_get_view_y(view_get_camera(0)) + posy, anim, 2);
    }

    draw_set_font(global.font_google);
    draw_set_color(c_color);
    draw_set_halign(fa_center);
    draw_text(camera_get_view_x(view_get_camera(0)) + 112 + 81 + string_width(text), camera_get_view_y(view_get_camera(0)) + posy + 7.75, scr_language(text));
}
else
{
    draw_self();

    if (effect_hover == 1)
    {
        anim += 0.3;
        if (cual < 0 || sprite_width > 150) scr_anim_hover(x, y, anim, 2);
        else
        {
            var _x2 = x + sprite_width, _y2 = y + 29
            esquina_hover(spr_nm_buttons_hover, anim, x, y, 1, 1, 0, c_white, 1)
            esquina_hover(spr_nm_buttons_hover, anim, _x2, y, 1, 1, 270, c_white, 1)
            esquina_hover(spr_nm_buttons_hover, anim, x, _y2, 1, 1, 90, c_white, 1)
            esquina_hover(spr_nm_buttons_hover, anim, _x2, _y2, 1, 1, 180, c_white, 1)
        }
    }

    draw_set_font(global.font_google);
    draw_set_color(c_color);
    draw_set_halign(fa_center);
	if (cual == 4) draw_text(x + 77, y + 7.75, tr("Crear un mundo", "World Maker", "Criar um mundo", "Crea un mondo", "制作世界"));
	else if (cual == 0) draw_text(x + 77, y + 7.75, scr_language(text));
	else if (cual != 3 && cual != 5) draw_text((x + (sprite_width / 2) + string_width(text)), y + 7.75, scr_language(text));
}
draw_set_halign(fa_left);