if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (obj_persistent.modo_android == 1)
    peticion = get_string_async("Renombrar el nivel", new_texto)   // el cuadro empieza con lo ya escrito

