// Ventana de la seta en SMB1: pasa a ser la seta SMB2 (lo contrario de obj_SMB2_mushroom_res Other_11)
with (instance_create(x, y, obj_smoke))
{
    sprite_index = spr_effect_transform
    image_speed = 0.3
}
global.smb2mush = 1
with (instance_create(x, y, obj_SMB2_mushroom_res))
{
    wings = other.wings
    paracaidas = other.paracaidas
}
if instance_exists(obj_card_item)
{
    with (obj_card_item)
    {
        if (obj == obj_mushroom_res)
        {
            obj = obj_SMB2_mushroom_res
            obj_draw = 225
        }
    }
}
if (global.select_resource == obj_mushroom_res) global.select_resource = obj_SMB2_mushroom_res
instance_destroy()
