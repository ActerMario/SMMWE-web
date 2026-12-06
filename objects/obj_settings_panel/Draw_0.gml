draw_set_font(global.font_google)
draw_set_color(c_white)
draw_sprite_stretched(sprite_index, 0, camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), camera_get_view_width(view_get_camera(0)), camera_get_view_height(view_get_camera(0)))
draw_sprite(spr_sett_icon, 0, (camera_get_view_x(view_get_camera(0)) + 6), (camera_get_view_y(view_get_camera(0)) + 7))
draw_set_color(c_letters)
draw_text((camera_get_view_x(view_get_camera(0)) + 24), (camera_get_view_y(view_get_camera(0)) + 7), string_hash_to_newline(settings))
if (global.keymod == 0)
{
draw_text((camera_get_view_x(view_get_camera(0)) + 231), (camera_get_view_y(view_get_camera(0)) + 84), string_hash_to_newline(ventana))
draw_text((camera_get_view_x(view_get_camera(0)) + 8), (camera_get_view_y(view_get_camera(0)) + 126), string_hash_to_newline(sombras))
draw_text((camera_get_view_x(view_get_camera(0)) + 8), (camera_get_view_y(view_get_camera(0)) + 34), string_hash_to_newline(controls))
draw_text((camera_get_view_x(view_get_camera(0)) + 8), (camera_get_view_y(view_get_camera(0)) + 84), string_hash_to_newline(language))
draw_text((camera_get_view_x(view_get_camera(0)) + 231), (camera_get_view_y(view_get_camera(0)) + 34), string_hash_to_newline(character))
draw_text((camera_get_view_x(view_get_camera(0)) + 231), (camera_get_view_y(view_get_camera(0)) + 126), string_hash_to_newline(sonidos))
draw_set_color(c_grey)
draw_text((camera_get_view_x(view_get_camera(0)) + 8), (camera_get_view_y(view_get_camera(0)) + 175), string_hash_to_newline(global.descver))
draw_set_color(c_letters)
}
else if (global.keymod == 2)
{
	var _vx = camera_get_view_x(view_get_camera(0)), _vy = camera_get_view_y(view_get_camera(0))
	draw_text(_vx + 8, _vy + 34, "Custom textures")
	draw_text(_vx + 8, _vy + 84, "API IP Address")
	draw_text(_vx + 8, _vy + 126, "Unlock FPS (Debug only)")
	draw_set_color(c_grey)
	draw_text_transformed(_vx + 8, _vy + 121, tr("Si no conoces esta opción, déjala en \"Auto.\"", "If you don't know this option, leave it on \"Auto.\"", "Se não conhece esta opção, deixe em \"Auto.\"", "Se non conosci questa opzione, lasciala su \"Auto.\"", "如果不了解此选项，请保持\"Auto.\""), 0.5, 0.5, 0)
	draw_text_transformed(_vx + 8, _vy + 162, tr("Hace que el juego esté muy acelerado, solo para testing.", "Makes the game run very fast, for testing only.", "Deixa o jogo muito acelerado, só para testes.", "Rende il gioco molto veloce, solo per test.", "游戏会变得非常快，仅用于测试。"), 0.5, 0.5, 0)
	draw_text_transformed(_vx + 8, _vy + 168, tr("¡Déjalo desactivado!", "Leave it off!", "Deixe desativado!", "Lascialo disattivato!", "请保持关闭！"), 0.5, 0.5, 0)
	draw_set_color(c_letters)
}
else if (global.keymod == 1)
{
	draw_text((camera_get_view_x(view_get_camera(0)) + 145), (camera_get_view_y(view_get_camera(0)) + 7), string_hash_to_newline(scr_language(187)))
}
