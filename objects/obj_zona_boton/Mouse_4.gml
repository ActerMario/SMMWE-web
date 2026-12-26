if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (obj_levelmanager.editor == 1 && obj_editormanager.expand_open == 0 && obj_editormanager.zoom == 0 && (!instance_exists(obj_apariencia)) && (!instance_exists(obj_bg_selection)) && (!instance_exists(obj_ventana_mario)) && (!instance_exists(obj_ventana)) && global.cursor == 0 && obj_creator_jugar_editar.image_speed == 0 && global.zona_carga == 0)
    carro_pulsar()
