if (meta_3dw() && instance_exists(obj_ground3))
    meta_3dw_asta(obj_ground3.x, obj_ground3.y, (sprite_index == spr_NSMBU_flagpole_disabled) ? 1 : 0)
else
    draw_sprite(sprite_index, image_index, x, y)