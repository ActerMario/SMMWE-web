if (menu_tapa(depth)) exit   // hay un menú abierto delante
// En web, url_open sustituiría la página del juego: abrir en otra pestaña
if IS_WEB
    url_open_ext(link, "_blank")
else
    url_open(link)
window_set_fullscreen(false)
