if (global.yoshi == 1 && global.apariencia == 3)
    yo_dibujar(yo_color_de(), yo_llena_de(), (vspeed < 0) ? 18 : ((vspeed > 0) ? 21 : ((pose == 1 || hspeed == 0) ? yo_quieto() : yo_anda(60))), suave(x), suave_y(y) + 32 + h, direct, image_alpha, true)
else if (global.yoshi == 1)
{
    if instance_exists(obj_yoshi_red)
    {
        var s_yoshi = spr_yoshi_red
        var s_yoshi_jump = spr_yoshi_jump_red
    }
    else if instance_exists(obj_yoshi_blue)
    {
        s_yoshi = spr_yoshi_blue
        s_yoshi_jump = spr_yoshi_jump_blue
    }
    else if instance_exists(obj_yoshi2)
    {
        s_yoshi = spr_yoshi
        s_yoshi_jump = spr_yoshi_jump
    }
    if (vspeed != 0)
    {
        if (vspeed < 0)
            draw_sprite_ext(s_yoshi_jump, 0, suave(x), (suave_y(y) + (16 + h)), direct, 1, 0, c_white, image_alpha)
        else
            draw_sprite_ext(s_yoshi_jump, 1, suave(x), (suave_y(y) + (16 + h)), direct, 1, 0, c_white, image_alpha)
        skin_dibujar(scr_marioride(), image_index, suave(x), (y - (9 - h)), direct, 1, 0, c_white, image_alpha)
    }
    else if (pose == 1)
    {
        draw_sprite_ext(s_yoshi, 0, suave(x), (suave_y(y) + (16 + h)), direct, 1, 0, c_white, image_alpha)
        skin_dibujar(scr_mario_yoshi_goal(), image_index, suave(x), (y - (9 - h)), direct, 1, 0, c_white, image_alpha)
    }
    else
    {
        draw_sprite_ext(s_yoshi, image_index, suave(x), (suave_y(y) + (16 + h)), direct, 1, 0, c_white, image_alpha)
        skin_dibujar(scr_marioride(), image_index, suave(x), (y - (9 - h)), direct, 1, 0, c_white, image_alpha)
    }
}
else if (global.yoshi == 0)
{
    skin_dibujar(sprite_index, image_index, suave(x), (y + h), direct, 1, 0, c_white, image_alpha)
    if (instance_exists(obj_invincibility) && global.effect_star == 1)
    {
        shader_set(sha_blendreplace)
        draw_sprite_ext(sprite_index, -1, suave(x), (suave_y(y) + h), direct, 1, 0, obj_invincibility.blend_star, obj_invincibility.flashAlpha)
        shader_reset()
    }
}
