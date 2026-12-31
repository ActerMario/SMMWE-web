mj_cargar()
/// @description Draws Mario
if (tubot_mario_dibuja()) exit   // 3D World: por dentro de un tubo transparente
//Draw Mario
if (stompstyle == 1 || (helice_fly > 0 && helice_fly < 5))
{
    skin_dibujar(sprite_index, image_index, (suave(x) + shake), (suave_y(y) + 1), 1, 1, 0, c_white, image_alpha)
}
else
    skin_dibujar(mario_spr(), mario_img(), (suave(x) + shake), (suave_y(y) + 1), direct, 1, 0, c_white, image_alpha)
martillo_dibujar()   // 3D World: el martillo en la mano de Mario obrero
if (instance_exists(obj_invincibility) && global.effect_star == 1)
{
	//Make Mario flash
    shader_set(sha_blendreplace)
    if (stompstyle == 1 || (helice_fly > 0 && helice_fly < 5))
    {
        if (!a3_dibuja(sprite_index, image_index, (suave(x) + shake), (suave_y(y) + 1), 1, 1, 0, blend_star, obj_invincibility.flashAlpha, jug_num()))
            draw_sprite_ext(jug_spr(sprite_index), jug_img(sprite_index, jug_spr(sprite_index), image_index), (suave(x) + shake), (suave_y(y) + 1), 1, 1, 0, blend_star, obj_invincibility.flashAlpha)
    }
    else if (!a3_dibuja(mario_spr(), mario_img(), (suave(x) + shake), (suave_y(y) + 1), direct, 1, 0, blend_star, obj_invincibility.flashAlpha, jug_num()))
        draw_sprite_ext(jug_spr(mario_spr()), jug_img(mario_spr(), jug_spr(mario_spr()), mario_img()), (suave(x) + shake), (suave_y(y) + 1), direct, 1, 0, blend_star, obj_invincibility.flashAlpha)
	//Reset flashing
    shader_reset()
}
if (helice_fly == 4)
    draw_sprite(spr_NSMBU_mario_helice_remolino, image_index, x, (y + 1))
if (global.condiciones == 1 && global.condiciones_clear == 1)
{
    if (global.powerup == 0 || global.powerup == -85)
        var posyy = 1
    else
        posyy = 11
    if (global.apariencia > 1)
        sprite_cond = spr_condicion_obtenida
    else
        sprite_cond = spr_SMB3_condicion_obtenida
    draw_sprite(sprite_cond, global.jugador, (x - 19), (y - posyy))
}