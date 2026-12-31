var mundos, _wrapper, _list, _map;
instance_create((camera_get_view_x(view_get_camera(0)) + 184), (camera_get_view_y(view_get_camera(0)) + 105), obj_bt_gb_play)
instance_create((camera_get_view_x(view_get_camera(0)) + 184), (camera_get_view_y(view_get_camera(0)) + 84), obj_bt_gb_edit)
instance_create((camera_get_view_x(view_get_camera(0)) + 297), (camera_get_view_y(view_get_camera(0)) + 139), obj_bt_gb_delete)
instance_create((camera_get_view_x(view_get_camera(0)) + 330), (camera_get_view_y(view_get_camera(0)) + 54), obj_bt_gb_close)
c_etiquetas = make_colour_rgb(110, 119, 126)
user = 0
fecha = 0
hora = 0
entorno = 0
modo_noche = 0
entorno_image = 0
index_stamp = 0
text_draw[0] = scr_language(52);
text_draw[1] = scr_language(53);
text_draw[2] = scr_language(54);
text_draw[3] = scr_language(55);
text_draw[4] = scr_language(56);
text_draw[5] = scr_language(57);
text_draw[6] = scr_language(58);
text_draw[7] = scr_language(59);
text_draw[8] = scr_language(60);
text_draw[9] = scr_language(61);
text_draw[10] = scr_language(62);
text_draw[11] = scr_language(63);
text_draw[12] = scr_language(64);
text_draw[13] = scr_language(65);
text_draw[14] = "Link";
text_draw[15] = "---"
text[0] = "Tradicional"
text[1] = "Puzles"
text[2] = "Contrarreloj"
text[3] = "Autoavance"
text[4] = "Automatismos"
text[5] = "Corto pero intenso"
text[6] = "Competitivo"
text[7] = "Tematico"
text[8] = "Música"
text[9] = "Artístico"
text[10] = "Habilidad"
text[11] = "Disparos"
text[12] = "Contra jefes"
text[13] = "En solitario"
text[14] = "Link"
text[15] = "---"
// Nivel dañado (3.6.0): la ficha se abre igual, con el sello gris y el aviso, y solo deja exportar, borrar o cerrar
nivel_mal = true
mundos = file_exists(global.directorio + global.levelguardabot) ? LoadJSONFromFile(global.directorio + global.levelguardabot) : 0
_map = -1
if (!nivel_roto(mundos))   // (scr_repara)
{
    _wrapper = ds_map_find_value(mundos, "MAIN")
    if (ds_map_exists(_wrapper, "AJUSTES"))
    {
        _list = ds_map_find_value(_wrapper, "AJUSTES")
        if (ds_list_size(_list) > 0)
        {
            _map = ds_list_find_value(_list, 0)
            nivel_mal = !(ds_map_exists(_map, "apariencia") && ds_map_exists(_map, "entorno"))
        }
    }
}
if (nivel_mal)
{
    global.apariencia = 2
    global.estilo_3dw = 0
    global.condiciones = 0
    global.condiciones_type = 0
    global.condiciones_object = 0
    global.condiciones_count = 0
    global.etiqueta1_temp = 15
    global.etiqueta2_temp = 15
    index_stamp = 16
    user = "---"
    fecha = "---"
    hora = "---"
    global.user_gb = user
    global.desc = tr("Este nivel presenta un error. Pulsa Reparar\npara intentar recuperarlo.", "This level has an error. Press Repair\nto try to recover it.", "Este nível apresenta um erro. Aperte Consertar\npara tentar recuperá-lo.", "Questo livello presenta un errore. Premi Ripara\nper provare a recuperarlo.", "该关卡出现错误。\n请点击“修复”尝试恢复。")
    // Un botón para intentar arreglarlo, donde iría Jugar
    with (instance_create_depth(camera_get_view_x(view_get_camera(0)) + 184, camera_get_view_y(view_get_camera(0)) + 126, -7, obj_bt_gb_publicar)) modo = 2
    instance_destroy(obj_bt_gb_play)
    instance_destroy(obj_bt_gb_edit)
}
else
{
    global.apariencia = ds_map_find_value(_map, "apariencia")
    global.estilo_3dw = estilo_3dw_de(_map)
    global.etiqueta1_temp = ds_map_find_value(_map, "etiqueta1")
    global.etiqueta2_temp = ds_map_find_value(_map, "etiqueta2")
    index_stamp = global.etiqueta1_temp
    if (global.etiqueta1_temp == -1)
    {
        global.etiqueta1_temp = 15
        index_stamp = (global.etiqueta2_temp == -1) ? 15 : global.etiqueta2_temp
    }
    if (global.etiqueta2_temp == -1)
        global.etiqueta2_temp = 15
    user = ds_map_find_value(_map, "user")
    fecha = ds_map_find_value(_map, "date")
    hora = ds_map_find_value(_map, "time")
    entorno = ds_map_find_value(_map, "entorno")
    modo_noche = ds_map_find_value(_map, "modo_noche")
    switch entorno
    {
        case "ground":
            entorno_image = 0
            break
        case "underground":
            entorno_image = 1
            break
        case "underwater":
            entorno_image = 2
            break
        case "desert":
            entorno_image = 3
            break
        case "snow":
            entorno_image = 4
            break
        case "sky":
            entorno_image = 5
            break
        case "forest":
            entorno_image = 6
            break
        case "ghost":
            entorno_image = 7
            break
        case "airship":
            entorno_image = 8
            break
        case "castle":
            entorno_image = 9
            break
        case "fall":
            entorno_image = 10
            break
        case "beach":
            entorno_image = 11
            break
        case "mountain":
            entorno_image = 12+modo_noche
            break
        case "glitch":
            entorno_image = 14
            break
        default:
            entorno_image = 0
    }

    global.condiciones = ds_map_find_value(_map, "condiciones")
    global.condiciones_type = ds_map_find_value(_map, "condiciones_type")
    global.condiciones_object = ds_map_find_value(_map, "condiciones_object")
    global.condiciones_count = ds_map_find_value(_map, "condiciones_count")
    cond_revisa()   // (scr_condiciones)
	if ds_map_exists(_map, "description")
		global.desc = ds_map_find_value(_map,"description")
	else
		global.desc = scr_language(190)
	global.user_gb = user
    ds_map_destroy(_wrapper)
    global.tag1_pub = text[global.etiqueta1_temp]
    global.tag2_pub = text[global.etiqueta2_temp]
	
}

// Como en SMM:WE 3.5.1: Editar, Jugar, Publicar y Exportar uno debajo de otro
if (!nivel_mal) instance_create_depth((camera_get_view_x(view_get_camera(0)) + 184), (camera_get_view_y(view_get_camera(0)) + 126), -7, obj_bt_gb_publicar)
with (instance_create_depth((camera_get_view_x(view_get_camera(0)) + 184), (camera_get_view_y(view_get_camera(0)) + 147), -7, obj_bt_gb_publicar))
    modo = 1
// Tamaño del nivel ("1/3000 KB")
kb = 0
if file_exists(global.directorio + global.levelguardabot)
{
    var _b = buffer_load(global.directorio + global.levelguardabot)
    kb = max(1, ceil(buffer_get_size(_b) / 1024))
    buffer_delete(_b)
}
