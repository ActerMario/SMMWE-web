if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (rueda_moviendo()) exit
if (obj_levelmanager.editor == 1 && disabled == 0)
{
    with (obj_card_item)
    {
        if (value == 0)
            other.id_card_0 = id
        if (value == 1)
            other.id_card_1 = id
        if (value == 2)
            other.id_card_2 = id
        if (value == 3)
            other.id_card_3 = id
        if (value == 4)
            other.id_card_4 = id
        if (value == 5)
            other.id_card_5 = id
        if (value == 6)
            other.id_card_6 = id
        if (value == 7)
            other.id_card_7 = id
        if (value == 8)
            other.id_card_8 = id
        if (value == 9)
            other.id_card_9 = id
        if (value == 10)
            other.id_card_10 = id
        if (value == 11)
            other.id_card_11 = id
    }
    // Como en la 3.6.0: si ya está en la barra no da error, se pasa al final
    var _cartas = [id_card_0, id_card_1, id_card_2, id_card_3, id_card_4, id_card_5, id_card_6, id_card_7, id_card_8, id_card_9, id_card_10, id_card_11]
    var _desde = 0
    for (var i = 0; i < 12; i++) if (_cartas[i].obj == obj) _desde = i
    {
        global.selected_card = -1
        for (var i = _desde; i < 11; i++)
        {
            var _a = _cartas[i], _b = _cartas[i + 1]
            _a.obj = _b.obj
            _a.obj_draw = _b.obj_draw
            _a.bg_color = _b.bg_color
        }
        with (obj_card_item)
            active = 0
        with (id_card_11)
        {
            obj = other.obj
            obj_draw = other.image_index
            if (!instance_exists(obj_panel_circle)) {}
            else if (obj_panel_circle.type == 0)
                bg_color = 0
            else if (obj_panel_circle.type == 1)
                bg_color = 1
            else if (obj_panel_circle.type == 2)
                bg_color = 2
            else if (obj_panel_circle.type == 3)
                bg_color = 3
            if (other.obj == obj_pink_coin && instance_number(obj_pink_coin) == 5)
            {
            }
            else if (other.obj != obj_angrysun)
                active = 1
        }
        with (obj_cursor)
        {
            item_add_temp = other.obj
            alarm[0] = 15
        }
        snd3dw_play(snd_select_tile, 0, false)
        with (obj_cursor)
        {
            if (cont_panel_right == 3 || cont_panel_right == 1)
                cont_panel_right = 2
            if (cont_panel_left == 3 || cont_panel_left == 1)
                cont_panel_left = 2
            if (cont_panel_top == 3 || cont_panel_top == 1)
                cont_panel_top = 2
            cont_panel_creator = 2
        }
        if (obj_persistent.modo_android == 1)
            obj_creator_jugar_editar.visible = true
        obj_expand.visible = true
        with (obj_panel_expand)
            instance_destroy()
    }
}
else
    snd3dw_play(snd_wrong, 0, false)

