write = 1
// Si ya hay un nombre (el recordado del último inicio de sesión), el campo empieza con él;
// si no, con el nombre de jugador. Sin esto el campo copiaba keyboard_string vacío y lo borraba.
if (new_texto == "" && global.my1 != 0)
    new_texto = global.my1
keyboard_string = new_texto
