s_pink_coins = scr_pink_coins()
draw_set_font(global.wdigits_NSMBU)
draw_set_colour(c_white)
draw_set_alpha(1)
if global.dsm = 0
{
	draw_sprite_ext(spr_NSMBU_coinhud, 0, (camera_get_view_x(view_get_camera(0)) + 13 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 10 - global.vdy),0.5,0.5,0,c_white,1)
	draw_text_transformed((camera_get_view_x(view_get_camera(0)) + 29 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 12 - global.vdy), string_hash_to_newline(string_add_zeros(global.coins, 2)),0.5,0.5,0)
	hud_base_monedas(52, 12, 0.5)
	hud_llaves(29, 24, 0.5)
}
else
{
  
	// Desafío de Mario Sin Fin: icono del personaje con "x" (sprite de 3.5.1)
	draw_sprite_ext(spr_DSM_NSMBU_lives, clamp(global.jugador, 0, 3), (camera_get_view_x(view_get_camera(0)) + 10 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 3 - global.vdy), 0.5, 0.5, 0, c_white, 1)
	draw_text_transformed((camera_get_view_x(view_get_camera(0)) + 29 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 9 - global.vdy), string_hash_to_newline(string_add_zeros(global.lives, 2)),0.5,0.5,0)
    if (!global.aniv_activo) draw_sprite_ext(spr_NSMBU_cont_lives, global.liveleves, (camera_get_view_x(view_get_camera(0)) + 47 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 7.5 - global.vdy), 0.5, 0.5, 0, c_white, 1)
    draw_sprite_ext(spr_NSMBU_coinhud, 0, (camera_get_view_x(view_get_camera(0)) + 13 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 22 - global.vdy),0.5,0.5,0,c_white,1)
	draw_text_transformed((camera_get_view_x(view_get_camera(0)) + 29 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 25 - global.vdy), string_hash_to_newline(string_add_zeros(global.coins, 2)),0.5,0.5,0)
	hud_base_monedas(52, 25, 0.5)
	hud_llaves(29, 37, 0.5)
}
if (global.condiciones == 1 && editor == 0){
	if global.dsm = 0
		draw_sprite(spr_cond_hud, global.condiciones_count, (camera_get_view_x(view_get_camera(0)) + 58 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 6 - global.vdy))
	else
	    draw_sprite(spr_cond_hud, global.condiciones_count, (camera_get_view_x(view_get_camera(0)) + 108 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 6 - global.vdy))
}
draw_set_font(global.wdigits_NSMBU_points)
draw_text_transformed((camera_get_view_x(view_get_camera(0)) + 266 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 10 - global.vdy), string_hash_to_newline(string_add_zeros(score, 9)),0.5,0.5,0)
draw_set_font(global.wdigits_NSMBU)
draw_sprite_ext(spr_NSMBU_timehud, global.apariencia, (camera_get_view_x(view_get_camera(0)) + 338 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 10 - global.vdy), 0.5, 0.5, 0, c_white, 1)
draw_text_transformed((camera_get_view_x(view_get_camera(0)) + 348 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 10 - global.vdy), string_hash_to_newline(string_add_zeros(global.timer, 3)),0.5,0.5,0)
if (global.pink_coins_total != 0 && pink_coins_draw == 1)
    scr_pink_hud(camera_get_view_x(view_get_camera(0)) + 240 + global.vdx, camera_get_view_y(view_get_camera(0)) + 24 - global.vdy, 0.5)
draw_set_alpha(1)

