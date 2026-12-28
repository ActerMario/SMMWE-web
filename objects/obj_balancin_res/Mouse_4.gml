if (menu_tapa(depth)) exit   // hay un menú abierto delante
if ((mouse_x >= x + 16 * elem - 16 || mouse_x < x + 16) && tirador_puede())
{
    poder_girar = (mouse_x < x + 16) ? 2 : 1
    obj_cursor.move_tuberia = 1
    exit
}
event_inherited()
