if (menu_tapa(depth)) exit   // hay un menú abierto delante
// Con la ventana de Ajustes abierta, los botones del menú de detrás no responden
if (instance_exists(obj_settings_panel))
    exit
// En web, url_open sustituiría la página del juego: abrir en otra pestaña
if IS_WEB
    url_open_ext(link, "_blank")
else
    url_open(link)

