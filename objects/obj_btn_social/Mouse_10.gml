if (menu_tapa(depth)) exit   // hay un menú abierto delante
// Con la ventana de Ajustes abierta, los botones del menú de detrás no responden
if (instance_exists(obj_settings_panel))
    exit
sprite_index = spr_social_hover

