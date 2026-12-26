s_pink_coins = scr_pink_coins()
switch global.apariencia
{
    case 0:
        draw_set_font(global.wdigits_SMB)
        break
    case 1:
        draw_set_font(global.wdigits_SMB3)
        break
    case 2:
        draw_set_font(global.wdigits)
        break
    case 4:
        draw_set_font(global.wdigits_SMB2)
        break
}

draw_set_colour(c_white)
draw_set_alpha(1)
if global.dsm = 0
{
    draw_sprite_ext(spr_coinhud, global.apariencia, (camera_get_view_x(view_get_camera(0)) + 15 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 11 - global.vdy), 1, 1, 0, c_white, 1)
    draw_text((camera_get_view_x(view_get_camera(0)) + 32 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 11 - global.vdy), string_hash_to_newline(string_add_zeros(global.coins, 2)))
    hud_base_monedas(58, 11)
    if (global.apariencia == 1)
        draw_sprite(spr_pmeter, pmeter, (camera_get_view_x(view_get_camera(0)) + 15 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 26 - global.vdy))
    hud_llaves(32, ((global.apariencia == 1) ? 36 : 25))
}
else
{
    
    // Desafío de Mario Sin Fin: icono del personaje con "x" y vidas; debajo, moneda con "x" (sprites de 3.5.1)
    var _vid = [spr_DSM_SMB_lives, spr_DSM_SMB3_lives, spr_DSM_SMW_lives][clamp(global.apariencia, 0, 2)]
    // Posiciones medidas en 3.5.1: cabeza en 12,7 con la "x" a la altura de los números (x 36)
    draw_sprite(_vid, clamp(global.jugador, 0, 3), (camera_get_view_x(view_get_camera(0)) + 11 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 6 - global.vdy))
    draw_text((camera_get_view_x(view_get_camera(0)) + 36 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 11 - global.vdy), string_hash_to_newline(string_add_zeros(global.lives, 2)))
    if (!global.aniv_activo) draw_sprite_ext(scr_cont_lives(), global.liveleves, (camera_get_view_x(view_get_camera(0)) + 57 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 4 - global.vdy), 1, 1, 0, c_white, 1)
    draw_sprite(spr_dsm_coinhud, clamp(global.apariencia, 0, 2), (camera_get_view_x(view_get_camera(0)) + 15 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 25 - global.vdy))
    draw_text((camera_get_view_x(view_get_camera(0)) + 36 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 25 - global.vdy), string_hash_to_newline(string_add_zeros(global.coins, 2)))
    hud_base_monedas(61, 25)
    if (global.apariencia == 1)
        draw_sprite(spr_pmeter, pmeter, (camera_get_view_x(view_get_camera(0)) + 15 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 40 - global.vdy))
    hud_llaves(36, ((global.apariencia == 1) ? 50 : 39))
}
if (global.condiciones == 1 && editor == 0){
	if global.dsm = 0
		draw_sprite(spr_cond_hud, global.condiciones_count, (camera_get_view_x(view_get_camera(0)) + 58 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 6 - global.vdy))
	else
		draw_sprite(spr_cond_hud, global.condiciones_count, (camera_get_view_x(view_get_camera(0)) + 108 - global.vdx), (camera_get_view_y(view_get_camera(0)) + 6 - global.vdy))
}
draw_text((camera_get_view_x(view_get_camera(0)) + 257 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 11 - global.vdy), string_hash_to_newline(string_add_zeros(score, 9)))
draw_sprite_ext(spr_timehud, global.apariencia, (camera_get_view_x(view_get_camera(0)) + 337 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 11 - global.vdy), 1, 1, 0, c_white, 1)
draw_text((camera_get_view_x(view_get_camera(0)) + 346 + global.vdx), (camera_get_view_y(view_get_camera(0)) + 11 - global.vdy), string_hash_to_newline(string_add_zeros(global.timer, 3)))
if (global.pink_coins_total != 0 && pink_coins_draw == 1)
{
    // En la 3.6.0 va siempre a la derecha, debajo del tiempo, también en el Desafío
    scr_pink_hud(camera_get_view_x(view_get_camera(0)) + 235 + global.vdx, camera_get_view_y(view_get_camera(0)) + 22 - global.vdy, 1)
}
draw_set_alpha(1)

