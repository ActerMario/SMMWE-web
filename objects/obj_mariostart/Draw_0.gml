var author = global.author
var level_id = global.level_id
var tag1 = global.tag1_pub
var tag2 = global.tag2_pub
var level_name = global.level_name
draw_clear(c_black)
draw_sprite_stretched(spr_mariostart, 0, (camera_get_view_x(view_get_camera(0)) + 20), (camera_get_view_y(view_get_camera(0)) + 16), 344, 49)
draw_set_font(global.font_google)
draw_set_color(c_color)
if (global.aniv_activo)
{
    // Super Anniversary World: nombre, por qué nivel vas y autor
    var _n = clamp(global.aniv_nivel, 0, 5), _ax = camera_get_view_x(view_get_camera(0)), _ay = camera_get_view_y(view_get_camera(0))
    var _no = global.aniv_nombres[_n], _au = global.aniv_autores[_n]
    draw_text(_ax + round((384 - string_width(_no)) / 2), _ay + 28, _no)
    draw_text(_ax + 26, _ay + 48, string(_n + 1) + "/6")
    draw_text(_ax + 342 - string_width(_au), _ay + 48, _au)
    draw_sprite_ext(spr_user_icon, 0, _ax + 343, _ay + 50, 1.5, 1.5, image_angle, c_color, 1)
}
else if (global.nm_play == 0 && global.levelguardabot == ONLINE_TMP_LEVEL)
{
    // Modo Historia, Supermundos...: el nivel se ha copiado a un archivo de paso, cuyo nombre no hay que enseñar
    var _nx = camera_get_view_x(view_get_camera(0)), _ny = camera_get_view_y(view_get_camera(0))
    draw_text(_nx + round((384 - string_width(level_name)) / 2), _ny + 28, level_name)
    if (global.hist_activo) draw_text(_nx + 26, _ny + 48, string(global.hist_nivel + 1) + "/" + string(HIST_N))
}
else if (global.nm_play != 0)
{
    distancia = round(((384 - string_width(string_hash_to_newline((level_name)))) / 2));
    draw_text((camera_get_view_x(view_get_camera(0)) + distancia), (camera_get_view_y(view_get_camera(0)) + 28), string_hash_to_newline((level_name)));
	draw_sprite_ext(spr_pausaicons, 3,(camera_get_view_x(view_get_camera(0)) + 290) , (camera_get_view_y(view_get_camera(0)) + 71), 1.5, 1.5, image_angle, image_blend, 0.5);
	draw_sprite_ext(spr_pausaicons, 3,(camera_get_view_x(view_get_camera(0)) + 290) , (camera_get_view_y(view_get_camera(0)) + 83), 1.5, 1.5, image_angle, image_blend, 0.5);
	draw_sprite_ext(spr_user_icon, 0,(camera_get_view_x(view_get_camera(0)) + 343) , (camera_get_view_y(view_get_camera(0)) + 50), 1.5, 1.5, image_angle, c_color, 1);
	draw_text_ext_transformed_colour((camera_get_view_x(view_get_camera(0)) + 305), (camera_get_view_y(view_get_camera(0)) + 69), string_hash_to_newline(tag1), 32,128, 1, 1, image_angle, c_white, c_white, c_white, c_white, 0.5);
	draw_text_ext_transformed_colour((camera_get_view_x(view_get_camera(0)) + 305), (camera_get_view_y(view_get_camera(0)) + 81), string_hash_to_newline(tag2), 32,128, 1, 1, image_angle, c_white, c_white, c_white, c_white, 0.5);
    draw_text((camera_get_view_x(view_get_camera(0)) + 342 - string_width(author)), (camera_get_view_y(view_get_camera(0)) + 48), string_hash_to_newline((author)));
    draw_text((camera_get_view_x(view_get_camera(0)) + 26), (camera_get_view_y(view_get_camera(0)) + 48), string_hash_to_newline((level_id)));
}
else if (global.levelguardabot != "")
{
    var ntext = string_copy(global.levelguardabot, 1, (string_length(global.levelguardabot) - 4))
    distancia = round(((384 - string_width(string_hash_to_newline((ntext)))) / 2))
    draw_text((camera_get_view_x(view_get_camera(0)) + distancia), (camera_get_view_y(view_get_camera(0)) + 28), string_hash_to_newline((ntext)))
	draw_sprite_ext(spr_pausaicons, 3,(camera_get_view_x(view_get_camera(0)) + 290) , (camera_get_view_y(view_get_camera(0)) + 71), 1.5, 1.5, image_angle, image_blend, 0.5);
	draw_sprite_ext(spr_pausaicons, 3,(camera_get_view_x(view_get_camera(0)) + 290) , (camera_get_view_y(view_get_camera(0)) + 83), 1.5, 1.5, image_angle, image_blend, 0.5);
	draw_sprite_ext(spr_user_icon, 0,(camera_get_view_x(view_get_camera(0)) + 343) , (camera_get_view_y(view_get_camera(0)) + 50), 1.5, 1.5, image_angle, c_color, 1);
	draw_text_ext_transformed_colour((camera_get_view_x(view_get_camera(0)) + 305), (camera_get_view_y(view_get_camera(0)) + 69), string_hash_to_newline(tag1), 32,128, 1, 1, image_angle, c_white, c_white, c_white, c_white, 0.5);
	draw_text_ext_transformed_colour((camera_get_view_x(view_get_camera(0)) + 305), (camera_get_view_y(view_get_camera(0)) + 81), string_hash_to_newline(tag2), 32,128, 1, 1, image_angle, c_white, c_white, c_white, c_white, 0.5);
    draw_text((camera_get_view_x(view_get_camera(0)) + 342 - string_width(global.user_gb)), (camera_get_view_y(view_get_camera(0)) + 48), string_hash_to_newline((global.user_gb)));
}
if (global.postnivel != 0)
{
    if (global.postnivel == 1)
	{
        var vertext = scr_language(74)
	}
    else
	{
        vertext = scr_language(75)
	}
    draw_set_color(c_white)
    draw_set_halign(fa_center)
    draw_text((camera_get_view_x(view_get_camera(0)) + (camera_get_view_width(view_get_camera(0)) / 2)), (camera_get_view_y(view_get_camera(0)) + 162), string_hash_to_newline(vertext))
    draw_set_halign(fa_left)
}


