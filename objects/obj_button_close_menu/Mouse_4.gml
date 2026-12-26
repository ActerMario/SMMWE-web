if (menu_tapa(depth)) exit   // hay un menú abierto delante
if ((!instance_exists(obj_settings_panel)) && instance_exists(obj_cursor) && obj_cursor.active_menu == 0)
{
    snd3dw_play(snd_cerrar_menu, 0, false)
    with (obj_edit_menu)
        cerrando = 1   // se va por la derecha; lo demás, al terminar (menu_cerrado)
}
