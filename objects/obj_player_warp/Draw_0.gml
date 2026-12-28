if (camino != undefined)
{
    camino_dibujar()   // las flechas de los cruces; él va por dentro
    exit
}
switch global.apariencia
{
    case 0:
        if (global.powerup == -77)
        {
            var drybones_shell = spr_SMB_kuribo_drybones_mega
            var bota_roja = spr_SMB_kuriboshoe2_big
            var bota_verde = spr_kuriboshoe_big
        }
        else
        {
            drybones_shell = spr_SMB_kuribo_drybones
            bota_roja = spr_SMB_kuriboshoe2
            bota_verde = spr_SMB_kuriboshoe
        }
        break
    case 1:
        drybones_shell = spr_SMB3_kuribo_drybones
        bota_roja = spr_kuriboshoe2
        bota_verde = spr_kuriboshoe
        break
    case 3:
        drybones_shell = spr_NSMBU_kuribo_drybones
        bota_roja = spr_kuriboshoe2
        bota_verde = spr_SMB_kuriboshoe
        break
    default:
        drybones_shell = spr_kuribo_drybones
        bota_roja = spr_SMB_kuriboshoe2
        bota_verde = spr_SMB_kuriboshoe
}

if (global.yoshi > 0)
{
    if (global.yoshi == 1 && global.apariencia == 3)
        yo_dibujar(yo_color_de(), yo_llena_de(), yo_anda(60), suave(x), suave_y(y) + 32, direct, image_alpha, true)
    else if (global.yoshi == 1)
    {
        if instance_exists(obj_yoshi_red)
            draw_sprite_ext(spr_yoshi_red, image_index, suave(x), (suave_y(y) + 16), direct, 1, 0, c_white, image_alpha)
        else if instance_exists(obj_yoshi_blue)
        {
            if (obj_yoshi_blue.mouthholder != noone)
                draw_sprite_ext(spr_yoshi_fm_blue, image_index, suave(x), (suave_y(y) + 16), direct, 1, 0, c_white, image_alpha)
            else
                draw_sprite_ext(spr_yoshi_blue, image_index, suave(x), (suave_y(y) + 16), direct, 1, 0, c_white, image_alpha)
        }
        else if instance_exists(obj_yoshi2)
        {
            if (obj_yoshi2.mouthholder != noone)
                draw_sprite_ext(spr_yoshi_fm, image_index, suave(x), (suave_y(y) + 16), direct, 1, 0, c_white, image_alpha)
            else
                draw_sprite_ext(spr_yoshi, image_index, suave(x), (suave_y(y) + 16), direct, 1, 0, c_white, image_alpha)
        }
        skin_dibujar(scr_marioride(), image_index, suave(x), (y - 7), direct, 1, 0, c_white, image_alpha)
        if instance_exists(obj_cap_mario)
            draw_sprite_ext(spr_cap_stay_yoshi, 0, (x - (4 * direct)), (y - 9), direct, 1, 0, c_white, image_alpha)
    }
    else if (global.yoshi == 2)
    {
        if instance_exists(obj_kuribo_drybones)
        {
            if (global.powerup == -77)
                skin_dibujar(scr_mario_drybones(), 0, suave(x), (y - 16), direct, 1, 0, c_white, image_alpha)
            else
                skin_dibujar(scr_mario_drybones(), 0, suave(x), y, direct, 1, 0, c_white, image_alpha)
            draw_sprite_ext(drybones_shell, 0, suave(x), (y + 16), direct, 1, 0, c_white, 1)
            if instance_exists(obj_cap_mario)
                draw_sprite_ext(spr_cap_stay_yoshi, 0, x, (y - 2), direct, 1, 0, c_white, image_alpha)
        }
        else if instance_exists(obj_kuriboshoe2)
        {
            if (global.powerup == -77)
                skin_dibujar(scr_mario_shoe(), 0, suave(x), (y - 16), direct, 1, 0, c_white, image_alpha)
            else
                skin_dibujar(scr_mario_shoe(), 0, suave(x), y, direct, 1, 0, c_white, image_alpha)
            draw_sprite_ext(bota_roja, 0, suave(x), (y + 17), direct, 1, 0, c_white, 1)
        }
        else if instance_exists(obj_kuriboshoe)
        {
            if (global.powerup == -77)
                skin_dibujar(scr_mario_shoe(), 0, suave(x), (y - 16), direct, 1, 0, c_white, image_alpha)
            else
                skin_dibujar(scr_mario_shoe(), 0, suave(x), y, direct, 1, 0, c_white, image_alpha)
            draw_sprite_ext(bota_verde, 0, suave(x), (y + 16), direct, 1, 0, c_white, 1)
        }
    }
}
else
{
    if (global.powerup == 3)
        draw_sprite_ext(spr_cap_stay_start, 0, suave(x), y, direct, 1, 0, c_white, image_alpha)
    if (holding == 2)
    {
        if (global.powerup == -85)
        {
            if (direction == 90 || direction == 270)
                var pos = 1
            else
                pos = 12
            draw_sprite(myitem, 0, x, (y + pos))
        }
        else
        {
            var posx = sprite_get_xoffset(myitem)
            if (direction == 90 || direction == 270)
                pos = 6
            else
                pos = 11
            if (myitem == spr_frozenblock_24x24 || myitem == spr_frozenblock_32x32 || myitem == spr_frozenblock_24x36 || myitem == spr_frozenblock_24x24 || myitem == spr_frozenblock_36x24 || myitem == spr_frozenblock_32x48)
                var iindex = global.apariencia
            else
                iindex = 0
            if (posx < 4)
                cogido_dibujar(myitem, iindex, ((x - 8) + (pos * direct)), (y + my_y), direct)
            else
                draw_sprite(myitem, iindex, (x + (pos * direct)), (y + my_y))
        }
    }
    skin_dibujar(sprite_index, image_index, suave(x), y, direct, 1, 0, c_white, image_alpha)
    if (instance_exists(obj_invincibility) && global.effect_star == 1)
    {
        shader_set(sha_blendreplace)
        draw_sprite_ext(jug_spr(sprite_index), jug_img(sprite_index, jug_spr(sprite_index), image_index), suave(x), y, direct, 1, 0, obj_invincibility.blend_star, obj_invincibility.flashAlpha)
        shader_reset()
    }
}
