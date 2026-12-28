if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (poder_girar != 0) exit
if (mouse_x < x + 16 && tirador_puede())
{
    poder_girar = 1
    obj_cursor.move_tuberia = 1
    exit
}
event_inherited()
