if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (teclado_movil())
    peticion = get_string_async(scr_language(100), new_texto)   // el cuadro empieza con lo ya escrito

