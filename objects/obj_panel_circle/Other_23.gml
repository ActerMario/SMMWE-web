type = 3
sprite_index = spr_panel_circle_7
image_index = 3
obj_panel_expand.header = 3
obj_header.page = 13
posicion = 13
with (instance_create((camera_get_view_x(view_get_camera(0)) + 181), (camera_get_view_y(view_get_camera(0)) + 58), obj_card_circle))
{
    obj = obj_bouncycloud_res
    image_index = 218
    mask_index = spr_circle_mask7_1
    value = 0
    other.image_selected = 218
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 218), (camera_get_view_y(view_get_camera(0)) + 74), obj_card_circle))
{
    obj = obj_torpedolauncher_res
    image_index = obj_panel_expand.img_torpedo
    mask_index = spr_circle_mask7_2
    value = 1
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 233), (camera_get_view_y(view_get_camera(0)) + 111), obj_card_circle))
{
    obj = obj_dashpanel_res
    image_index = 250
    mask_index = spr_circle_mask7_3
    value = 2
}
if (!variable_global_exists("pincho_color")) global.pincho_color = 0
with (instance_create((camera_get_view_x(view_get_camera(0)) + 205), (camera_get_view_y(view_get_camera(0)) + 150), obj_card_circle))
{
    obj = obj_spikeblock_res
    image_index = 251 + global.pincho_color
    mask_index = spr_circle_mask7_4
    value = 3
}
// Los de 3D World (ideas de CapitainTOD)
if (arbol_3dw())
{
    with (instance_create((camera_get_view_x(view_get_camera(0)) + 157), (camera_get_view_y(view_get_camera(0)) + 150), obj_card_circle))
    {
        obj = obj_warpbox_res
        image_index = 261
        mask_index = spr_circle_mask7_5
        value = 4
    }
    with (instance_create((camera_get_view_x(view_get_camera(0)) + 129), (camera_get_view_y(view_get_camera(0)) + 111), obj_card_circle))
    {
        obj = obj_pyonchu_res
        image_index = 262
        mask_index = spr_circle_mask7_6
        value = 5
    }
    with (instance_create((camera_get_view_x(view_get_camera(0)) + 144), (camera_get_view_y(view_get_camera(0)) + 74), obj_card_circle))
    {
        obj = obj_tubot_res
        image_index = 265
        mask_index = spr_circle_mask7_7
        value = 6
    }
}
