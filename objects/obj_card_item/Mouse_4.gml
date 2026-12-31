if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (instance_exists(obj_levelmanager) && instance_exists(obj_erase) && obj_erase.active == 0 && disabled == 0)
{
    global.carta_saca = id   // por si se arrastra hasta el nivel (obj_cursor, Step_1)
    global.carta_saca_x = mouse_x - camera_get_view_x(view_get_camera(0))
    global.carta_saca_y = mouse_y - camera_get_view_y(view_get_camera(0))
    global.carta_va = false
    if (obj_levelmanager.editor == 1 && (obj_editormanager.expand_open == 0 || obj_levelmanager.editor_sonidos == 1) && obj_draw == obj_soplete_invert_global && instance_number(obj_pink_coin) == 5)
    {
        snd3dw_stop(snd_wrong)
        snd3dw_play(snd_wrong, 0, false)
    }
    else if (obj_levelmanager.editor == 1 && (obj_editormanager.expand_open == 0 || (obj_levelmanager.editor_sonidos == 1 && (!instance_exists(obj_edit_menu)))))
    {
        if (active == 0)
        {
            snd3dw_play(snd_select_tile, 0, false)
            obj_erase.active = 0
            image_index = 0
            if instance_exists(obj_bg_selection)
            {
                with (obj_bg_selection)
                    instance_destroy()
            }
            with (obj_card_item)
                active = 0
            active = 1
            global.select_resource = obj
            if (obj != obj_angrysun)
                cont = 1
        }
        else if (active == 1)
        {
            snd3dw_stop(snd_select_tile)
            snd3dw_play(snd_item_deselect, 0, false)
            with (obj_card_item)
                active = 0
            global.select_resource = obj_resource_empty
            active = 0
        }
    }
}
else
    snd3dw_play(snd_wrong, 0, false)
// 3.5.1: recuerda qué carta se eligió; al colocar el primer bloque pasa al hueco 11 y tiemblan
if (value < 11 && disabled != 1)
    global.selected_card = value
else
    global.selected_card = -1
