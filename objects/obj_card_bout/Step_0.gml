if instance_exists(obj_editormanager)
    visible = obj_editormanager.visible
else
    visible = false
x = ((camera_get_view_x(view_get_camera(0)) + 29) - obj_cursor.anim_left - global.vdx)
y = (camera_get_view_y(view_get_camera(0)) + 65 - global.vdy)
// Si deja de poder usarse (cambio de tema o de noche) se quita el resaltado
if (!(global.bg_level == "forest" || global.bg_level == "beach" || global.bg_level == "castle" || (global.bg_level == "mountain" && global.modo_noche == 1)))
    effect_hover = 0
if (effect_hover == 1)
{
    switch global.bg_level
    {
        case "forest":
            if (global.modo_noche == 1)
            {
                sprite_index = spr_card_bout_purple_anim
                image_speed = 0.15
            }
            else
            {
                sprite_index = spr_card_bout_water_anim
                image_speed = 0.15
            }
            break
        case "beach":
            sprite_index = spr_card_bout_water_anim
            image_speed = 0.15
            break
        case "castle":
            sprite_index = spr_card_bout_lava_anim
            image_speed = 0.15
            break
        case "mountain":
            if (global.modo_noche == 1)
            {
                sprite_index = spr_card_bout_lava_anim
                image_speed = 0.15
            }
            else
            {
                sprite_index = spr_card_bout
                image_speed = 0
                image_index = 3
            }
            break
        default:
            sprite_index = spr_card_bout
            image_speed = 0
            image_index = 3
    }

}
else
{
    sprite_index = spr_card_bout
    image_speed = 0
    switch global.bg_level
    {
        case "forest":
            if (global.modo_noche == 1)
                image_index = 1
            else
                image_index = 0
            break
        case "beach":
            image_index = 0
            break
        case "castle":
            image_index = 2
            break
        case "mountain":
            if (global.modo_noche == 1)
                image_index = 2
            else
                image_index = 3
            break
        default:
            image_index = 3
    }

}

